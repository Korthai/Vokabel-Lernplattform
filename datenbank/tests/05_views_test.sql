-- View: v_translations

-- Ausschließlich in vocabulary_test.db ausführen!
-- Voraussetzung: Leere languages-, terms- und translations-Tabellen
-- Voraussetzung: View v_translations vorhanden
-- Tests einzeln ausführen.

-- TESTVORBEREITUNG
-- Sprachen anlegen
INSERT INTO languages (language_code, name)
VALUES
    ('de', 'Deutsch'),
    ('en', 'Englisch');

-- Begriffe anlegen
INSERT INTO terms (language_id, term)
SELECT id, 'Hund'
FROM languages
WHERE language_code = 'de';

INSERT INTO terms (language_id, term)
SELECT id, 'dog'
FROM languages
WHERE language_code = 'en';

INSERT INTO terms (language_id, term)
SELECT id, 'hound'
FROM languages
WHERE language_code = 'en';

INSERT INTO terms (language_id, term)
SELECT id, 'Katze'
FROM languages
WHERE language_code = 'de';

INSERT INTO terms (language_id, term)
SELECT id, 'cat'
FROM languages
WHERE language_code = 'en';

INSERT INTO terms (language_id, term)
SELECT id, 'Haus'
FROM languages
WHERE language_code = 'de';

INSERT INTO terms (language_id, term)
SELECT id, 'house'
FROM languages
WHERE language_code = 'en';

-- Übersetzungsverbindungen anlegen
INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Hund' AND t2.term = 'dog';

INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Hund' AND t2.term = 'hound';

INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Katze' AND t2.term = 'cat';

INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Haus' AND t2.term = 'house';

-- Kontrolle der Ausgangsdaten
SELECT * FROM languages;
SELECT * FROM terms;
SELECT * FROM translations;

-- T01: Attribute der View überprüfen - Erwartung: 9 Attribute mit korrekten Bezeichnungen
PRAGMA table_info(v_translations);

-- T02: Alle Übersetzungen abrufen und Anzahl vergleichen - Erwartung: 4 gespeicherte Verbindungen, 4 View-Zeilen, 4 eindeutige IDs
SELECT
    (SELECT COUNT(*) FROM translations) AS number_of_translations,
    COUNT(*) AS number_of_view_rows,
    COUNT(DISTINCT translation_id) AS unique_ids
FROM v_translations;

-- T03: Übersetzungsverbindung Hund - dog abrufen - Erwartung: Genau eine Verbindung mit korrekten Begriffs-IDs, Begriffstexten, Sprach-IDs und Sprachcodes
SELECT * FROM v_translations
WHERE term_a='Hund' AND term_b='dog';

-- T04: Alle Übersetzungsverbindungen von Hund abrufen - Erwartung: Genau zwei Verbindungen: Hund - dog und Hund - hound
SELECT * FROM v_translations
WHERE term_a='Hund' OR term_b='Hund';

-- T05: Übersetzungsverbindungen zwischen Deutsch und Englisch abrufen - Erwartung: 4 Verbindungen
SELECT * FROM v_translations
WHERE (language_a_code = 'de' AND language_b_code = 'en')
   OR (language_a_code = 'en' AND language_b_code = 'de');

-- T06: Neue Verbindung Katze – house in translations einfügen - Erwartung: neue Verbindung in VIEW, 5 Zeilen
INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Katze' AND t2.term = 'house';

-- Kontrolle
SELECT * FROM v_translations;

-- T07: Hund in Hunde ändern - Erwartung: Beide betroffenen Verbindungen zeigen Hunde
UPDATE terms
SET term = 'Hunde'
WHERE term = 'Hund';

-- Kontrolle
SELECT * FROM v_translations
WHERE term_a IN ('Hund', 'Hunde')
   OR term_b IN ('Hund', 'Hunde');

-- Ursprünglichen Zustand wiederherstellen
UPDATE terms
SET term = 'Hund'
WHERE term = 'Hunde';

