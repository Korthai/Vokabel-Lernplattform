-- View: v_translations

-- Nur in einer frischen SQLite-Testdatenbank ausführen.
-- Voraussetzung: Schema, Index, Trigger und Views vorhanden.
-- Voraussetzung: 00_testdaten.sql (A, B und C).
-- Fremdschlüsselprüfung muss aktiviert sein.
-- Die Fälle einzeln und in Dateireihenfolge ausführen.

-- VTT01: Attribute der View überprüfen - Erwartung: 9 Attribute mit korrekten Bezeichnungen
PRAGMA table_info(v_translations);

-- VTT02: Alle Übersetzungen abrufen und Anzahl vergleichen - Erwartung: 5 gespeicherte Verbindungen, 5 View-Zeilen, 5 eindeutige IDs
SELECT
    (SELECT COUNT(*) FROM translations) AS number_of_translations,
    COUNT(*) AS number_of_view_rows,
    COUNT(DISTINCT translation_id) AS unique_ids
FROM v_translations;

-- VTT03: Übersetzungsverbindung Hund - dog abrufen - Erwartung: Genau eine Verbindung mit korrekten Begriffs-IDs, Begriffstexten, Sprach-IDs und Sprachcodes
SELECT * FROM v_translations
WHERE term_a='Hund' AND term_b='dog';

-- VTT04: Alle Übersetzungsverbindungen von Hund abrufen - Erwartung: Genau drei Verbindungen: Hund - dog, Hund - hound und Hund - chien
SELECT * FROM v_translations
WHERE term_a='Hund' OR term_b='Hund';

-- VTT05: Übersetzungsverbindungen zwischen Deutsch und Englisch abrufen - Erwartung: 4 Verbindungen
SELECT * FROM v_translations
WHERE (language_a_code = 'de' AND language_b_code = 'en')
   OR (language_a_code = 'en' AND language_b_code = 'de');

-- VTT06: Neue Verbindung Katze – house in translations einfügen - Erwartung: neue Verbindung in der View, 6 Zeilen
INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Katze' AND t2.term = 'house';

-- Kontrolle
SELECT * FROM v_translations;

-- VTT07: Hund in Hunde ändern - Erwartung: Alle drei betroffenen Verbindungen zeigen Hunde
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

-- VTT08: Sprachcode en zu eng ändern - Erwartung: Betroffene Sprachcodes werden aktualisiert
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

-- VTT09: Katze - house zu Katze - hound ändern - Erwartung: Alte Verbindung verschwindet, neue erscheint
UPDATE translations
SET term_a_id = MIN((SELECT id FROM terms WHERE term = 'Katze'),(SELECT id FROM terms WHERE term = 'hound')),
    term_b_id = MAX((SELECT id FROM terms WHERE term = 'Katze'),(SELECT id FROM terms WHERE term = 'hound'))
WHERE term_a_id = MIN((SELECT id FROM terms WHERE term = 'Katze'),(SELECT id FROM terms WHERE term = 'house'))
AND term_b_id = MAX((SELECT id FROM terms WHERE term = 'Katze'),(SELECT id FROM terms WHERE term = 'house'));

-- Kontrolle der umgekehrten Sprachzuordnung - Erwartung: hound (en) - Katze (de)
SELECT *
FROM v_translations
WHERE term_a = 'hound' AND term_b = 'Katze';

-- Kontrolle: Alte Verbindung nicht mehr vorhanden - Erwartung: 0 Zeilen
SELECT *
FROM v_translations
WHERE term_a = 'Katze' AND term_b = 'house';

-- Erneute Überprüfung des Sprachfilters aus T05 - Erwartung: 5 Übersetzungsverbindungen
SELECT *
FROM v_translations
WHERE (language_a_code = 'de' AND language_b_code = 'en')
   OR (language_a_code = 'en' AND language_b_code = 'de');

-- VTT10: Verbindung Katze – hound löschen - Erwartung: Verbindung verschwindet, wieder fünf Ergebniszeilen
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

-- VTT11: Direktes INSERT in die View versuchen - Erwartung: Fehler aufgrund des Schreibschutzes der View
-- Erwartete Fehlermeldung: cannot modify v_translations because it is a view
INSERT INTO v_translations (term_a_id, term_b_id)
SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Katze' AND t2.term = 'house';

-- VTT12: Direktes UPDATE der View versuchen - Erwartung: Fehler aufgrund des Schreibschutzes der View
-- Erwartete Fehlermeldung: cannot modify v_translations because it is a view
UPDATE v_translations
SET term_a='Hunde'
WHERE term_a='Hund';

-- VTT13: Direktes DELETE aus der View versuchen - Erwartung: Fehler aufgrund des Schreibschutzes der View
-- Erwartete Fehlermeldung: cannot modify v_translations because it is a view
DELETE FROM v_translations
WHERE term_a='Hund' AND term_b='dog';

-- VTT14: Sämtliche Übersetzungsverbindungen löschen - Erwartung: View ist leer
DELETE FROM translations;

-- Kontrolle: 0 Ergebniszeilen
SELECT * FROM v_translations;

-- Aufräumen der DB
DELETE FROM translations;
DELETE FROM terms;
DELETE FROM languages;