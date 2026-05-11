-- =====================
-- PERSONA ok
-- =====================
CREATE TABLE PERSONA (
    CodiceFiscale CHAR(16) PRIMARY KEY,
    Nome VARCHAR(50) NOT NULL,
    Cognome VARCHAR(50) NOT NULL,
    DataNascita DATE NOT NULL,
    Email VARCHAR(255) NOT NULL UNIQUE,
    DataRegistrazione DATE NOT NULL,
	Tipologia VARCHAR(10) NOT NULL,  ---DEVE ESSERE NUM
    Cap CHAR(5) NOT NULL,
    NumeroCivico VARCHAR(10) NOT NULL,
    Via VARCHAR(50) NOT NULL,
    Stato BOOLEAN  NOT NULL DEFAULT TRUE,
    CHECK (Tipologia in ('tecnico','donatore','medico'))

);

-- =====================
-- TELEFONO ok
-- =====================
CREATE TABLE TELEFONO (
    Numero VARCHAR(20),
    CodiceFiscale CHAR(16) NOT NULL,
    PRIMARY KEY (Numero, CodiceFiscale),
    FOREIGN KEY (CodiceFiscale) REFERENCES PERSONA ON DELETE CASCADE ON UPDATE CASCADE
);

-- =====================
-- MAGAZZINO ok
-- =====================
CREATE TABLE MAGAZZINO (
    ID SERIAL PRIMARY KEY,
    Descrizione VARCHAR(100),
    Tipologia VARCHAR(30),
    Stato VARCHAR(30),
    Capacita INT
);

-- =====================
-- REFRIGERATORE OK
-- =====================
CREATE TABLE REFRIGERATORE (
    ID SERIAL PRIMARY KEY,
    Capacita SMALLINT,
    Marca VARCHAR(30),
    Modello VARCHAR(30),
    Magazzino INT NOT NULL REFERENCES MAGAZZINO(ID)
);


-- =====================
-- TECNICO ok
-- =====================
CREATE TABLE TECNICO (
    CodiceFiscale CHAR(16) PRIMARY KEY,
    DataAssunzione DATE NOT NULL,
    IBAN CHAR(27) NOT NULL,
    Tipologia VARCHAR(20) NOT NULL,
    IDMagazzino INT,
    FOREIGN KEY (CodiceFiscale) REFERENCES PERSONA ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (IDMagazzino) REFERENCES MAGAZZINO ON DELETE SET NULL ON UPDATE CASCADE,
    CHECK (Tipologia in ('tecnico','addetto stoccaggio','direttore tecnico')),
    CHECK (
    (Tipologia = 'addetto stoccaggio' AND IDMagazzino IS NOT NULL)
    OR
    (Tipologia <> 'addetto stoccaggio' AND IDMagazzino IS NULL)
    )
);

-- =====================
-- MEDICO ok
-- =====================
CREATE TABLE MEDICO (
    CodiceFiscale CHAR(16) PRIMARY KEY,
    DataAssunzione DATE NOT NULL,
    IBAN CHAR(27) NOT NULL,
    Tipologia VARCHAR(20),
    FOREIGN KEY (CodiceFiscale) REFERENCES PERSONA ON DELETE RESTRICT ON UPDATE CASCADE,
    CHECK (Tipologia in ('specialista','assistente medico'))

);

-- =====================
-- SPECIALISTA ok
-- =====================
CREATE TABLE SPECIALISTA (
    CodiceFiscaleSpecialista CHAR(16) PRIMARY KEY,
    Specializzazione VARCHAR(50) NOT NULL,
    FOREIGN KEY (CodiceFiscaleSpecialista) REFERENCES MEDICO ON DELETE CASCADE ON UPDATE CASCADE
);

-- =====================
-- DIRETTORE TECNICO ok
-- =====================
CREATE TABLE DIRETTORE_TECNICO (
    CodiceFiscaleTecnico CHAR(16) PRIMARY KEY,
    Periodo VARCHAR(30) NOT NULL,
    ID SERIAL UNIQUE NOT NULL,
    FOREIGN KEY (CodiceFiscaleTecnico) REFERENCES TECNICO ON DELETE CASCADE ON UPDATE CASCADE
);

