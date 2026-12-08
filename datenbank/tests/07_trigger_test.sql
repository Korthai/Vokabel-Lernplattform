-- Trigger: Sprachübergreifende Übersetzungsverbindungen

-- Nur in einer frischen SQLite-Testdatenbank ausführen.
-- Voraussetzung: Schema, Index, Views und Trigger vorhanden.
-- Voraussetzung: 00_testdaten.sql (A, B und C).
-- Die Fälle einzeln und in Dateireihenfolge ausführen.

-- TGT01: Existenz der drei Trigger überprüfen - Erwartung: 3 Trigger mit korrekten Bezeichnungen
SELECT name, tbl_name
FROM sqlite_master
WHERE type = 'trigger'
AND name IN (
    'trg_translations_language_insert',
    'trg_translations_language_update',
    'trg_terms_language_update'
);

-- TGT02: Gültige sprachübergreifende Verbindung einfügen - Erwartung: Erfolgreich, insgesamt 6 Verbindungen
INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Katze' AND t2.term = 'house';

-- Kontrolle: Katze - house vorhanden
SELECT *
FROM v_translations
WHERE term_a = 'Katze' AND term_b = 'house';

--Anzahl Verbindungen testen
SELECT COUNT(*) AS number_of_translations
FROM translations;

-- TGT03: Gleichsprachige Verbindung Hund - Katze einfügen - Erwartung: Trigger-Fehler - Term muss eine andere Sprache haben
INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Hund' AND t2.term = 'Katze';

-- Kontrolle: 0 Ergebniszeilen
SELECT *
FROM v_translations
WHERE term_a = 'Hund' AND term_b = 'Katze';

-- TGT04: Bestehende Verbindung gültig ändern Katze - house zu Katze - hound - Erwartung: Erfolgreich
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

-- Kontrolle: hound - Katze vorhanden, Katze - house nicht mehr vorhanden
SELECT *
FROM v_translations
WHERE (term_a = 'hound' AND term_b = 'Katze')
   OR (term_a = 'Katze' AND term_b = 'house');

-- TGT05: Bestehende Verbindung in gleichsprachige ändern hound - Katze zu Hund - Katze- Erwartung: Trigger-Fehler - Term muss eine andere Sprache haben
UPDATE translations
SET term_a_id = (SELECT id FROM terms WHERE term = 'Hund')
WHERE term_a_id = (SELECT id FROM terms WHERE term = 'hound')
AND term_b_id = (SELECT id FROM terms WHERE term = 'Katze');

-- Kontrolle: hound - Katze weiterhin vorhanden, Hund - Katze nicht vorhanden
SELECT *
FROM v_translations
WHERE (term_a = 'hound' AND term_b = 'Katze')
   OR (term_a = 'Hund' AND term_b = 'Katze');

-- Ausgangszustand wiederherstellen Temporäre Verbindung hound - Katze entfernen
DELETE FROM translations
WHERE term_a_id = (SELECT id FROM terms WHERE term = 'hound')
AND term_b_id = (SELECT id FROM terms WHERE term = 'Katze');

-- Kontrolle: Wieder 5 Übersetzungsverbindungen
SELECT COUNT(*) AS number_of_translations
FROM translations;

-- TGT06: Sprache eines verknüpften Begriffs gültig ändern dog von Englisch zu Französisch ändern - Erwartung: Erfolgreich, da Hund weiterhin Deutsch ist
UPDATE terms
SET language_id = (
    SELECT id FROM languages
    WHERE language_code = 'fr'
)
WHERE term = 'dog';

-- Kontrolle: Hund (de) - dog (fr)
SELECT *
FROM v_translations
WHERE term_a = 'Hund' AND term_b = 'dog';

-- Ursprünglichen Zustand wiederherstellen
UPDATE terms
SET language_id = (
    SELECT id FROM languages
    WHERE language_code = 'en'
)
WHERE term = 'dog';

-- TGT07: Ungültiger Sprachwechsel eines Begriffs an Position A Hund von Deutsch zu Englisch ändern
-- Erwartung: Trigger-Fehler, da dog und hound Englisch sind - Term muss eine andere Sprache haben
UPDATE terms
SET language_id = (
    SELECT id FROM languages
    WHERE language_code = 'en'
)
WHERE term = 'Hund';

-- Kontrolle: Hund gehört weiterhin zur deutschen Sprache
SELECT *
FROM terms
WHERE term = 'Hund';

-- TGT08: Ungültiger Sprachwechsel eines Begriffs an Position B dog von Englisch zu Deutsch ändern
-- Erwartung: Trigger-Fehler, da Hund Deutsch ist - Term muss eine andere Sprache haben
UPDATE terms
SET language_id = (
    SELECT id FROM languages
    WHERE language_code = 'de'
)
WHERE term = 'dog';

-- Kontrolle: dog gehört weiterhin zur englischen Sprache
SELECT *
FROM terms
WHERE term = 'dog';

-- TGT09: Sprache eines nicht verknüpften Begriffs ändern - Erwartung: Erfolgreich
-- Testvorbereitung: Verbindung Hund - dog entfernen
DELETE FROM translations
WHERE term_a_id = (SELECT id FROM terms WHERE term = 'Hund')
AND term_b_id = (SELECT id FROM terms WHERE term = 'dog');

-- dog besitzt nun keine Übersetzungsverbindung mehr, Sprachwechsel von Englisch zu Deutsch
UPDATE terms
SET language_id = (
    SELECT id FROM languages
    WHERE language_code = 'de'
)
WHERE term = 'dog';

-- Kontrolle: dog gehört zur deutschen Sprache
SELECT *
FROM terms
WHERE term = 'dog';

-- Ursprüngliche Sprache wiederherstellen
UPDATE terms
SET language_id = (
    SELECT id FROM languages
    WHERE language_code = 'en'
)
WHERE term = 'dog';

-- Ursprüngliche Übersetzungsverbindung wiederherstellen
INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Hund' AND t2.term = 'dog';

-- TGT10: Gesamten Datenbestand auf gleichsprachige Übersetzungsverbindungen überprüfen - Erwartung: 0 Ergebniszeilen
SELECT *
FROM v_translations
WHERE language_a_id = language_b_id;

-- Kontrolle des wiederhergestellten fachlichen Datenbestands - Erwartung: 3 Sprachen, 8 Begriffe, 5 Verbindungen
SELECT
    (SELECT COUNT(*) FROM languages) AS number_of_languages,
    (SELECT COUNT(*) FROM terms) AS number_of_terms,
    (SELECT COUNT(*) FROM translations) AS number_of_translations;

-- TESTABSCHLUSS
DELETE FROM translations;
DELETE FROM terms;
DELETE FROM languages;

-- Erwartung: 0, 0, 0
SELECT
    (SELECT COUNT(*) FROM languages) AS number_of_languages,
    (SELECT COUNT(*) FROM terms) AS number_of_terms,
    (SELECT COUNT(*) FROM translations) AS number_of_translations;