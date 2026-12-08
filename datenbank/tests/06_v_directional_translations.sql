-- View: v_directional_translations

-- Nur in einer frischen SQLite-Testdatenbank ausführen.
-- Voraussetzung: Schema, Index, Trigger und Views vorhanden.
-- Voraussetzung: 00_testdaten.sql (A, B und C).
-- Fremdschlüsselprüfung muss aktiviert sein.
-- Die Fälle einzeln und in Dateireihenfolge ausführen.

-- VDT01: Attribute der View überprüfen - Erwartung: 9 Attribute mit korrekten Bezeichnungen
PRAGMA table_info(v_directional_translations);

-- VDT02: Alle gerichteten Übersetzungen abrufen und Anzahl mit translations vergleichen - Erwartung: 5 gespeicherte Verbindungen, 10 gerichtete Verbindungen
SELECT
    (SELECT COUNT(*) FROM translations) AS number_of_translations,
    COUNT(*) AS number_of_directional_translations
FROM v_directional_translations;

-- VDT03: Anzahl der Ergebniszeilen je translation_id überprüfen - Erwartung: 5 Gruppen mit jeweils 2 Ergebniszeilen
SELECT
    translation_id,
    COUNT(*) AS number_of_directions
FROM v_directional_translations
GROUP BY translation_id;

-- VDT04: Beide Richtungen der Verbindung Hund - dog abrufen - Erwartung: Genau 2 Zeilen mit derselben translation_id und korrekt vertauschten
-- Begriffs-IDs, Texten, Sprach-IDs und Sprachcodes
SELECT *
FROM v_directional_translations
WHERE (source_term = 'Hund' AND target_term = 'dog')
   OR (source_term = 'dog' AND target_term = 'Hund');

-- VDT05: Nach doppelten gerichteten Begriffspaaren suchen - Erwartung: 0 Ergebniszeilen
SELECT
    source_term_id,
    target_term_id,
    COUNT(*) AS number_of_occurrences
FROM v_directional_translations
GROUP BY source_term_id, target_term_id
HAVING COUNT(*) > 1;

-- VDT06: Hund von Deutsch nach Englisch übersetzen - Erwartung: Genau 2 Zielbegriffe: dog und hound, fr Übersetzung chien darf nicht erscheinen
SELECT source_term, target_term
FROM v_directional_translations
WHERE source_term = 'Hund'
AND source_language_code = 'de'
AND target_language_code = 'en';

-- VDT07: dog von Englisch nach Deutsch übersetzen - Erwartung: Genau 1 Zielbegriff: Hund
SELECT source_term, target_term
FROM v_directional_translations
WHERE source_term = 'dog'
AND source_language_code = 'en'
AND target_language_code = 'de';

-- VDT08: Alle Übersetzungen zwischen ausgewählten Sprachen abrufen - Erwartung: Nur Verbindungen der gewählten Sprachrichtung
-- VDT08a: Deutsch nach Englisch - Erwartung: 4 Ergebniszeilen
SELECT source_term, target_term
FROM v_directional_translations
WHERE source_language_code = 'de'
AND target_language_code = 'en';

-- VDT08b: Englisch nach Deutsch - Erwartung: 4 Ergebniszeilen
SELECT source_term, target_term
FROM v_directional_translations
WHERE source_language_code = 'en'
AND target_language_code = 'de';

-- VDT08c: Deutsch nach Französisch - Erwartung: 1 Ergebniszeile: Hund - chien
SELECT source_term, target_term
FROM v_directional_translations
WHERE source_language_code = 'de'
AND target_language_code = 'fr';

-- VDT08d: Französisch nach Deutsch - Erwartung: 1 Ergebniszeile: chien - Hund
SELECT source_term, target_term
FROM v_directional_translations
WHERE source_language_code = 'fr'
AND target_language_code = 'de';

-- VDT08e: Englisch nach Französisch - Erwartung: 0 Ergebniszeilen, da keine direkten Übersetzungsverbindungen zwischen diesen Sprachen bestehen
SELECT source_term, target_term
FROM v_directional_translations
WHERE source_language_code = 'en'
AND target_language_code = 'fr';

-- VDT09: Nicht vorhandene Übersetzungsverbindung abrufen - Erwartung: 0 Ergebniszeilen
SELECT source_term, target_term
FROM v_directional_translations
WHERE source_term = 'Hund'
AND source_language_code = 'de'
AND target_term = 'cat'
AND target_language_code = 'en';

-- VDT10: Alle Übersetzungen von Hund ohne Zielsprachfilter abrufen - Erwartung: 3 Ergebniszeilen dog (en), hound (en), chien (fr)
SELECT target_term, target_language_code
FROM v_directional_translations
WHERE source_term = 'Hund'
AND source_language_code = 'de';

-- VDT11: Hund von Deutsch nach Französisch übersetzen - Erwartung: Genau 1 Zielbegriff: chien, en Übersetzungen dürfen nicht erscheinen
SELECT source_term, target_term
FROM v_directional_translations
WHERE source_term = 'Hund'
AND source_language_code = 'de'
AND target_language_code = 'fr';

-- VDT12: chien von Französisch nach Deutsch übersetzen - Erwartung: Genau 1 Zielbegriff: Hund
SELECT source_term, target_term
FROM v_directional_translations
WHERE source_term = 'chien'
AND source_language_code = 'fr'
AND target_language_code = 'de';