-- Kontrolle: Wieder Hund statt Hunde
SELECT * FROM v_translations
WHERE term_a IN ('Hund', 'Hunde')
   OR term_b IN ('Hund', 'Hunde');

-- T08: Sprachcode en zu eng ändern - Erwartung: Betroffene Sprachcodes werden aktualisiert
UPDATE languages
SET language_code = 'eng'
WHERE language_code = 'en';

-- Kontrolle: eng statt en
SELECT * FROM v_translations;

-- Ursprünglichen Zustand wiederherstellen
UPDATE languages
SET language_code = 'en'
WHERE language_code = 'eng';

-- Kontrolle: Wieder en statt eng
SELECT * FROM v_translations;

-- T09: Katze - house zu Katze - hound ändern - Erwartung: Alte Verbindung verschwindet, neue erscheint
UPDATE translations
SET term_a_id = MIN((SELECT id FROM terms WHERE term = 'Katze'),(SELECT id FROM terms WHERE term = 'hound')),
    term_b_id = MAX((SELECT id FROM terms WHERE term = 'Katze'),(SELECT id FROM terms WHERE term = 'hound'))
WHERE term_a_id = MIN((SELECT id FROM terms WHERE term = 'Katze'),(SELECT id FROM terms WHERE term = 'house'))
AND term_b_id = MAX((SELECT id FROM terms WHERE term = 'Katze'),(SELECT id FROM terms WHERE term = 'house'));

-- Kontrolle der umgekehrten Sprachzuordnung - Erwartung: hound (en) - Katze (de)
SELECT *
FROM v_translations
WHERE term_a = 'hound' AND term_b = 'Katze';

-- Erneute Überprüfung des Sprachfilters aus T05 - Erwartung: 5 Übersetzungsverbindungen
SELECT *
FROM v_translations
WHERE (language_a_code = 'de' AND language_b_code = 'en')
   OR (language_a_code = 'en' AND language_b_code = 'de');

-- T10: Verbindung Katze – hound löschen - Erwartung: Verbindung verschwindet, wieder vier Ergebniszeilen
DELETE FROM translations
WHERE term_a_id = MIN(
        (SELECT id FROM terms WHERE term = 'Katze'),
        (SELECT id FROM terms WHERE term = 'hound')
    )
AND term_b_id = MAX(
        (SELECT id FROM terms WHERE term = 'Katze'),
        (SELECT id FROM terms WHERE term = 'hound')
    );

-- Kontrolle danach
SELECT * FROM v_translations;

-- T11: Direktes INSERT in die View versuchen - Erwartung: Fehler aufgrund des Schreibschutzes der View
-- Erwartete Fehlermeldung: cannot modify v_translations because it is a view
INSERT INTO v_translations (term_a_id, term_b_id)
SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Katze' AND t2.term = 'house';

-- T12: Direktes UPDATE der View versuchen - Erwartung: Fehler aufgrund des Schreibschutzes der View
-- Erwartete Fehlermeldung: cannot modify v_translations because it is a view
UPDATE v_translations
SET term_a='Hunde'
WHERE term_a='Hund';

-- T13: Direktes DELETE aus der View versuchen - Erwartung: Fehler aufgrund des Schreibschutzes der View
-- Erwartete Fehlermeldung: cannot modify v_translations because it is a view
DELETE FROM v_translations
WHERE term_a='Hund' AND term_b='dog';

-- T14: Sämtliche Übersetzungsverbindungen löschen - Erwartung: View ist leer
DELETE FROM translations;

-- Kontrolle: 0 Ergebniszeilen
SELECT * FROM v_translations;

-- TESTABSCHLUSS
-- Verbleibende Testdaten entfernen
DELETE FROM terms;
DELETE FROM languages;

-- Kontrolle: Alle Tabellen müssen wieder leer sein
-- Erwartung: 0, 0, 0
SELECT
    (SELECT COUNT(*) FROM translations) AS number_of_translations,
    (SELECT COUNT(*) FROM terms) AS number_of_terms,
    (SELECT COUNT(*) FROM languages) AS number_of_languages;