CREATE VIEW vista_utente AS
SELECT
    p.CodiceFiscale,
    p.Nome,
    p.Cognome,
    p.Email,
    p.DataNascita,
    p.DataRegistrazione,
    pd.Data AS DataDonazione,
    pd.Ora AS OraDonazione,
    pd.Medico,
    pd.Sala AS SalaDonazione,
    pvp.Data AS DataVisitaPreliminare,
    pvp.Ora AS OraVisitaPreliminare,
    pvp.Specialista,
    pvp.Sala AS SalaVisita
FROM PERSONA p
LEFT JOIN PRENOTAZIONE_DONAZIONE pd
       ON pd.Persona = p.CodiceFiscale
LEFT JOIN PRENOTAZIONE_VISITA_PRELIMINARE pvp
       ON pvp.Persona = p.CodiceFiscale
WHERE p.Tipologia = 'donatore';

CREATE VIEW vista_medico AS
SELECT
    m.CodiceFiscale AS CodiceFiscaleMedico,
    p.CodiceFiscale AS CodiceFiscaleDonatore,
    p.Nome,
    p.Cognome,
    pd.Data,
    pd.Ora,
    pd.Sala,
    pd.IDDonazione
FROM MEDICO m
JOIN PRENOTAZIONE_DONAZIONE pd
     ON pd.Medico = m.CodiceFiscale
JOIN PERSONA p
     ON p.CodiceFiscale = pd.Persona;


CREATE VIEW vista_tecnico AS
SELECT
    t.CodiceFiscale,
    t.Tipologia,
    r.ID AS IDRichiesta,
    r.Stato,
    r.Priorita,
    r.MotivazioneClinica,
    r.Data,
    o.Nome AS NomeOspedale,
    o.Citta
FROM TECNICO t
JOIN RICHIESTA r
     ON r.Tecnico = t.CodiceFiscale
JOIN OSPEDALE o
     ON o.Nome = r.NomeOspedale
    AND o.Citta = r.CittaOspedale
WHERE t.Tipologia = 'tecnico';




CREATE VIEW vista_direttore_tecnico AS
SELECT
    o.ID AS IDOrdine,
    o.Data,
    o.Descrizione,
    t.CodiceFiscale,
    s.ID AS IDStrumento,
    s.Nome,
    s.Quantita,
    s.Prezzo
FROM ORDINE o
JOIN TECNICO t
     ON t.CodiceFiscale = o.CodiceFiscaleTecnico
JOIN STRUMENTO s
     ON s.Ordine = o.ID
WHERE t.Tipologia = 'direttore tecnico';