-- =====================
-- SALA ok
-- =====================
CREATE TABLE SALA (
    CodiceSala SERIAL PRIMARY KEY,
    Stato VARCHAR(30) NOT NULL,
    Descrizione VARCHAR(100) NOT NULL,
    Superficie INT NOT NULL,
    CHECK (Stato IN ('libera', 'occupata', 'manutenzione', 'chiusa'))
);

-- =====================
-- ASSEGNA ok
-- =====================
CREATE TABLE ASSEGNA (
    Tecnico CHAR(16),
    Data DATE,
    Sala INT NOT NULL,
    DirettoreTecnico CHAR(16) NOT NULL,
    PRIMARY KEY (Tecnico, Data),
    UNIQUE (Data, Sala),
    FOREIGN KEY (Tecnico) REFERENCES TECNICO,
    FOREIGN KEY (DirettoreTecnico) REFERENCES DIRETTORE_TECNICO ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (Sala) REFERENCES SALA ON DELETE CASCADE ON UPDATE CASCADE
);

-- =====================
-- VISITA PRELIMINARE ok
-- =====================
CREATE TABLE VISITA_PRELIMINARE (
    ID SERIAL PRIMARY KEY,
    DataPrenotazione DATE NOT NULL,
    Stato VARCHAR(20) NOT NULL,
    CHECK (Stato in ('prenotata','annullata','completata','non presentato'))
);

-- =====================
-- OSPEDALE ok
-- =====================
CREATE TABLE OSPEDALE (
    Nome VARCHAR(50),
    Citta VARCHAR(50),
    Cap CHAR(5) NOT NULL,
    NumeroCivico VARCHAR(10) NOT NULL,
    Via VARCHAR(100) NOT NULL,
    PRIMARY KEY (Nome, Citta)
);

----ok
CREATE TABLE RICHIESTA (
    ID SERIAL PRIMARY KEY,
    Stato VARCHAR(30) NOT NULL,
    Priorita VARCHAR(10) NOT NULL,
    MotivazioneClinica VARCHAR(200),
    NomeOspedale VARCHAR(50) NOT NULL,
    CittaOspedale VARCHAR(50) NOT NULL,
    Tecnico CHAR(16) NOT NULL,
    Data DATE NOT NULL,
    FOREIGN KEY (NomeOspedale, CittaOspedale) REFERENCES OSPEDALE(Nome, Citta) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (Tecnico) REFERENCES TECNICO(CodiceFiscale) ON DELETE RESTRICT ON UPDATE CASCADE,
    CHECK (Priorita in ('bassa','media','alta','urgente')),
	CHECK (Stato IN ('aperta','in_lavorazione','completata','annullata','rifiutata'))
);




-- =====================
-- DONAZIONE
-- =====================
CREATE TABLE DONAZIONE (
    ID SERIAL PRIMARY KEY,
    DataPrenotazione DATE NOT NULL,
    Stato VARCHAR(30) NOT NULL,
    Tipologia VARCHAR(30) NOT NULL,
    PressioneMonitorata VARCHAR(30)
    CHECK (Stato in ('prenotata','annullata','completata','non presentato')),
    CHECK (Tipologia IN ('sangue', 'plasma', 'midollo'))
);

-- =====================
-- PRELIEVO MIDOLLO ok
-- =====================
CREATE TABLE PRELIEVO_MIDOLLO (
    IDDonazione INT PRIMARY KEY,
    TipoAnestesia VARCHAR(30) NOT NULL,
    InfoAnestesia TEXT,
    Tipo VARCHAR(30) NOT NULL,
    FOREIGN KEY (IDDonazione) REFERENCES DONAZIONE ON DELETE CASCADE ON UPDATE CASCADE,
    CHECK (TipoAnestesia in('locale','totale','nessuna'))
);

