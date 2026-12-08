-- View: v_directional_translations

-- Ausschließlich in vocabulary_test.db ausführen!
-- Voraussetzung: Leere languages-, terms- und translations-Tabellen
-- Voraussetzung: Beide Views vorhanden
-- Tests einzeln und in der angegebenen Reihenfolge ausführen.

-- TESTVORBEREITUNG
-- Sprachen anlegen
INSERT INTO languages (language_code, name)
VALUES
    ('de', 'Deutsch'),
    ('en', 'Englisch'),
    ('fr', 'Französisch');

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

INSERT INTO terms (language_id, term)
SELECT id, 'chien'
FROM languages
WHERE language_code = 'fr';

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

INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Hund' AND t2.term = 'chien';

-- Kontrolle der Ausgangsdaten
-- Erwartung: 3 Sprachen, 8 Begriffe, 5 Übersetzungsverbindungen
SELECT * FROM languages;
SELECT * FROM terms;
SELECT * FROM translations;

-- T01: Attribute der View überprüfen - Erwartung: 9 Attribute mit korrekten Bezeichnungen
PRAGMA table_info(v_directional_translations);

-- T02: Alle gerichteten Übersetzungen abrufen und Anzahl mit translations vergleichen - Erwartung: 5 gespeicherte Verbindungen, 10 gerichtete Verbindungen
SELECT
    (SELECT COUNT(*) FROM translations) AS number_of_translations,
    COUNT(*) AS number_of_directional_translations
FROM v_directional_translations;

-- T03: Anzahl der Ergebniszeilen je translation_id überprüfen - Erwartung: 5 Gruppen mit jeweils 2 Ergebniszeilen
SELECT
    translation_id,
    COUNT(*) AS number_of_directions
FROM v_directional_translations
GROUP BY translation_id;

-- T04: Beide Richtungen der Verbindung Hund - dog abrufen - Erwartung: Genau 2 Zeilen mit derselben translation_id und korrekt vertauschten
-- Begriffs-IDs, Texten, Sprach-IDs und Sprachcodes
SELECT *
FROM v_directional_translations
WHERE (source_term = 'Hund' AND target_term = 'dog')
   OR (source_term = 'dog' AND target_term = 'Hund');

-- T05: Nach doppelten gerichteten Begriffspaaren suchen - Erwartung: 0 Ergebniszeilen
SELECT
    source_term_id,
    target_term_id,
    COUNT(*) AS number_of_occurrences
FROM v_directional_translations
GROUP BY source_term_id, target_term_id
HAVING COUNT(*) > 1;

-- T06: Hund von Deutsch nach Englisch übersetzen - Erwartung: Genau 2 Zielbegriffe: dog und hound, fr Übersetzung chien darf nicht erscheinen
SELECT source_term, target_term
FROM v_directional_translations
WHERE source_term = 'Hund'
AND source_language_code = 'de'
AND target_language_code = 'en';

-- T07: dog von Englisch nach Deutsch übersetzen - Erwartung: Genau 1 Zielbegriff: Hund
SELECT source_term, target_term
FROM v_directional_translations
WHERE source_term = 'dog'
AND source_language_code = 'en'
AND target_language_code = 'de';

-- T08: Alle Übersetzungen zwischen ausgewählten Sprachen abrufen - Erwartung: Nur Verbindungen der gewählten Sprachrichtung
-- Deutsch nach Englisch - Erwartung: 4 Ergebniszeilen
SELECT source_term, target_term
FROM v_directional_translations
WHERE source_language_code = 'de'
AND target_language_code = 'en';

-- Englisch nach Deutsch - Erwartung: 4 Ergebniszeilen
SELECT source_term, target_term
FROM v_directional_translations
WHERE source_language_code = 'en'
AND target_language_code = 'de';

-- Deutsch nach Französisch - Erwartung: 1 Ergebniszeile: Hund - chien
SELECT source_term, target_term
FROM v_directional_translations
WHERE source_language_code = 'de'
AND target_language_code = 'fr';

