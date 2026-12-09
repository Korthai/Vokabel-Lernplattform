-- Tabelle: translations
-- Index: idx_translations_term_b

-- Nur in einer frischen SQLite-Testdatenbank ausführen.
-- Voraussetzung: Schema, Index, Trigger und Views vorhanden.
-- Voraussetzung: 00_testdaten.sql (A, B und C).
-- Fremdschlüsselprüfung muss aktiviert sein.
-- Die Fälle einzeln und in Dateireihenfolge ausführen.

-- IT01: Existenz und Eindeutigkeit der Indizes überprüfen - Erwartung: Zwei Indizes vorhanden: Automatischer UNIQUE-Index: unique = 1, idx_translations_term_b: unique = 0
PRAGMA index_list('translations');

-- IT02: Attribute des neuen Index überprüfen - Erwartung: Ausschließlich term_b_id
PRAGMA index_info(idx_translations_term_b);

-- IT03: Verwendung des neuen Index überprüfen - Erwartung: SEARCH translations USING INDEX idx_translations_term_b (term_b_id=?)

EXPLAIN QUERY PLAN
SELECT *
FROM translations
WHERE term_b_id = (
    SELECT id
    FROM terms
    WHERE term = 'dog'
);

-- IT04: Neue Verbindung mit bereits verwendeter term_b_id einfügen und anschließend überprüfen - Erwartung: erfolgreich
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

-- IT05: Verbindung Katze - house löschen - und anschließend das Ergebnis überprüfen - Erwartung: erfolgreich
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

-- Aufräumen der DB
DELETE FROM translations;
DELETE FROM terms;
DELETE FROM languages;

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