CREATE INDEX idx_persona_email ON PERSONA(Email);
CREATE INDEX idx_persona_tipologia ON PERSONA(Tipologia);


CREATE INDEX idx_unita_scadenza_idoneo
ON UNITA (Idoneo, DataScadenza);


CREATE INDEX idx_referto_specialista_data
ON REFERTO (Specialista, DataEmissione);

CREATE INDEX idx_pvp_visita
ON PRENOTAZIONE_VISITA_PRELIMINARE (IDVisitaPreliminare);

CREATE INDEX idx_strumento_ordine ON STRUMENTO(Ordine);
CREATE INDEX idx_ordine_data ON ORDINE(Data);


CREATE INDEX idx_richiesta_stato_priorita
ON RICHIESTA(Stato, Priorita, Data);


CREATE INDEX idx_unita_richiesta
ON UNITA (IDRichiesta);

