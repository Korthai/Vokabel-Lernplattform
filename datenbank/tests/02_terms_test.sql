-- Tabelle: terms

-- Ausschließlich in vocabulary_test.db ausführen!
-- Voraussetzung: Leere languages- und terms-Tabellen
-- Tests einzeln ausführen.

-- TESTVORBEREITUNG
INSERT INTO languages (language_code, name)
VALUES
    ('de', 'Deutsch'),
    ('en', 'Englisch');

-- Kontrolle der Ausgangsdaten
SELECT * FROM languages;

-- T01: deutsches Wort Hund einfügen - Erwartung: erfolgreich
INSERT INTO terms (language_id, term)
SELECT id, 'Hund'
FROM languages AS language_id
WHERE language_code='de';

-- T02: englisches Wort dog einfügen - Erwartung: erfolgreich
INSERT INTO terms (language_id, term)
SELECT id, 'dog'
FROM languages
WHERE language_code = 'en';

-- T03: alle Begriffe aufrufen - Erwartung: Beide Begriffe mit korrekter Sprach-ID aus languages
SELECT * FROM terms;

-- T04: Hund erneut auf Deutsch einfügen - Erwartung: UNIQUE-Fehler
INSERT INTO terms (language_id, term)
SELECT id, 'Hund'
FROM languages AS language_id
WHERE language_code='de';

-- T05: ein Begriff in beiden Sprachen einfügen - Erwartung: beide erfolgreich
INSERT INTO terms (language_id, term)
SELECT id, 'Hand'
FROM languages AS language_id
WHERE language_code IN('de','en'); -- lässt sich mit weiteren Sprachen erweitern - ansonsten würde auch language_code='de' OR ... reichen

-- T06: arm und Arm in Deutsch einfügen - Erwartung: beide erfolgreich
INSERT INTO terms (language_id, term)
SELECT id, 'arm'
FROM languages AS language_id
WHERE language_code='de';

INSERT INTO terms (language_id, term)
SELECT id, 'Arm'
FROM languages AS language_id
WHERE language_code='de';

-- T07: Begriff mit nich-existentem FOREIGN-KEY einfügen - Erwartung: FOREIGN-KEY-Fehler
INSERT INTO terms(language_id, term)
VALUES (999,'Test'); --- MAX(id)+1 - evtl. darauf ändern

-- T08: Begriff mit NULL als Sprach-ID einfügen - Erwartung: NOT-NULL-Fehler
INSERT INTO terms(language_id, term)
VALUES (NULL,'Test');

-- T09: NULL als Begriff einfügen - Erwartung: NOT-NULL-Fehler
INSERT INTO terms (language_id, term)
SELECT id, NULL
FROM languages
WHERE language_code = 'de';

-- T10: leeren Begriff einfügen - Erwartung: CHECK-Fehler
INSERT INTO terms (language_id, term)
SELECT id, ''
FROM languages
WHERE language_code = 'de';

-- T11: Begriff mit führendem Leerzeichen einfügen - Erwartung: CHECK-Fehler
INSERT INTO terms (language_id, term)
SELECT id, ' Hund'
FROM languages
WHERE language_code = 'de';

-- T12: Begriff mit nachfolgendem Leerzeichen einfügen - Erwartung: CHECK-Fehler
INSERT INTO terms (language_id, term)
SELECT id, 'Hund '
FROM languages
WHERE language_code = 'de';

-- T13: Begriff ausschließlich mit Leerzeichen einfügen - Erwartung: CHECK-Fehler
INSERT INTO terms (language_id, term)
SELECT id, ' '
FROM languages
WHERE language_code = 'de';

-- T14: Begriff aus mehreren Wörtern einfügen (z.B.: Guten Morgen) - Erwartung erfolgreich
INSERT INTO terms (language_id, term)
SELECT id, 'Guten Morgen'
FROM languages
WHERE language_code = 'de';

