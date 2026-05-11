--funzione che calcola il costo totale dell'ordine

CREATE OR REPLACE FUNCTION costo_totale_ordine(p_id_ordine INT)
RETURNS NUMERIC(12,2)
LANGUAGE sql
STABLE
AS $$
    SELECT COALESCE(SUM(prezzo * quantita), 0)
    FROM STRUMENTO
    WHERE ordine = p_id_ordine;
$$;


-----------------------------------------------
--funzione che controlla se l'unità è in scadenza:

CREATE OR REPLACE FUNCTION unita_in_scadenza(giorni INT)
RETURNS TABLE (
    id INT,
    grupposanguigno VARCHAR,
    tipologia VARCHAR,
    datascadenza DATE,
    idrefrigeratore INT
)
AS $$
BEGIN
    RETURN QUERY
    SELECT
        U.ID,
        U.GruppoSanguigno,
        U.Tipologia,
        U.DataScadenza,
        U.IDRefrigeratore
    FROM UNITA U
    WHERE U.Idoneo = TRUE
      AND U.DataScadenza <= CURRENT_DATE + giorni;
END;
$$ LANGUAGE plpgsql;S


CREATE OR REPLACE PROCEDURE prenota_visita_preliminare(
    p_data DATE,
    p_ora TIME,
    p_persona CHAR(16),
    p_specialista CHAR(16),
    p_sala INT
)
LANGUAGE plpgsql
AS $$
declare
	blocco RECORD;
BEGIN
 -- Controllo se la persona è attualmente bloccata
    IF persona_bloccata(p_persona) THEN
        RAISE EXCEPTION
            'Prenotazioni bloccate per questa persona';
    END IF;
	
    INSERT INTO PRENOTAZIONE_VISITA_PRELIMINARE (
        Data,
        Ora,
        Persona,
        Specialista,
        Sala,
        IDVisitaPreliminare
    )
    VALUES (
        p_data,
        p_ora,
        p_persona,
        p_specialista,
        p_sala,
        NULL  
    );
END;
$$;

CREATE OR REPLACE PROCEDURE prenotazione_donazione(
    p_data DATE,
    p_ora TIME,
    p_persona CHAR(16),
    p_medico CHAR(16),
    p_sala INT,
    p_tipo_donazione VARCHAR(30)
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_id_donazione INT;
BEGIN
    
    -- 1. inserisce la prenotazione con IDDonazione NULL
    INSERT INTO PRENOTAZIONE_DONAZIONE (
        Data, Ora, Persona, Medico, Sala, IDDonazione
    )
    VALUES (
        p_data, p_ora, p_persona, p_medico, p_sala, NULL
    );

    -- 2. crea la donazione
    INSERT INTO DONAZIONE (
        DataPrenotazione, Stato, Tipologia
    )
    VALUES (
        CURRENT_DATE, 'prenotata', p_tipo_donazione
    )
    RETURNING ID INTO v_id_donazione;

    -- 3. aggiorna la prenotazione con l'ID della donazione
    UPDATE PRENOTAZIONE_DONAZIONE
    SET IDDonazione = v_id_donazione
    WHERE Data = p_data
      AND Ora = p_ora
      AND Persona = p_persona;
END;
$$;



CREATE OR REPLACE FUNCTION inserisci_blocco_donazione(
    p_persona CHAR(16),
    p_data_inizio DATE DEFAULT CURRENT_DATE,
    p_durata INTERVAL DEFAULT INTERVAL '2 months'
)
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO BLOCCO_DONAZIONE (Persona, DataInizio, DataFine)
    VALUES (
        p_persona,
        p_data_inizio,
        p_data_inizio + p_durata
    )
    ON CONFLICT (Persona)
    DO UPDATE SET
        DataInizio = EXCLUDED.DataInizio,
        DataFine   = EXCLUDED.DataFine;
END;
$$;


CREATE OR REPLACE FUNCTION persona_bloccata(p_persona CHAR(16))
RETURNS BOOLEAN
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1
        FROM BLOCCO_DONAZIONE
        WHERE Persona = p_persona
          AND CURRENT_DATE BETWEEN DataInizio AND DataFine
    );
END;
$$;



CREATE OR REPLACE FUNCTION pulizia_blocchi_scaduti()
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN
    DELETE FROM BLOCCO_DONAZIONE
    WHERE DataFine < CURRENT_DATE;
END;
$$;

--SELECT cron.schedule(
 --   'pulizia_blocchi_scaduti_mensile',
 --   '0 2 * * *',
  --  $$SELECT pulizia_blocchi_scaduti();$$
--);

-- La funzione genera un report riepilogativo dell’attività di uno specifico
-- medico specialista in un intervallo temporale definito.

CREATE OR REPLACE FUNCTION report_completo_specialista(
    p_specialista CHAR(16),
    p_data_inizio DATE,
    p_data_fine DATE
)
RETURNS TABLE (
    CodiceFiscale CHAR(16),
    Nome VARCHAR(50),
    Cognome VARCHAR(50),
    TotaleReferti BIGINT,
    TotaleIdonei BIGINT,
    TotaleNonIdonei BIGINT,
    PercentualeIdonei NUMERIC
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT
        pd.CodiceFiscale,
        pd.Nome,
        pd.Cognome,
        COUNT(*) AS TotaleReferti,
        COUNT(*) FILTER (WHERE r.Idoneita = TRUE) AS TotaleIdonei,
        COUNT(*) FILTER (WHERE r.Idoneita = FALSE) AS TotaleNonIdonei,
        ROUND(
            COUNT(*) FILTER (WHERE r.Idoneita = TRUE) * 100.0 / NULLIF(COUNT(*),0),
            2
        ) AS PercentualeIdonei
    FROM REFERTO r
    JOIN VISITA_PRELIMINARE vp ON vp.ID = r.VisitaPreliminare
    JOIN PRENOTAZIONE_VISITA_PRELIMINARE pvp ON pvp.IDVisitaPreliminare = vp.ID
    JOIN PERSONA pd ON pd.CodiceFiscale = pvp.Persona
    WHERE r.Specialista = p_specialista
      AND r.DataEmissione BETWEEN p_data_inizio AND p_data_fine
    GROUP BY pd.CodiceFiscale, pd.Nome, pd.Cognome
    ORDER BY pd.Cognome, pd.Nome;
END;
$$;

