-- Tabelle: terms

-- Nur in einer frischen SQLite-Testdatenbank ausführen.
-- Voraussetzung: Schema, Index, Trigger und Views vorhanden.
-- Voraussetzung: 00_testdaten.sql (A und B).
-- Fremdschlüsselprüfung muss aktiviert sein.
-- Die Fälle einzeln und in Dateireihenfolge ausführen.

-- TT01: alle Begriffe aufrufen - Erwartung: 8 Begriffe mit korrekter Sprach-ID aus languages
SELECT * FROM terms;

-- TT02: Hund erneut auf Deutsch einfügen - Erwartung: UNIQUE-Fehler
INSERT INTO terms (language_id, term)
SELECT id, 'Hund'
FROM languages AS language_id
WHERE language_code='de';

-- TT03: ein Begriff in beiden Sprachen einfügen - Erwartung: beide erfolgreich
INSERT INTO terms (language_id, term)
SELECT id, 'Hand'
FROM languages AS language_id
WHERE language_code IN('de','en'); -- lässt sich mit weiteren Sprachen erweitern - ansonsten würde auch language_code='de' OR ... reichen

-- TT04: arm und Arm in Deutsch einfügen - Erwartung: beide erfolgreich
INSERT INTO terms (language_id, term)
SELECT id, 'arm'
FROM languages AS language_id
WHERE language_code='de';

INSERT INTO terms (language_id, term)
SELECT id, 'Arm'
FROM languages AS language_id
WHERE language_code='de';

-- TT05: Begriff mit nich-existentem FOREIGN-KEY einfügen - Erwartung: FOREIGN-KEY-Fehler
INSERT INTO terms(language_id, term)
VALUES ((SELECT MAX(id) + 1 FROM languages), 'Test');

-- TT06: Begriff mit NULL als Sprach-ID einfügen - Erwartung: NOT-NULL-Fehler
INSERT INTO terms(language_id, term)
VALUES (NULL,'Test');

-- TT07: NULL als Begriff einfügen - Erwartung: NOT-NULL-Fehler
INSERT INTO terms (language_id, term)
SELECT id, NULL
FROM languages
WHERE language_code = 'de';

-- TT08: leeren Begriff einfügen - Erwartung: CHECK-Fehler
INSERT INTO terms (language_id, term)
SELECT id, ''
FROM languages
WHERE language_code = 'de';

-- TT09: Begriff mit führendem Leerzeichen einfügen - Erwartung: CHECK-Fehler
INSERT INTO terms (language_id, term)
SELECT id, ' Hund'
FROM languages
WHERE language_code = 'de';

-- TT10: Begriff mit nachfolgendem Leerzeichen einfügen - Erwartung: CHECK-Fehler
INSERT INTO terms (language_id, term)
SELECT id, 'Hund '
FROM languages
WHERE language_code = 'de';

-- TT11: Begriff ausschließlich mit Leerzeichen einfügen - Erwartung: CHECK-Fehler
INSERT INTO terms (language_id, term)
SELECT id, ' '
FROM languages
WHERE language_code = 'de';

-- TT12: Begriff aus mehreren Wörtern einfügen (z.B.: Guten Morgen) - Erwartung erfolgreich
INSERT INTO terms (language_id, term)
SELECT id, 'Guten Morgen'
FROM languages
WHERE language_code = 'de';

-- TT13: Begriff mit bereits vorhandener ID einfügen - Erwartung: PRIMARY-KEY-Fehler
INSERT INTO terms (id, language_id, term)
SELECT id, language_id, 'Test'
FROM terms
WHERE term = 'Hund';

-- TT14: Auomatisch übergebene IDs überprüfen - Erwartung: number_of_terms=unique_ids
SELECT
    COUNT(*) AS number_of_terms,
    COUNT(DISTINCT id) AS unique_ids
FROM terms;

-- TT15: Begriffstext ändern - Erwartung: Begriff geändert
UPDATE terms
SET term = 'Hallo'
WHERE term='Guten Morgen';

-- nach TT15: Überprüfung Veränderung
SELECT *
FROM terms
WHERE term IN ('Hallo', 'Guten Morgen');

-- TT16: Begriff in vorhandenes Wort einer Sprache ändern - Erwartung: UNIQUE-Fehler
UPDATE terms
SET term = 'Hand'
WHERE term='Hallo';

-- TT17: Sprach-ID auf nicht existente Sprache ändern - Erwartung: FOREIGN-KEY-Fehler
UPDATE terms
SET language_id = (SELECT MAX(id) + 1 FROM languages)
WHERE term='Hallo';

-- TT18 Begriff löschen - Erwartung: Löschung erfolgreich
DELETE FROM terms
WHERE term='Hallo';

-- nach TT18: Überprüfung Löschung
SELECT *
FROM terms
WHERE term = 'Hallo';

-- TT19: Sprach mit noch zugeordneten Begriffen löschen - Erwartung: FOREIGN-KEY-Fehler
DELETE FROM languages
WHERE language_code='en';

-- Aufräumen der DB
DELETE FROM translations;
DELETE FROM terms;
DELETE FROM languages;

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