-- =====================
-- UNITÀ DA ANALIZZARE ok
-- =====================
CREATE TABLE UNITA(
    ID SERIAL PRIMARY KEY,
    GruppoSanguigno VARCHAR(3),--da fare come enum.
    Tipologia VARCHAR(20) NOT NULL,
    DataScadenza DATE NOT NULL,
	Quantita INT NOT NULL,
	Analizzato BOOL NOT NULL,
	Idoneo BOOL,
    IDDonazione INT,
    Midollo INT,
	IDRichiesta INT,
	IDRefrigeratore INT NOT NULL,
    FOREIGN KEY (IDDonazione) REFERENCES DONAZIONE ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (Midollo) REFERENCES PRELIEVO_MIDOLLO(IDDonazione) ON DELETE RESTRICT ON UPDATE CASCADE, 
	FOREIGN KEY (IDRichiesta) REFERENCES Richiesta(ID) ON DELETE RESTRICT ON UPDATE CASCADE, 
	FOREIGN KEY (IDRefrigeratore) REFERENCES Refrigeratore(ID) ON DELETE CASCADE ON UPDATE CASCADE, 
    CHECK (GruppoSanguigno IN ('0+','0-','A+','A-','B+','B-','AB+','AB-')),
	CHECK (Tipologia IN ('provetta', 'sacca'))
);

-- =====================
-- TIPOLOGIA CONTROLLO  ok
-- =====================
CREATE TABLE TIPOLOGIA_CONTROLLO (
    TipoControllo VARCHAR(50),
    IDVisitaPreliminare INT,
    UnitaDiMisura VARCHAR(10) NOT NULL,
    ValoreMisurazione INT NOT NULL,
    PRIMARY KEY (TipoControllo, IDVisitaPreliminare),
    FOREIGN KEY (IDVisitaPreliminare) REFERENCES VISITA_PRELIMINARE ON DELETE CASCADE ON UPDATE CASCADE
);

-- =====================
-- ORDINEok 
-- =====================
CREATE TABLE ORDINE (
    ID SERIAL PRIMARY KEY,
    Data DATE NOT NULL,
    Descrizione VARCHAR(100),
    CodiceFiscaleTecnico CHAR(16) NOT NULL,
    FOREIGN KEY (CodiceFiscaleTecnico) REFERENCES DIRETTORE_TECNICO ON DELETE RESTRICT ON UPDATE CASCADE
);

-- =====================
-- STRUMENTO ok
-- =====================
CREATE TABLE STRUMENTO (
    ID SERIAL,
    Sala INT NOT NULL,
    Nome VARCHAR(50) NOT NULL,
    Descrizione VARCHAR(100),
    Prezzo NUMERIC(10,2) NOT NULL,
    Stato VARCHAR(30) NOT NULL, --enum
    Ordine INT NOT NULL,
    Quantita INT NOT NULL,
    PRIMARY KEY (ID, Sala),
    FOREIGN KEY (Sala) REFERENCES SALA ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (Ordine) REFERENCES ORDINE ON DELETE CASCADE ON UPDATE CASCADE,
    CHECK (Stato in ('disponibile', 'guasto', 'manutenzione'))
);



-- =====================
-- PRENOTAZIONE DONAZIONE ok
-- =====================
CREATE TABLE PRENOTAZIONE_DONAZIONE (
    Data DATE,
    Ora TIME,
    Persona CHAR(16),
    Medico CHAR(16) NOT NULL,
    Sala INT NOT NULL,
    IDDonazione INT NOT NULL,
    PRIMARY KEY (Data, Ora, Persona),
    UNIQUE (Medico, Data, Ora),
    FOREIGN KEY (Persona) REFERENCES PERSONA ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (Medico) REFERENCES MEDICO ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (Sala) REFERENCES SALA ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (IDDonazione) REFERENCES DONAZIONE ON DELETE CASCADE ON UPDATE CASCADE
);

