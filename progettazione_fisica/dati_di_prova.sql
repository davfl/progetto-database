INSERT INTO PERSONA VALUES
('RSSMRA80A01H501U','Mario','Rossi','1980-01-01','m.rossi@mail.it','2023-01-10','tecnico','00100','10','Via Roma'),
('BNCLGI85B12F205X','Luigi','Bianchi','1985-02-12','l.bianchi@mail.it','2023-01-12','medico','20100','5','Via Milano'),
('VRDLCA90C22D612Z','Luca','Verdi','1990-03-22','l.verdi@mail.it','2023-01-15','donatore','40100','8','Via Napoli'),
('NRAFNC75D10H501K','Franca','Neri','1975-04-10','f.neri@mail.it','2023-02-01','medico','50100','3','Via Firenze'),
('PLLMRA95E30F205J','Marco','Pellegrini','1995-05-30','m.pelle@mail.it','2023-02-05','tecnico','70100','12','Via Bari'),
('AAAAAA80A01H501A','Marco','Pellegrini','1995-05-30','m.df@mail.it','2023-02-05','tecnico','70100','12','Via Bari'),
('BBBBBB80A01H501B','Marco','Pellegrini','1995-05-30','m.xvc@mail.it','2023-02-05','tecnico','70100','12','Via Bari'),
('CCCCCC80A01H501C','Marco','Pellegrini','1995-05-30','m.cv@mail.it','2023-02-05','tecnico','70100','12','Via Bari'),
('DDDDDD80A01H501D','Luca','Verdi','1990-03-22','l.verdvcxvi@mail.it','2023-01-15','medico','40100','8','Via Napoli'),
('EEEEEE80A01H501E','Luca','Verdi','1990-03-22','l.verddvvi@mail.it','2023-01-15','medico','40100','8','Via Napoli'),
('FFFFFF80A01H501F','Luca','Verdi','1990-03-22','l.vervvdi@mail.it','2023-01-15','medico','40100','8','Via Napoli'),
('VRDLCA90C22D612a','Luca','rossi','1990-03-22','l.rossi@mdfail.it','2023-01-15','donatore','40100','8','Via Napoli');



INSERT INTO TELEFONO VALUES
('3331111111','RSSMRA80A01H501U'),
('3332222222','BNCLGI85B12F205X'),
('3333333333','VRDLCA90C22D612Z'),
('3334444444','NRAFNC75D10H501K'),
('3335555555','PLLMRA95E30F205J');
INSERT INTO MAGAZZINO (Descrizione,Tipologia,Stato,Capacita) VALUES
('Magazzino Nord','principale','attivo',100),
('Magazzino Sud','secondario','attivo',80),
('Magazzino Est','secondario','attivo',60),
('Magazzino Ovest','secondario','manutenzione',50),
('Deposito Centrale','centrale','attivo',200);
INSERT INTO REFRIGERATORE (Capacita,Marca,Modello,Magazzino) VALUES
(300,'Bosch','B100',1),
(250,'LG','L200',2),
(200,'Samsung','S300',3),
(150,'Whirlpool','W400',4),
(400,'Bosch','B500',5);
INSERT INTO TECNICO VALUES
('RSSMRA80A01H501U','2020-01-01','IT60X0542811101000000123456','tecnico',NULL),
('PLLMRA95E30F205J','2021-03-10','IT60X0542811101000000654321','addetto stoccaggio',1),
('AAAAAA80A01H501A','2019-06-01','IT60X0542811101000000111111','direttore tecnico',NULL),
('BBBBBB80A01H501B','2018-04-01','IT60X0542811101000000222222','tecnico',NULL),
('CCCCCC80A01H501C','2022-07-01','IT60X0542811101000000333333','tecnico',NULL);
INSERT INTO MEDICO VALUES
('BNCLGI85B12F205X','2015-01-01','IT60X0542811101000000444444','specialista'),
('NRAFNC75D10H501K','2016-02-01','IT60X0542811101000000555555','assistente medico'),
('DDDDDD80A01H501D','2017-03-01','IT60X0542811101000000666666','specialista'),
('EEEEEE80A01H501E','2018-04-01','IT60X0542811101000000777777','assistente medico'),
('FFFFFF80A01H501F','2019-05-01','IT60X0542811101000000888888','specialista');
INSERT INTO SPECIALISTA VALUES
('BNCLGI85B12F205X','Ematologia'),
('DDDDDD80A01H501D','Oncologia'),
('FFFFFF80A01H501F','Immunologia');
--('GGGGGG80A01H501G','Cardiologia'),
--('HHHHHH80A01H501H','Chirurgia');
INSERT INTO DIRETTORE_TECNICO (CodiceFiscaleTecnico,Periodo) VALUES
('AAAAAA80A01H501A','2022-2024');
--('BBBBBB80A01H501B','2021-2023'),
--('CCCCCC80A01H501C','2020-2022'),
--('RSSMRA80A01H501U','2023-2025'),
--('PLLMRA95E30F205J','2024-2026');
INSERT INTO SALA (Stato,Descrizione,Superficie) VALUES
('libera','Sala prelievi',40),
('occupata','Sala analisi',50),
('manutenzione','Sala strumenti',30),
('libera','Sala visite',45),
('chiusa','Sala emergenze',60);
/*INSERT INTO VISITA_PRELIMINARE (DataPrenotazione,Stato) VALUES
('2024-01-01','prenotata'),
('2024-01-02','completata'),
('2024-01-03','annullata'),
('2024-01-04','prenotata'),
('2024-01-05','non presentato');*/
INSERT INTO OSPEDALE VALUES
('San Raffaele','Milano','20100','1','Via Olgettina'),
('Gemelli','Roma','00100','10','Via Gemelli'),
('Careggi','Firenze','50100','5','Via Careggi'),
('Policlinico','Bari','70100','8','Via Policlinico'),
('Molinetto','Brescia','25100','2','Via Molinetto');
INSERT INTO RICHIESTA (Stato,Priorita,MotivazioneClinica,NomeOspedale,CittaOspedale,Tecnico,Data) VALUES
('aperta','alta','Trapianto urgente','Gemelli','Roma','RSSMRA80A01H501U','2024-02-01'),
('in_lavorazione','media','Trasfusione','San Raffaele','Milano','RSSMRA80A01H501U','2024-02-02'),
('completata','bassa','Scorta sangue','Careggi','Firenze','BBBBBB80A01H501B','2024-02-03'),
('annullata','media','Errore richiesta','Molinetto','Brescia','CCCCCC80A01H501C','2024-02-04'),
('rifiutata','urgente','Non compatibile','Policlinico','Bari','RSSMRA80A01H501U','2024-02-05'),
('aperta','urgente','Non compatibile','Policlinico','Bari','RSSMRA80A01H501U','2024-02-05'),
('aperta','urgente','Non compatibile','San Raffaele','Milano','RSSMRA80A01H501U','2024-02-07');

