-- Tabelle: languages

-- Nur in einer frischen SQLite-Testdatenbank ausführen.
-- Voraussetzung: Schema, Index, Trigger und Views vorhanden.
-- Voraussetzung: 00_testdaten.sql (A).
-- Fremdschlüsselprüfung muss aktiviert sein.
-- Die Fälle einzeln und in Dateireihenfolge ausführen.

-- LT01: Sprachen abrufen - Erwartung: Deutsch, Englisch und Französisch
SELECT * FROM languages;

-- LT02: Doppelter Sprachcode - Erwartung: UNIQUE-Fehler
INSERT INTO languages (language_code, name)
VALUES ('de', 'Deutsch');

-- LT03: Leerer Sprachcode - Erwartung: CHECK-Fehler
INSERT INTO languages (language_code, name)
VALUES ('', 'Testsprache');

-- LT04: Großgeschriebener Sprachcode - Erwartung: CHECK-Fehler
INSERT INTO languages (language_code, name)
VALUES ('FR', 'Französisch');

-- LT05: Sprachcode mit äußeren Leerzeichen - Erwartung: CHECK-Fehler
INSERT INTO languages (language_code, name)
VALUES (' fr ', 'Französisch');

-- LT06: NULL als Sprachcode - Erwartung: NOT-NULL-Fehler
INSERT INTO languages (language_code, name)
VALUES (NULL, 'Testsprache');

-- LT07: Leerer Sprachname - Erwartung: CHECK-Fehler
INSERT INTO languages (language_code, name)
VALUES ('it', '');

-- LT08: Sprachname mit äußeren Leerzeichen - Erwartung: CHECK-Fehler
INSERT INTO languages (language_code, name)
VALUES ('it', ' Französisch ');

-- LT09: NULL als Sprachname - Erwartung: NOT-NULL-Fehler
INSERT INTO languages (language_code, name)
VALUES ('it', NULL);

-- LT10: Sprachname bearbeiten - Erwartung: German statt Deutsch
UPDATE languages
SET name = 'German'
WHERE language_code = 'de';

-- nach LT10
SELECT * FROM languages
WHERE language_code = 'de';

-- nach LT10: Ursprünglichen Namen wiederherstellen
UPDATE languages
SET name = 'Deutsch'
WHERE language_code = 'de';

-- LT11: Sprache löschen - Erwartung: keine Ergebniszeilen
INSERT INTO languages (language_code, name)
VALUES ('es', 'Spanisch');

DELETE FROM languages
WHERE language_code = 'es';

SELECT * FROM languages
WHERE language_code = 'es';

-- LT12: Doppelte ID - Erwartung: PRIMARY-KEY-Fehler
INSERT INTO languages (id, language_code, name)
SELECT id, 'it', 'Italienisch'
FROM languages
WHERE language_code = 'de';

-- LT13: Automatische ID-Vergabe - Erwartung: drei unterschiedliche IDs
SELECT
    COUNT(*) AS number_of_languages,
    COUNT(DISTINCT id) AS unique_ids
FROM languages;

-- Aufräumen der DB
DELETE FROM translations;
DELETE FROM terms;
DELETE FROM languages;