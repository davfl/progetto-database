-------query delle viste

-- dati del donatore loggato
SELECT 
    DataDonazione,
    OraDonazione,
    Medico,
    SalaDonazione,
    DataVisitaPreliminare,
    OraVisitaPreliminare,
    Specialista,
    SalaVisita
FROM vista_utente
WHERE CodiceFiscale = 'VRDLCA90C22D612Z';

-- prossime donazioni

SELECT DISTINCT
    v.DataDonazione,
    v.OraDonazione,
    p.Nome,
    p.Cognome
FROM vista_utente v
JOIN PERSONA p
    ON p.CodiceFiscale = v.medico
WHERE v.CodiceFiscale = 'VRDLCA90C22D612Z'
  AND v.DataDonazione >= CURRENT_DATE;


--------query del donatore

-- agenda del medico
SELECT *
FROM vista_medico
WHERE CodiceFiscaleMedico = 'BNCLGI85B12F205X';

-- visite di oggi
SELECT *
FROM vista_medico
WHERE Data = CURRENT_DATE;



-- richieste urgenti
SELECT *
FROM vista_tecnico
WHERE Priorita = 'urgente';

-- richieste aperte
SELECT *
FROM vista_tecnico
WHERE Stato = 'aperta';



-- ordini recenti
SELECT *
FROM vista_direttore_tecnico
WHERE Data >= CURRENT_DATE - INTERVAL '30 days';

-- costo totale ordine
SELECT IDOrdine, SUM(Prezzo * Quantita) AS Totale
FROM vista_direttore_tecnico
GROUP BY IDOrdine;




----query generali:


-- Calcola il numero totale di donazioni effettuate da ciascun donatore
-- mostrando i donatori ordinati in base al numero di donazioni decrescente
SELECT 
    p.CodiceFiscale,
    p.Nome,
    p.Cognome,
    COUNT(d.ID) AS NumeroDonazioni
FROM PERSONA p
JOIN PRENOTAZIONE_DONAZIONE pd
    ON pd.Persona = p.CodiceFiscale
JOIN DONAZIONE d
    ON d.ID = pd.IDDonazione
WHERE p.Tipologia = 'donatore'
GROUP BY 
    p.CodiceFiscale,
    p.Nome,
    p.Cognome
ORDER BY NumeroDonazioni DESC;





-- Individua i donatori che hanno almeno una unità analizzata
-- con risultato positivo (idonea)
SELECT DISTINCT
    p.CodiceFiscale, p.Nome, p.Cognome
FROM PERSONA p
JOIN PRENOTAZIONE_DONAZIONE pd ON pd.Persona = p.CodiceFiscale
JOIN DONAZIONE d ON d.ID = pd.IDDonazione
JOIN UNITA u ON u.IDDonazione = d.ID
JOIN ANALISI a ON a.Unita = u.ID
WHERE p.Tipologia = 'donatore'
  AND a.Risultato = true;


-- Trova i donatori che hanno effettuato almeno una donazione
SELECT p.CodiceFiscale
FROM PERSONA p
JOIN PRENOTAZIONE_DONAZIONE pd ON pd.Persona = p.CodiceFiscale
JOIN DONAZIONE d ON d.ID = pd.IDDonazione
WHERE p.Tipologia = 'donatore'
GROUP BY p.CodiceFiscale
HAVING COUNT(DISTINCT d.Tipologia) = (
    SELECT COUNT(DISTINCT Tipologia)
    FROM DONAZIONE
);

-- Conta il numero di visite preliminari effettuate da uno specifico utente,

SELECT 
    p.Persona AS CodiceFiscale,
    vp.Stato,
    COUNT(*) AS NumeroVisite
FROM PRENOTAZIONE_VISITA_PRELIMINARE p
JOIN VISITA_PRELIMINARE vp
    ON p.IDVisitaPreliminare = vp.ID