/*INSERT INTO DONAZIONE (DataPrenotazione,Stato,Tipologia,PressioneMonitorata) VALUES
('2024-01-01','prenotata','sangue','120/80'),
('2024-01-02','completata','plasma','125/85'),
('2024-01-03','annullata','midollo',''),
('2024-01-04','prenotata','sangue','118/78'),
('2024-01-05','non presentato','plasma','');*/
INSERT INTO ASSEGNA VALUES
('RSSMRA80A01H501U','2024-03-01',1,'AAAAAA80A01H501A'),
--('PLLMRA95E30F205J','2024-03-02',2,'BBBBBB80A01H501B'),
--('BBBBBB80A01H501B','2024-03-03',3,'CCCCCC80A01H501C'),
--('CCCCCC80A01H501C','2024-03-04',4,'RSSMRA80A01H501U'),
--('RSSMRA80A01H501U','2024-03-05',5,'PLLMRA95E30F205J');
INSERT INTO PRELIEVO_MIDOLLO VALUES
(3,'totale','Anestesia generale','standard'),
(5,'locale','Anestesia locale','ridotto'),
(1,'nessuna','Nessuna anestesia','test'),
(2,'locale','Locale','standard'),
(4,'totale','Completa','complesso');
INSERT INTO UNITA
(GruppoSanguigno,Tipologia,DataScadenza,Quantita,Analizzato,Idoneo,IDDonazione,Midollo,IDRichiesta,IDRefrigeratore)
VALUES
('A+','sacca','2024-06-01',450,true,true,1,NULL,1,1),
('0-','sacca','2024-06-05',500,true,true,2,NULL,2,2),
('B+','provetta','2024-05-15',50,false,NULL,3,3,3,3),
('AB+','sacca','2024-06-10',480,true,false,4,NULL,4,4),
('A-','provetta','2024-05-20',40,false,NULL,5,5,5,5),
('A-','provetta','2024-05-20',40,false,NULL,5,NULL,5,5);


