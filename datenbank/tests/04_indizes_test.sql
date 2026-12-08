-- Tabelle: translations
-- Index: idx_translations_term_b

-- Ausschließlich in vocabulary_test.db ausführen!
-- Voraussetzung: Leere languages-, terms- und translations-Tabellen
-- Voraussetzung: Index idx_translations_term_b vorhanden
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

-- Kontrolle der Ausgangsdaten - Erwartung: 2 Sprachen, 7 Begriffe, 4 Übersetzungen
SELECT * FROM languages;
SELECT * FROM terms;
SELECT * FROM translations;

-- T01: Existenz und Eindeutigkeit der Indizes überprüfen - Erwartung: Zwei Indizes vorhanden: Automatischer UNIQUE-Index: unique = 1, idx_translations_term_b: unique = 0
PRAGMA index_list('translations');

-- T02: Attribute des neuen Index überprüfen - Erwartung: Ausschließlich term_b_id
PRAGMA index_info(idx_translations_term_b);

-- T03: Verwendung des neuen Index überprüfen - Erwartung: SEARCH translations USING INDEX idx_translations_term_b (term_b_id=?)

EXPLAIN QUERY PLAN
SELECT *
FROM translations
WHERE term_b_id = (
    SELECT id
    FROM terms
    WHERE term = 'dog'
);

-- T04: Neue Verbindung mit bereits verwendeter term_b_id einfügen und anschließend überprüfen - Erwartung: erfolgreich
INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Katze' AND t2.term = 'house';

-- Kontrolle - Erwartung: Haus - house und Katze - house
SELECT tr.id,
       t1.term AS term_a,
       t2.term AS term_b
FROM translations AS tr
JOIN terms AS t1 ON tr.term_a_id = t1.id
JOIN terms AS t2 ON tr.term_b_id = t2.id
WHERE tr.term_b_id = (
    SELECT id
    FROM terms
    WHERE term = 'house'
);

-- T05: Verbindung Katze - house löschen - und anschließend das Ergebnis überprüfen - Erwartung: erfolgreich
DELETE FROM translations
WHERE term_a_id = MIN(
    (SELECT id FROM terms WHERE term = 'Katze'),
    (SELECT id FROM terms WHERE term = 'house')
)
AND term_b_id = MAX(
    (SELECT id FROM terms WHERE term = 'Katze'),
    (SELECT id FROM terms WHERE term = 'house')
);

-- Kontrolle: Nur noch Haus - house vorhanden
SELECT tr.id,
       t1.term AS term_a,
       t2.term AS term_b
FROM translations AS tr
JOIN terms AS t1 ON tr.term_a_id = t1.id
JOIN terms AS t2 ON tr.term_b_id = t2.id
WHERE tr.term_b_id = (
    SELECT id
    FROM terms
    WHERE term = 'house'
);

-- TESTABSCHLUSS
-- Aufräumen am Ende
DELETE FROM translations;
DELETE FROM terms;
DELETE FROM languages;

-- Kontrolle: Alle Tabellen müssen wieder leer sein - Erwartung: 0, 0, 0
SELECT
    (SELECT COUNT(*) FROM translations) AS number_of_translations,
    (SELECT COUNT(*) FROM terms) AS number_of_terms,
    (SELECT COUNT(*) FROM languages) AS number_of_languages;

-- ZUSÄTZLICHE VERGLEICHSABFRAGEN
-- Keine verpflichtenden Testfälle.
-- Dienen dem Verständnis der automatisch erzeugten Indizes.
-- Für die Durchführung müssen die Testdaten vorhanden sein.


-- Vergleich 1: Abfrage anhand von term_a_id
-- Erwartung: Verwendung des automatischen UNIQUE-Index

-- EXPLAIN QUERY PLAN
-- SELECT *
-- FROM translations
-- WHERE term_a_id = (
--     SELECT id
--     FROM terms
--     WHERE term = 'Hund'
-- );


-- Vergleich 2: Abfrage anhand beider Begriffs-IDs
-- Erwartung: Verwendung des zusammengesetzten UNIQUE-Index

-- EXPLAIN QUERY PLAN
-- SELECT *
-- FROM translations
-- WHERE term_a_id = MIN(
--     (SELECT id FROM terms WHERE term = 'Hund'),
--     (SELECT id FROM terms WHERE term = 'dog')
-- )
-- AND term_b_id = MAX(
--     (SELECT id FROM terms WHERE term = 'Hund'),
--     (SELECT id FROM terms WHERE term = 'dog')
-- );