WHERE p.Persona = 'VRDLCA90C22D612Z'
GROUP BY p.Persona, vp.Stato;





-- Elenca i tecnici che hanno gestito richieste urgenti,

SELECT DISTINCT
    p.CodiceFiscale,
    p.Nome,
    p.Cognome,
    p.Email,
    r.Data AS DataRichiesta,
    r.MotivazioneClinica,
    r.NomeOspedale,
    r.CittaOspedale
FROM RICHIESTA r
JOIN TECNICO t
    ON r.Tecnico = t.CodiceFiscale
JOIN PERSONA p
    ON t.CodiceFiscale = p.CodiceFiscale
WHERE r.Priorita = 'urgente'
ORDER BY p.Cognome, p.Nome;

-- Per ogni tecnico che ha gestito almeno una richiesta urgente,
-- mostra dati anagrafici, statistiche sulle richieste e sulle unità prelevate,
-- e informazioni sull’ultima richiesta urgente gestita

SELECT
    p.CodiceFiscale,
    p.Nome,
    p.Cognome,
    p.Email,

    t.Tipologia AS RuoloTecnico,
    t.DataAssunzione,

    COUNT(DISTINCT r.ID) AS NumeroRichiesteUrgenti,

    COUNT(u.ID) AS TotaleUnitaPrelevate,

    SUM(
        CASE 
            WHEN u.Idoneo = TRUE THEN 1
            ELSE 0
        END
    ) AS UnitaIdonee,

    MAX(r.Data) AS DataUltimaRichiesta,

    (
        SELECT r2.NomeOspedale
        FROM RICHIESTA r2
        WHERE r2.Tecnico = r.Tecnico
          AND r2.Priorita = 'urgente'
        ORDER BY r2.Data DESC
        LIMIT 1
    ) AS OspedaleUltimaRichiesta

FROM RICHIESTA r

JOIN TECNICO t
    ON r.Tecnico = t.CodiceFiscale

JOIN PERSONA p
    ON p.CodiceFiscale = t.CodiceFiscale

LEFT JOIN UNITA u
    ON u.IDRichiesta = r.ID

WHERE r.Priorita = 'urgente'

GROUP BY
    p.CodiceFiscale,
    p.Nome,
    p.Cognome,
    p.Email,
    t.Tipologia,
    t.DataAssunzione,
    r.Tecnico

HAVING COUNT(DISTINCT r.ID) >= 1

ORDER BY NumeroRichiesteUrgenti DESC;

-------------------

EXPLAIN (ANALYSE, BUFFERS, VERBOSE)
SELECT * FROM unita_in_scadenza(7);


-- Restituisce un report completo dell’attività di uno specialista
SELECT *
FROM report_completo_specialista(
    'BNCLGI85B12F205X',
    DATE '2022-01-01',
    DATE '2028-03-31'
);

----------
-- Analizza le visite preliminari di un donatore nell’ultimo anno,

EXPLAIN (ANALYSE, BUFFERS, VERBOSE)
SELECT
    r.Idoneita,
    r.DataEmissione,
    pm.Nome AS NomeMedico,
    pm.Cognome AS CognomeMedico
FROM PRENOTAZIONE_VISITA_PRELIMINARE pvp
JOIN VISITA_PRELIMINARE vp
    ON pvp.IDVisitaPreliminare = vp.ID
JOIN REFERTO r
    ON r.VisitaPreliminare = vp.ID
JOIN SPECIALISTA s
    ON r.Specialista = s.CodiceFiscaleSpecialista
JOIN PERSONA pm
    ON pm.CodiceFiscale = s.CodiceFiscaleSpecialista
WHERE pvp.Persona = '0000000000009248' AND pvp.data >= CURRENT_DATE - INTERVAL '1 year'
;

-- Elenca le richieste urgenti attualmente in lavorazione,
-- ordinate dalla più recente alla meno recente
EXPLAIN ANALYZE
SELECT
    r.ID,
    r.Data,
    r.MotivazioneClinica,
    o.Nome,
    o.Citta