INSERT INTO TIPOLOGIA_CONTROLLO VALUES
('Pressione',1,'mmHg',120),
('Temperatura',2,'°C',36),
('Battito',3,'bpm',70),
('Saturazione',4,'%',98),
('Emoglobina',5,'g/dL',14);
INSERT INTO ORDINE (Data,Descrizione,CodiceFiscaleTecnico) VALUES
('2024-01-10','Acquisto strumenti laboratorio','AAAAAA80A01H501A'),
---('2024-01-12','Materiale prelievo','BBBBBB80A01H501B'),
--('2024-01-15','Strumenti chirurgici','CCCCCC80A01H501C'),
--('2024-01-18','Manutenzione sale','RSSMRA80A01H501U'),
--('2024-01-20','Reagenti analisi','PLLMRA95E30F205J');
INSERT INTO STRUMENTO VALUES
(1,1,'Centrifuga','Centrifuga sangue',1200,'disponibile',1,2),
--(2,2,'Microscopio','Ottico',800,'disponibile',2,1),
--(3,3,'Bisturi','Chirurgico',50,'manutenzione',3,10),
--(4,4,'Monitor','Parametri vitali',300,'disponibile',4,3),
--(5,5,'Frigorifero','Farmaci',1500,'guasto',5,1);
/*INSERT INTO PRENOTAZIONE_DONAZIONE VALUES
('2024-01-10','09:00','VRDLCA90C22D612Z','BNCLGI85B12F205X',1,1),
('2024-01-11','10:00','VRDLCA90C22D612Z','NRAFNC75D10H501K',2,2),
('2024-01-12','11:00','VRDLCA90C22D612Z','BNCLGI85B12F205X',3,3),
('2024-01-13','12:00','VRDLCA90C22D612Z','NRAFNC75D10H501K',4,4),
('2024-01-14','13:00','VRDLCA90C22D612Z','BNCLGI85B12F205X',5,5);
('2028-01-11','13:00','VRDLCA90C22D612Z','DDDDDD80A01H501D',2)*/

--call prenota_donazione('2028-01-11','13:00','VRDLCA90C22D612Z','DDDDDD80A01H501D',2, 'sangue')
--call prenota_donazione('2029-01-12','13:00','VRDLCA90C22D612Z','DDDDDD80A01H501D',2, 'sangue')
call prenotazione_donazione('2029-01-12','13:00','VRDLCA90C22D612Z','DDDDDD80A01H501D',2, 'sangue')
call prenotazione_donazione('2026-06-16','13:00','VRDLCA90C22D612Z','DDDDDD80A01H501D',2, 'sangue')
call prenotazione_donazione('2027-06-16','13:00','VRDLCA90C22D612Z','DDDDDD80A01H501D',2, 'sangue')


call prenotazione_donazione('2028-01-18','13:00','VRDLCA90C22D612Z','DDDDDD80A01H501D',2, 'sangue')
call prenotazione_donazione('2030-01-18','13:00','VRDLCA90C22D612Z','DDDDDD80A01H501D',2, 'sangue')


call prenotazione_donazione('2030-01-18','13:00','VRDLCA90C22D612a','DDDDDD80A01H501D',2, 'sangue')

call prenotazione_donazione('2027-01-18','13:00','VRDLCA90C22D612a','DDDDDD80A01H501D',2, 'sangue')



call prenotazione_donazione('2026-02-25','13:00','VRDLCA90C22D612a','DDDDDD80A01H501D',2, 'sangue')


call prenotazione_donazione('2026-02-26','13:00','VRDLCA90C22D612a','DDDDDD80A01H501D',2, 'sangue')


/*INSERT INTO PRENOTAZIONE_VISITA_PRELIMINARE VALUES
('2024-01-10','09:00','VRDLCA90C22D612Z','BNCLGI85B12F205X',1,1),
('2028-01-11','10:00','VRDLCA90C22D612Z','DDDDDD80A01H501D',2,5);*/

call prenota_visita_preliminare('2028-01-12','13:00','VRDLCA90C22D612Z','DDDDDD80A01H501D',2);
call prenota_visita_preliminare('2029-01-12','13:00','VRDLCA90C22D612Z','DDDDDD80A01H501D',2);
call prenota_visita_preliminare('2026-01-16','17:00','VRDLCA90C22D612Z','DDDDDD80A01H501D',2);
call prenota_visita_preliminare('2026-01-16','18:00','VRDLCA90C22D612Z','DDDDDD80A01H501D',2);
call prenota_visita_preliminare('2026-01-17','20:00','VRDLCA90C22D612Z','DDDDDD80A01H501D',2);
call prenota_visita_preliminare('2027-01-17','20:00','VRDLCA90C22D612a','BNCLGI85B12F205X',2);

call prenota_visita_preliminare('2024-01-17','22:00','VRDLCA90C22D612a','BNCLGI85B12F205X',2);
call prenota_visita_preliminare('2028-01-18','15:00','VRDLCA90C22D612a','BNCLGI85B12F205X',2);

call prenota_visita_preliminare('2029-01-18','15:00','VRDLCA90C22D612a','BNCLGI85B12F205X',2);
call prenota_visita_preliminare('2030-01-18','15:00','VRDLCA90C22D612a','BNCLGI85B12F205X',2);
call prenota_visita_preliminare('2027-01-18','15:00','VRDLCA90C22D612a','BNCLGI85B12F205X',2);