-- =====================
-- PRENOTAZIONE VISITA PRELIMINARE ok
-- =====================
CREATE TABLE PRENOTAZIONE_VISITA_PRELIMINARE (
    Data DATE,
    Ora TIME,
    Persona CHAR(16),
    Specialista CHAR(16) NOT NULL,
    Sala INT NOT NULL,
    IDVisitaPreliminare INT NOT NULL,
    PRIMARY KEY (Data, Ora, Persona),
    UNIQUE (Specialista, Data, Ora),
    FOREIGN KEY (Persona) REFERENCES PERSONA ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (Specialista) REFERENCES SPECIALISTA ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (Sala) REFERENCES SALA ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (IDVisitaPreliminare) REFERENCES VISITA_PRELIMINARE ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE LABORATORIO (
    CodiceLaboratorio SERIAL PRIMARY KEY,
    OrarioApertura TIME NOT NULL,
    OrarioChiusura TIME NOT NULL
);
----------------------------------------------------OK
CREATE TABLE ANALISI (
    CFMedico CHAR(16),
    DataAnalisi DATE,
    OraAnalisi TIME ,
    Risultato bool NOT NULL,
    Laboratorio INTEGER NOT NULL,
    Unita INTEGER NOT NULL,
    PRIMARY KEY (CFMedico, DataAnalisi, OraAnalisi),
    FOREIGN KEY (CFMedico) REFERENCES Specialista(CodiceFiscaleSpecialista) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (Laboratorio) REFERENCES LABORATORIO(CodiceLaboratorio) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (Unita) REFERENCES Unita(ID) ON DELETE RESTRICT ON UPDATE CASCADE
    
);

CREATE TABLE REFERTO (
    CodiceReferto SERIAL PRIMARY KEY,
    Idoneita BOOLEAN NOT NULL,
    DataEmissione DATE NOT NULL,
    VisitaPreliminare INTEGER NOT NULL,
    Specialista CHAR(16) NOT NULL,
    FOREIGN KEY (VisitaPreliminare) REFERENCES Visita_Preliminare(ID) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (Specialista) REFERENCES SPECIALISTA(CodiceFiscaleSpecialista) ON DELETE RESTRICT ON UPDATE CASCADE
);


-- =====================
-- PRELEVA ok
-- =====================
CREATE TABLE PRELEVA (
    IDRichiesta INTEGER PRIMARY KEY,
    Data DATE NOT NULL,
    Ora TIME NOT NULL,
    Tecnico VARCHAR(16) NOT NULL,
    FOREIGN KEY (IDRichiesta) REFERENCES Richiesta(ID) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (Tecnico) REFERENCES TECNICO(CodiceFiscale) ON DELETE CASCADE ON UPDATE CASCADE
);


CREATE TABLE PRESCRIVE (
    Medico VARCHAR(16),
    Ordine INTEGER,
    Prescrizione VARCHAR(100),
    PRIMARY KEY (Medico, Ordine),
    FOREIGN KEY (Medico) REFERENCES MEDICO(CodiceFiscale) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (Ordine) REFERENCES ORDINE(ID) ON DELETE CASCADE ON UPDATE CASCADE  
);

CREATE TABLE TIPOLOGIA_ANALISI (
    NomeAnalisi VARCHAR(20),
    AnalisiCF VARCHAR(16),
    AnalisiData DATE,
    AnalisiOra TIME,
    UnitaDiMisura VARCHAR(10) NOT NULL,
    ValoreMisurazione VARCHAR(30) NOT NULL,
    PRIMARY KEY (NomeAnalisi, AnalisiCF, AnalisiData, AnalisiOra),
    FOREIGN KEY (AnalisiCF, AnalisiData, AnalisiOra)
        REFERENCES ANALISI(CFMedico, DataAnalisi, OraAnalisi) ON DELETE CASCADE ON UPDATE CASCADE  
);

CREATE TABLE VALORE (
    NomeValore VARCHAR(20) NOT NULL,
    Referto INTEGER NOT NULL,
    UnitaDiMisura VARCHAR(10) NOT NULL,
    Risultato VARCHAR(20) NOT NULL,
    ValoriRiferimento VARCHAR(30) NOT NULL,
    Descrizione VARCHAR(200),
    PRIMARY KEY (NomeValore, Referto),
    FOREIGN KEY (Referto) REFERENCES REFERTO(CodiceReferto) ON DELETE CASCADE ON UPDATE CASCADE  
);