-- Französisch nach Deutsch - Erwartung: 1 Ergebniszeile: chien - Hund
SELECT source_term, target_term
FROM v_directional_translations
WHERE source_language_code = 'fr'
AND target_language_code = 'de';

-- Englisch nach Französisch - Erwartung: 0 Ergebniszeilen, da keine direkten Übersetzungsverbindungen zwischen diesen Sprachen bestehen
SELECT source_term, target_term
FROM v_directional_translations
WHERE source_language_code = 'en'
AND target_language_code = 'fr';

-- T09: Nicht vorhandene Übersetzungsverbindung abrufen - Erwartung: 0 Ergebniszeilen
SELECT source_term, target_term
FROM v_directional_translations
WHERE source_term = 'Hund'
AND source_language_code = 'de'
AND target_term = 'cat'
AND target_language_code = 'en';

-- T10: Alle Übersetzungen von Hund ohne Zielsprachfilter abrufen - Erwartung: 3 Ergebniszeilen dog (en), hound (en), chien (fr)
SELECT target_term, target_language_code
FROM v_directional_translations
WHERE source_term = 'Hund'
AND source_language_code = 'de';

-- T11: Hund von Deutsch nach Französisch übersetzen - Erwartung: Genau 1 Zielbegriff: chien, en Übersetzungen dürfen nicht erscheinen
SELECT source_term, target_term
FROM v_directional_translations
WHERE source_term = 'Hund'
AND source_language_code = 'de'
AND target_language_code = 'fr';

-- T12: chien von Französisch nach Deutsch übersetzen - Erwartung: Genau 1 Zielbegriff: Hund
SELECT source_term, target_term
FROM v_directional_translations
WHERE source_term = 'chien'
AND source_language_code = 'fr'
AND target_language_code = 'de';

-- T13: Neue Verbindung Katze - house einfügen - Erwartung: Beide Richtungen erscheinen, insgesamt 12 Ergebniszeilen
INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Katze' AND t2.term = 'house';

-- Kontrolle: 12 Ergebniszeilen einschließlich Katze - house und house - Katze
SELECT * FROM v_directional_translations;

-- T14: Hund zu Hunde ändern - Erwartung: Änderung erscheint in beiden Richtungen und in beiden Zielsprachen, Insgesamt 6 betroffene Ergebniszeilen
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

-- T15: Katze - house zu Katze - hound ändern - Erwartung: Beide alten Richtungen verschwinden, beide neuen Richtungen erscheinen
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

-- T16: Verbindung Katze - hound löschen - Erwartung: Beide Richtungen verschwinden, wieder insgesamt 10 Ergebniszeilen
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

-- T17: Direktes INSERT in die View versuchen - Erwartung: Fehler aufgrund des Schreibschutzes der View
-- Erwartete Fehlermeldung: cannot modify v_directional_translations because it is a view
INSERT INTO v_directional_translations (source_term_id, target_term_id)
SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Katze' AND t2.term = 'house';

-- T18: Direktes UPDATE der View versuchen - Erwartung: Fehler aufgrund des Schreibschutzes der View
-- Erwartete Fehlermeldung: cannot modify v_directional_translations because it is a view
UPDATE v_directional_translations
SET source_term = 'Hunde'
WHERE source_term = 'Hund';

-- T19: Direktes DELETE aus der View versuchen - Erwartung: Fehler aufgrund des Schreibschutzes der View
-- Erwartete Fehlermeldung: cannot modify v_directional_translations because it is a view
DELETE FROM v_directional_translations
WHERE source_term = 'Hund' AND target_term = 'dog';

-- T20: Sämtliche Übersetzungsverbindungen löschen - Erwartung: View ist leer
DELETE FROM translations;

-- Kontrolle: 0 Ergebniszeilen
SELECT * FROM v_directional_translations;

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