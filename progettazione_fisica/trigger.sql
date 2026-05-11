
--trigger che controlla se il tecnico o il medico sia effettivamente inserito in persona e se è della relativa tipologia  

CREATE OR REPLACE FUNCTION check_persona_ruolo()
RETURNS TRIGGER AS $$
DECLARE
    ruolo_richiesto VARCHAR(20);
BEGIN
    -- Determina il ruolo in base alla tabella
    IF TG_TABLE_NAME = 'medico' THEN
        ruolo_richiesto := 'medico';
    ELSIF TG_TABLE_NAME = 'tecnico' THEN
        ruolo_richiesto := 'tecnico';
    ELSE
        RAISE EXCEPTION 'Trigger usato su tabella non supportata: %', TG_TABLE_NAME;
    END IF;

    -- Controllo sulla tabella PERSONA
    IF NOT EXISTS (
        SELECT 1
        FROM PERSONA
        WHERE CodiceFiscale = NEW.CodiceFiscale
          AND Tipologia = ruolo_richiesto
    ) THEN
        RAISE EXCEPTION
            'Errore: la persona % non ha tipologia % (tabella %)',
            NEW.CodiceFiscale, ruolo_richiesto, TG_TABLE_NAME;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trg_check_tecnico
BEFORE INSERT OR UPDATE ON TECNICO
FOR EACH ROW
EXECUTE FUNCTION check_persona_ruolo();

CREATE TRIGGER trg_check_medico
BEFORE INSERT OR UPDATE ON MEDICO
FOR EACH ROW
EXECUTE FUNCTION check_persona_ruolo();

--ok
--trigger che mi crea la visita preliminare con gli opportuni controlli.
CREATE OR REPLACE FUNCTION crea_visita_preliminare()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    id_visita INT;
BEGIN
    -- crea la visita preliminare
    INSERT INTO VISITA_PRELIMINARE (
        DataPrenotazione,
        Stato
    )
    VALUES (
        CURRENT_DATE,
        'prenotata'
    )
    RETURNING ID INTO id_visita;

    -- aggiorna la prenotazione con l'id della visita
    UPDATE PRENOTAZIONE_VISITA_PRELIMINARE
    SET IDVisitaPreliminare = id_visita
    WHERE Data = NEW.Data
      AND Ora = NEW.Ora
      AND Persona = NEW.Persona;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_crea_visita_preliminare
AFTER INSERT ON PRENOTAZIONE_VISITA_PRELIMINARE
FOR EACH ROW
EXECUTE FUNCTION crea_visita_preliminare();






--ok
--trigger che controlla tutti i referti e le relative visite preliminari effettuate nell'arco dei 12 mesi e le più vecchie vengono eliminate.

CREATE FUNCTION pulizia_storico_visite()
RETURNS TRIGGER AS $$
BEGIN
    DELETE FROM REFERTO
    WHERE DataEmissione < CURRENT_DATE - INTERVAL '12 months';

    DELETE FROM PRENOTAZIONE_VISITA_PRELIMINARE
    WHERE  Data< CURRENT_DATE - INTERVAL '12 months';

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_pulizia_visite
BEFORE INSERT ON PRENOTAZIONE_VISITA_PRELIMINARE
FOR EACH STATEMENT
EXECUTE FUNCTION pulizia_storico_visite();



--CREATE EXTENSION pg_cron;
--SELECT cron.schedule(
  --  'pulizia_storico_visite_mensile',
 --   '0 3 1 * *',
 --   $$CALL pulizia_storico_visite_mensile();$$
--);


-- Funzione trigger per applicare blocco immediato al referto negativo
CREATE OR REPLACE FUNCTION blocco_immediato_referto()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_persona CHAR(16);
BEGIN
    -- Solo se il referto è negativo
    IF NEW.Idoneita = FALSE THEN
			SELECT pvp.Persona
			into v_persona
			 FROM PRENOTAZIONE_VISITA_PRELIMINARE pvp
			 WHERE pvp.IDVisitaPreliminare = NEW.VisitaPreliminare;

        PERFORM inserisci_blocco_donazione( 
            v_persona,
            CURRENT_DATE,
            INTERVAL '2 months'
        );
    END IF;

    RETURN NEW;
END;
$$;

-- Trigger associato alla tabella REFERTO
CREATE TRIGGER trg_blocco_referto
AFTER INSERT OR UPDATE ON REFERTO
FOR EACH ROW
EXECUTE FUNCTION blocco_immediato_referto();




CREATE TABLE BLOCCO_DONAZIONE (
    Persona CHAR(16) PRIMARY KEY,
    DataInizio DATE NOT NULL,
    DataFine DATE NOT NULL
);