call prenota_visita_preliminare('2024-01-17','22:00','VRDLCA90C22D612a','BNCLGI85B12F205X',2);
call prenota_visita_preliminare('2026-01-22','15:00','VRDLCA90C22D612a','BNCLGI85B12F205X',2);

call prenota_visita_preliminare('2026-02-26','15:00','VRDLCA90C22D612a','BNCLGI85B12F205X',2);



call prenota_visita_preliminare('2024-01-18','22:00','VRDLCA90C22D612a','BNCLGI85B12F205X',2);
call prenota_visita_preliminare('2026-01-23','15:00','VRDLCA90C22D612a','BNCLGI85B12F205X',2);

call prenota_visita_preliminare('2026-02-27','15:00','VRDLCA90C22D612a','BNCLGI85B12F205X',2);


INSERT INTO LABORATORIO (OrarioApertura,OrarioChiusura) VALUES
('08:00','16:00'),
('09:00','17:00'),
('07:00','15:00'),
('10:00','18:00'),
('08:30','16:30');
INSERT INTO ANALISI VALUES
('BNCLGI85B12F205X','2024-02-01','09:00',true,1,1);
--('DDDDDD80A01H501D','2024-02-02','10:00',true,2,2),
--('FFFFFF80A01H501F','2024-02-03','11:00',false,3,3),
--('BNCLGI85B12F205X','2024-02-04','12:00',true,4,4),
--('DDDDDD80A01H501D','2024-02-05','13:00',true,5,5);
INSERT INTO REFERTO (Idoneita,DataEmissione,VisitaPreliminare,Specialista) VALUES
(true,'2024-01-11',1,'BNCLGI85B12F205X'),
(true,'2024-01-12',2,'DDDDDD80A01H501D'),
(false,'2024-01-13',3,'FFFFFF80A01H501F'),
(true,'2024-01-14',4,'BNCLGI85B12F205X'),
(true,'2024-01-15',5,'DDDDDD80A01H501D'),
(true,'2024-01-15',9 ,'DDDDDD80A01H501D'),
(true,'2024-01-15',14 ,'DDDDDD80A01H501D'),
(true,'2024-01-15',24 ,'DDDDDD80A01H501D'),
(false,'2024-01-15',24 ,'DDDDDD80A01H501D'),
(true,'2027-01-17',33 ,'BNCLGI85B12F205X'),
(true,'2024-01-18',36,'BNCLGI85B12F205X'),
(true,'2028-01-18',37,'BNCLGI85B12F205X'),

(true,'2029-02-18',38,'BNCLGI85B12F205X'),
(true,'2030-02-18',39,'BNCLGI85B12F205X'),

(false,'2027-02-18',40,'BNCLGI85B12F205X'),

(true,'2024-01-18',41,'BNCLGI85B12F205X'),

(false,'2026-01-22',42,'BNCLGI85B12F205X'),

(true,'2024-01-19',43,'BNCLGI85B12F205X'),


(false,'2026-01-24',44,'BNCLGI85B12F205X');



INSERT INTO PRELEVA VALUES
(1,'2024-02-10','09:00','RSSMRA80A01H501U'),
(2,'2024-02-11','10:00','BBBBBB80A01H501B'),
(3,'2024-02-12','11:00','CCCCCC80A01H501C'),
(4,'2024-02-13','12:00','RSSMRA80A01H501U'),
(5,'2024-02-14','13:00','PLLMRA95E30F205J');
INSERT INTO PRESCRIVE VALUES
('BNCLGI85B12F205X',1,'Analisi completa'),
('NRAFNC75D10H501K',2,'Prelievo sangue'),
('DDDDDD80A01H501D',3,'Analisi midollo'),
('FFFFFF80A01H501F',4,'Controllo post donazione'),
('BNCLGI85B12F205X',5,'Test compatibilità');
INSERT INTO TIPOLOGIA_ANALISI VALUES
('Emoglobina','BNCLGI85B12F205X','2024-02-01','09:00','g/dL','14'),
('Globuli Rossi','DDDDDD80A01H501D','2024-02-02','10:00','mil/ml','5'),
('Leucociti','FFFFFF80A01H501F','2024-02-03','11:00','mil/ml','7'),
('Piastrine','BNCLGI85B12F205X','2024-02-04','12:00','mil/ml','250'),
('Ferritina','DDDDDD80A01H501D','2024-02-05','13:00','ng/ml','120');
INSERT INTO VALORE VALUES
('Emoglobina',1,'g/dL','Normale','12-16','Valore regolare');
--('Globuli Rossi',2,'mil/ml','Normale','4-6','Nella norma'),
---('Leucociti',3,'mil/ml','Basso','4-10','Sotto soglia'),
--('Piastrine',4,'mil/ml','Normale','150-400','Ok'),
--('Ferritina',5,'ng/ml','Normale','30-300','Valore corretto');