-- VDT13: Neue Verbindung Katze - house einfügen - Erwartung: Beide Richtungen erscheinen, insgesamt 12 Ergebniszeilen
INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Katze' AND t2.term = 'house';

-- Kontrolle: 12 Ergebniszeilen einschließlich Katze - house und house - Katze
SELECT * FROM v_directional_translations;

-- VDT14: Hund zu Hunde ändern - Erwartung: Änderung erscheint in beiden Richtungen und in beiden Zielsprachen, Insgesamt 6 betroffene Ergebniszeilen
UPDATE terms
SET term = 'Hunde'
WHERE term = 'Hund';

-- Kontrolle: 6 Ergebniszeilen mit Hunde statt Hund
SELECT * FROM v_directional_translations
WHERE source_term IN ('Hund', 'Hunde')
   OR target_term IN ('Hund', 'Hunde');

-- Ursprünglichen Zustand wiederherstellen
UPDATE terms
SET term = 'Hund'
WHERE term = 'Hunde';

-- Kontrolle: 6 Ergebniszeilen mit Hund statt Hunde
SELECT * FROM v_directional_translations
WHERE source_term IN ('Hund', 'Hunde')
   OR target_term IN ('Hund', 'Hunde');

-- VDT15: Sprachcode en zu eng ändern - Erwartung: eng in beiden Richtungen, kein en
UPDATE languages
SET language_code = 'eng'
WHERE language_code = 'en';

-- Kontrolle: 10 Zeilen mit eng als Quell- oder Zielcode.
-- Hund - chien und chien - Hund (de/fr) erscheinen hier nicht.
SELECT *
FROM v_directional_translations
WHERE source_language_code IN ('en', 'eng')
   OR target_language_code IN ('en', 'eng');

UPDATE languages
SET language_code = 'en'
WHERE language_code = 'eng';

-- VDT16: Katze - house zu Katze - hound ändern - Erwartung: Beide alten Richtungen verschwinden, beide neuen Richtungen erscheinen
UPDATE translations
SET term_a_id = MIN(
        (SELECT id FROM terms WHERE term = 'Katze'),
        (SELECT id FROM terms WHERE term = 'hound')
    ),
    term_b_id = MAX(
        (SELECT id FROM terms WHERE term = 'Katze'),
        (SELECT id FROM terms WHERE term = 'hound')
    )
WHERE term_a_id = MIN(
        (SELECT id FROM terms WHERE term = 'Katze'),
        (SELECT id FROM terms WHERE term = 'house')
    )
AND term_b_id = MAX(
        (SELECT id FROM terms WHERE term = 'Katze'),
        (SELECT id FROM terms WHERE term = 'house')
    );

-- Kontrolle: Neue Verbindung in beiden Richtungen vorhanden - Erwartung: 2 Ergebniszeilen
SELECT *
FROM v_directional_translations
WHERE (source_term = 'hound' AND target_term = 'Katze')
   OR (source_term = 'Katze' AND target_term = 'hound');

-- Kontrolle: Alte Verbindung nicht mehr vorhanden - Erwartung: 0 Ergebniszeilen
SELECT *
FROM v_directional_translations
WHERE (source_term = 'house' AND target_term = 'Katze')
   OR (source_term = 'Katze' AND target_term = 'house');

-- VDT17: Verbindung Katze - hound löschen - Erwartung: Beide Richtungen verschwinden, wieder insgesamt 10 Ergebniszeilen
DELETE FROM translations
WHERE term_a_id = MIN(
        (SELECT id FROM terms WHERE term = 'Katze'),
        (SELECT id FROM terms WHERE term = 'hound')
    )
AND term_b_id = MAX(
        (SELECT id FROM terms WHERE term = 'Katze'),
        (SELECT id FROM terms WHERE term = 'hound')
    );

-- Kontrolle: 10 Ergebniszeilen ohne Katze - hound und ohne hound - Katze
SELECT * FROM v_directional_translations;

-- VDT18: Direktes INSERT in die View versuchen - Erwartung: Fehler aufgrund des Schreibschutzes der View
-- Erwartete Fehlermeldung: cannot modify v_directional_translations because it is a view
INSERT INTO v_directional_translations (source_term_id, target_term_id)
SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Katze' AND t2.term = 'house';

-- VDT19: Direktes UPDATE der View versuchen - Erwartung: Fehler aufgrund des Schreibschutzes der View
-- Erwartete Fehlermeldung: cannot modify v_directional_translations because it is a view
UPDATE v_directional_translations
SET source_term = 'Hunde'
WHERE source_term = 'Hund';

-- VDT20: Direktes DELETE aus der View versuchen - Erwartung: Fehler aufgrund des Schreibschutzes der View
-- Erwartete Fehlermeldung: cannot modify v_directional_translations because it is a view
DELETE FROM v_directional_translations
WHERE source_term = 'Hund' AND target_term = 'dog';

-- VDT21: Sämtliche Übersetzungsverbindungen löschen - Erwartung: View ist leer
DELETE FROM translations;

-- Kontrolle: 0 Ergebniszeilen
SELECT * FROM v_directional_translations;

-- Aufräumen der DB
DELETE FROM translations;
DELETE FROM terms;
DELETE FROM languages;