---------------------------------------------blocco 2mesi


--trigger che controlla se la persona è stata bloccata nei prossimi due mesi. (inerente alla prenotazione visita donazione)
CREATE OR REPLACE FUNCTION gestisci_prenotazione_donazione()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_data_emissione DATE;
    v_idoneita BOOLEAN;
    --blocco RECORD;
BEGIN

	PERFORM pulizia_blocchi_scaduti();

    -- Controllo se la persona è attualmente bloccata
	IF persona_bloccata(NEW.Persona) THEN
	    RAISE EXCEPTION 'Prenotazioni bloccate per questa persona';
	END IF;

	--la query in questione controlla l'ultimo referto caricato da parte del medico e se è positivo può procedere alla prenotazione per la donazione
   SELECT r.DataEmissione, r.Idoneita
		INTO v_data_emissione, v_idoneita
		FROM PRENOTAZIONE_VISITA_PRELIMINARE pvp
		JOIN REFERTO r
		    ON r.VisitaPreliminare = pvp.IDVisitaPreliminare
		WHERE pvp.Persona = NEW.Persona
		  AND r.Idoneita = TRUE
		ORDER BY r.DataEmissione DESC
		LIMIT 1;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Nessun referto idoneo trovato entro 14 giorni per questa persona';
    END IF;
	
--Prenotazione oltre i 14 giorni
	IF NEW.Data > v_data_emissione + INTERVAL '14 days'
		--AND NEW.Data <= v_data_emissione + INTERVAL '14 days' + INTERVAL '2 months'
	THEN
		call inserisci_blocco_donazione(
		    NEW.Persona,
		    v_data_emissione + INTERVAL '14 days',
		    INTERVAL '2 months'
		);
    RAISE EXCEPTION
        'Prenotazione oltre i 14 giorni: blocco di 2 mesi applicato';
END if;
    RETURN NEW;

end;
$$;

CREATE TRIGGER trg_prenotazione_donazione
BEFORE INSERT ON PRENOTAZIONE_DONAZIONE
FOR EACH ROW
EXECUTE FUNCTION gestisci_prenotazione_donazione();




--verifica se la persona che si prenota sia effettivamente un donatore e non un medico o tecnico.
CREATE FUNCTION verifica_donatore_visita_preliminare()
RETURNS TRIGGER AS $$
DECLARE
    tipo_pers VARCHAR(10);
BEGIN
    -- Controlla la tipologia della persona
    SELECT Tipologia INTO tipo_pers
    FROM PERSONA
    WHERE CodiceFiscale = NEW.Persona;

    IF tipo_pers IS NULL THEN
        RAISE EXCEPTION 'Persona non trovata';
    END IF;

    IF tipo_pers <> 'donatore' THEN
        RAISE EXCEPTION 'Solo i donatori possono prenotare una visita preliminare';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trg_verifica_donatore
BEFORE INSERT OR UPDATE ON PRENOTAZIONE_VISITA_PRELIMINARE
FOR EACH ROW
EXECUTE FUNCTION verifica_donatore_visita_preliminare();


--stessa cosa per la funzione di sopra ma con la prenotazione_donazione. Attenzione che in questo trigger viene controllato inoltre che solo l'assistente medico effettua la donazione.
CREATE OR REPLACE FUNCTION verifica_donatore_donazione()
RETURNS TRIGGER AS $$
DECLARE
    tipo_pers VARCHAR(10);
    medico_specialista BOOLEAN;
BEGIN
    -- =========================
    -- Controllo: persona = donatore
    -- =========================
    SELECT Tipologia
    INTO tipo_pers
    FROM PERSONA
    WHERE CodiceFiscale = NEW.Persona;

    IF tipo_pers IS NULL THEN
        RAISE EXCEPTION 'Persona non trovata';
    END IF;

    IF tipo_pers <> 'donatore' THEN
        RAISE EXCEPTION 'Solo i donatori possono prenotare una donazione';
    END IF;

    -- =========================
    -- Controllo: medico NON specialista
    -- =========================
    SELECT EXISTS (
        SELECT 1
        FROM SPECIALISTA
        WHERE CodiceFiscaleSpecialista = NEW.Medico
    )
    INTO medico_specialista;

    IF medico_specialista THEN
        RAISE EXCEPTION 'Un medico specialista non può seguire una donazione';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trg_verifica_donatore_donazione
BEFORE INSERT OR UPDATE ON PRENOTAZIONE_DONAZIONE
FOR EACH ROW
EXECUTE FUNCTION verifica_donatore_donazione();
