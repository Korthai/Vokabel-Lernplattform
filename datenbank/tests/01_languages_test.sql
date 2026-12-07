-- Tabelle: languages

-- Ausschließlich in vocabulary_test.db ausführen!
-- Voraussetzung: Leere languages-Tabelle
-- Tests einzeln ausführen.


-- T01: Deutsch, Englisch einfügen - Erwartung: erfolgreich
INSERT INTO languages (language_code, name)
VALUES ('de', 'Deutsch'),('en', 'Englisch');

-- T02: Sprachen abrufen - Erwartung: Deutsch und Englisch
SELECT * FROM languages;

-- T03: Doppelter Sprachcode - Erwartung: UNIQUE-Fehler
INSERT INTO languages (language_code, name)
VALUES ('de', 'Deutsch');

-- T04: Leerer Sprachcode - Erwartung: CHECK-Fehler
INSERT INTO languages (language_code, name)
VALUES ('', 'Testsprache');

-- T05: Großgeschriebener Sprachcode - Erwartung: CHECK-Fehler
INSERT INTO languages (language_code, name)
VALUES ('FR', 'Französisch');

-- T06: Sprachcode mit äußeren Leerzeichen - Erwartung: CHECK-Fehler
INSERT INTO languages (language_code, name)
VALUES (' fr ', 'Französisch');

-- T07: NULL als Sprachcode - Erwartung: NOT-NULL-Fehler
INSERT INTO languages (language_code, name)
VALUES (NULL, 'Testsprache');

-- T08: Leerer Sprachname - Erwartung: CHECK-Fehler
INSERT INTO languages (language_code, name)
VALUES ('fr', '');

-- T09: Sprachname mit äußeren Leerzeichen - Erwartung: CHECK-Fehler
INSERT INTO languages (language_code, name)
VALUES ('fr', ' Französisch ');

-- T10: NULL als Sprachname - Erwartung: NOT-NULL-Fehler
INSERT INTO languages (language_code, name)
VALUES ('fr', NULL);

-- T11: Sprachname bearbeiten - Erwartung: German statt Deutsch
UPDATE languages
SET name = 'German'
WHERE language_code = 'de';

-- nach T11
SELECT * FROM languages
WHERE language_code = 'de';

-- nach T11: Ursprünglichen Namen wiederherstellen
UPDATE languages
SET name = 'Deutsch'
WHERE language_code = 'de';

-- T12: Sprache löschen - Erwartung: keine Ergebniszeilen
INSERT INTO languages (language_code, name)
VALUES ('es', 'Spanisch');

DELETE FROM languages
WHERE language_code = 'es';

SELECT * FROM languages
WHERE language_code = 'es';

-- T13: Doppelte ID - Erwartung: PRIMARY-KEY-Fehler
INSERT INTO languages (id, language_code, name)
SELECT id, 'it', 'Italienisch'
FROM languages
WHERE language_code = 'de';

-- T15: Automatische ID-Vergabe - Erwartung: zwei unterschiedliche IDs
SELECT
    COUNT(*) AS number_of_languages,
    COUNT(DISTINCT id) AS unique_ids
FROM languages;

-- NACH TESTABSCHLUSS und ausschließlich in der Testdatenbank!!! - danach Änderungen in produktive Datenbank übernehmbar
DELETE FROM languages;

-- Kontrolle: Tabelle muss wieder leer sein
SELECT * FROM languages;