-- T15: Begriff mit bereits vorhandener ID einfügen - Erwartung: PRIMARY-KEY-Fehler
INSERT INTO terms (id, language_id, term)
SELECT id, language_id, 'Test'
FROM terms
WHERE term = 'Hund';

-- T16: Auomatisch übergebene IDs überprüfen - Erwartung: number_of_terms=unique_ids
SELECT
    COUNT(*) AS number_of_terms,
    COUNT(DISTINCT id) AS unique_ids
FROM terms;

-- T17: Begriffstext ändern - Erwartung: Begriff geändert
UPDATE terms
SET term = 'Hallo'
WHERE term='Guten Morgen';

-- nach T17: Überprüfung Veränderung
SELECT *
FROM terms
WHERE term IN ('Hallo', 'Guten Morgen');

-- T18: Begriff in vorhandenes Wort einer Sprache ändern - Erwartung: UNIQUE-Fehler
UPDATE terms
SET term = 'Hand'
WHERE term='Hallo';

-- T19: Sprach-ID auf nicht existente Sprache ändern - Erwartung: FOREIGN-KEY-Fehler
UPDATE terms
SET language_id = 999 -- muss erhöht werden bei mehr begriffen (COUNT * FROM terms oder so) - beim nächsten Durchgang auf MAX(id)+1 ändern
WHERE term='Hallo';

-- T20: Begriff löschen - Erwartung: Löschung erfolgreich
DELETE FROM terms
WHERE term='Hallo';

-- nach T20: Überprüfung Löschung
SELECT *
FROM terms
WHERE term = 'Hallo';

-- T21: Sprach mit noch zugeordneten Begriffen löschen - Erwartung: FOREIGN-KEY-Fehler
DELETE FROM languages
WHERE language_code='en';

-- NACH TESTABSCHLUSS und ausschließlich in der Testdatenbank!!! - danach Änderungen in produktive Datenbank übernehmbar

-- Zuerst abhängige Datensätze löschen
DELETE FROM terms;

-- Anschließend Sprachen löschen
DELETE FROM languages;

-- Kontrolle: Beide Tabellen müssen leer sein
SELECT * FROM terms;
SELECT * FROM languages;

-- ALTERNATIVE SCHREIBWEISE FÜR INSERT
-- Hinweis für die weitere Entwicklung

-- Bisherige Schreibweise: INSERT INTO ... SELECT (z.B. T01)

-- Problem:
-- Existiert der Sprachcode nicht, liefert SELECT keine Ergebniszeile.
-- Es wird kein Datensatz eingefügt und kein Fehler ausgegeben.

-- Alternative Schreibweise:
-- INSERT INTO ... VALUES mit Unterabfrage

-- Beispiel:
-- INSERT INTO terms (language_id, term)
-- VALUES (
--     (SELECT id FROM languages
--      WHERE language_code = 'de'),
--     'Hund'
-- );

-- Vorteil:
-- Existiert die Sprache nicht, liefert die Unterabfrage NULL.
-- Aufgrund der NOT-NULL-Bedingung von language_id wird ein Fehler ausgegeben.


-- Mögliche Verwendung:
-- - T01, T02: Einzelne Begriffe einfügen
-- - T04: Duplikate überprüfen
-- - T06: Groß- und Kleinschreibung überprüfen
-- - T09 bis T14: Begriffseingaben überprüfen
-- - Spätere manuelle Vokabeleingabe über die UI
-- - Späterer CSV-Import einzelner Vokabeln

-- Entscheidung:
-- Für die aktuellen manuellen Tests wird zunächst INSERT INTO ... SELECT verwendet.
-- Die benötigten Sprachen werden in der Testvorbereitung angelegt und überprüft.
-- Bei der späteren Backend-Entwicklung muss sichergestellt werden, dass fehlende Sprachen und nicht ausgeführte Einfügungen erkannt werden.