FROM RICHIESTA r
JOIN OSPEDALE o
    ON o.Nome = r.NomeOspedale
   AND o.Citta = r.CittaOspedale
WHERE r.Stato = 'in_lavorazione'
  AND r.Priorita = 'urgente'
ORDER BY r.Data DESC;


-- Calcola il numero di referti emessi da ciascuno specialista
-- negli ultimi 6 mesi
EXPLAIN ANALYZE
SELECT
    r.DataEmissione,
    r.Idoneita,

	pd.Nome  AS NomeDonatore,
    pd.Cognome AS CognomeDonatore

FROM REFERTO r
JOIN SPECIALISTA s
    ON s.CodiceFiscaleSpecialista = r.Specialista
JOIN MEDICO m
    ON m.CodiceFiscale = s.CodiceFiscaleSpecialista
JOIN PERSONA ps
    ON ps.CodiceFiscale = m.CodiceFiscale

-- visita e prenotazione
JOIN VISITA_PRELIMINARE vp
    ON vp.ID = r.VisitaPreliminare
JOIN PRENOTAZIONE_VISITA_PRELIMINARE pvp
    ON pvp.IDVisitaPreliminare = vp.ID

-- donatore
JOIN PERSONA pd
    ON pd.CodiceFiscale = pvp.Persona

WHERE r.Specialista = '0000000000000070'
AND r.DataEmissione BETWEEN DATE '2025-01-01' AND DATE '2025-03-31';




----numero referti emessi negli ultimi 6 mesi
EXPLAIN ANALYZE
SELECT
    p.Nome,
    p.Cognome,
    s.Specializzazione,
    COUNT(r.CodiceReferto) AS NumeroReferti
FROM REFERTO r
JOIN SPECIALISTA s
    ON s.CodiceFiscaleSpecialista = r.Specialista
JOIN PERSONA p
    ON p.CodiceFiscale = s.CodiceFiscaleSpecialista
WHERE r.DataEmissione >= CURRENT_DATE - INTERVAL '6 months'
GROUP BY p.Nome, p.Cognome, s.Specializzazione
ORDER BY NumeroReferti DESC;






--Richieste urgenti evase e quantità totale di sangue prelevato
explain analyze
SELECT
    o.Nome AS Ospedale,
    o.Citta,
    COUNT(r.ID) AS NumeroRichieste,
    SUM(u.Quantita) AS QuantitaTotale
FROM RICHIESTA r
JOIN OSPEDALE o
    ON o.Nome = r.NomeOspedale
   AND o.Citta = r.CittaOspedale
JOIN UNITA u
    ON u.IDRichiesta = r.ID
WHERE r.Priorita IN ('alta', 'urgente','media')
  AND r.Stato = 'completata'
GROUP BY o.Nome, o.Citta
ORDER BY QuantitaTotale DESC;


EXPLAIN (ANALYSE, BUFFERS, VERBOSE)
SELECT
    o.ID,
    o.Data,
    costo_totale_ordine(o.ID) AS costo_totale
FROM ORDINE o
WHERE o.Data >= CURRENT_DATE - INTERVAL '3 months'
ORDER BY costo_totale DESC;


-- Genera un riepilogo mensile dell’attività di donazione
SELECT
    DATE_TRUNC('month', d.DataPrenotazione) AS Mese,
    COUNT(DISTINCT d.ID) AS TotaleDonazioni,
    COUNT(DISTINCT d.ID) FILTER (WHERE d.Tipologia = 'sangue')  AS DonazioniSangue,
    COUNT(DISTINCT d.ID) FILTER (WHERE d.Tipologia = 'plasma')  AS DonazioniPlasma,
    COUNT(DISTINCT d.ID) FILTER (WHERE d.Tipologia LIKE '%midollo%') AS DonazioniMidollo,
    COUNT(DISTINCT u.ID) AS UnitaProdotte,
    COUNT(DISTINCT u.ID) FILTER (WHERE u.Analizzato = TRUE) AS UnitaAnalizzate,
    COUNT(DISTINCT u.ID) FILTER (WHERE u.Idoneo = TRUE) AS UnitaIdonee,
    COUNT(DISTINCT u.ID) FILTER (WHERE u.IDRichiesta IS NOT NULL) AS UnitaAssegnate,
    COUNT(DISTINCT pre.IDRichiesta) AS PrelieviEffettuati

FROM DONAZIONE d
LEFT JOIN PRENOTAZIONE_DONAZIONE pd
    ON d.ID = pd.IDDonazione
LEFT JOIN UNITA u
    ON u.IDDonazione = d.ID
LEFT JOIN PRELEVA pre
    ON pre.IDRichiesta = u.IDRichiesta

WHERE d.Stato = 'completata'
  AND d.DataPrenotazione >= DATE_TRUNC('year', CURRENT_DATE)

GROUP BY DATE_TRUNC('month', d.DataPrenotazione)
ORDER BY Mese DESC;




-- Per ogni tecnico che ha gestito almeno una richiesta urgente,
-- la query restituisce i dati anagrafici e professionali del tecnico,
-- il numero totale di richieste urgenti gestite,
-- il numero di unità di sangue prelevate e quante di esse risultano idonee,
-- la data dell’ultima richiesta urgente gestita
-- e l’ospedale associato all’ultima richiesta urgente.
-- I risultati sono ordinati in base al numero di richieste urgenti gestite.
SELECT
EXPLAIN (ANALYSE, BUFFERS, VERBOSE)
SELECT
    p.CodiceFiscale,
    p.Nome,
    p.Cognome,
    p.Email,

    t.Tipologia AS RuoloTecnico,
    t.DataAssunzione,

    COUNT(DISTINCT r.ID) AS NumeroRichiesteUrgenti,

    COUNT(u.ID) AS TotaleUnitaPrelevate,

    COUNT(u.ID) FILTER (WHERE u.Idoneo = TRUE) AS UnitaIdonee,

    MAX(r.Data) AS DataUltimaRichiesta,

    (
        SELECT r2.NomeOspedale
        FROM RICHIESTA r2
        WHERE r2.Tecnico = t.CodiceFiscale
          AND r2.Priorita = 'urgente'
        ORDER BY r2.Data DESC
        LIMIT 1
    ) AS OspedaleUltimaRichiesta

FROM TECNICO t

JOIN PERSONA p
    ON p.CodiceFiscale = t.CodiceFiscale

JOIN RICHIESTA r
    ON r.Tecnico = t.CodiceFiscale
   AND r.Priorita = 'urgente'

LEFT JOIN UNITA u
    ON u.IDRichiesta = r.ID

GROUP BY
    p.CodiceFiscale,
    p.Nome,
    p.Cognome,
    p.Email,
    t.Tipologia,
    t.DataAssunzione,
    t.CodiceFiscale

ORDER BY NumeroRichiesteUrgenti DESC;


-- mostra l’esito delle visite preliminari di uno specifico donatore,

SELECT
    r.Idoneita,
    r.DataEmissione,
    pm.Nome AS NomeMedico,
    pm.Cognome AS CognomeMedico
FROM PRENOTAZIONE_VISITA_PRELIMINARE pvp
JOIN VISITA_PRELIMINARE vp
    ON pvp.IDVisitaPreliminare = vp.ID
JOIN REFERTO r
    ON r.VisitaPreliminare = vp.ID
JOIN SPECIALISTA s
    ON r.Specialista = s.CodiceFiscaleSpecialista
JOIN PERSONA pm
    ON pm.CodiceFiscale = s.CodiceFiscaleSpecialista
WHERE pvp.Persona = 'VRDLCA90C22D612Z';
