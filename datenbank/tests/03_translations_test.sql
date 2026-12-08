-- Tabelle: translations

-- Ausschließlich in vocabulary_test.db ausführen!
-- Voraussetzung: Leere languages-, terms- und translations-Tabellen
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

-- Kontrolle der Ausgangsdaten
SELECT * FROM languages;
SELECT * FROM terms;
SELECT * FROM translations;

-- T01: Hund - dog einfügen - Erwartung: erfolgreich
INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Hund' AND t2.term = 'dog';

-- T02: Hund - hound einfügen - Erwartung: erfolgreich
INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Hund' AND t2.term = 'hound';

-- T03: Katze - cat einfügen - Erwartung: erfolgreich
INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Katze' AND t2.term = 'cat';

-- T04: Alle Übersetzungen abrufen - Erwartung: alle Übersetzungen
SELECT 
    tr.id AS translation_id,
    t1.id AS term_a_id,
    t1.term AS term_a,
    t2.id AS term_b_id,
    t2.term AS term_b,
    t1.language_id AS language_a_id,
    t2.language_id AS language_b_id
FROM translations AS tr
JOIN terms AS t1 ON tr.term_a_id = t1.id
JOIN terms AS t2 ON tr.term_b_id = t2.id;

-- T05: Alle Übersetzungen für Hund abrufen - Erwartung: dog und hound
SELECT t1.term AS term_a, t2.term AS term_b
FROM translations AS tr
JOIN terms AS t1 on tr.term_a_id = t1.id
JOIN terms AS t2 ON tr.term_b_id = t2.id
WHERE t1.term = 'Hund' OR t2.term='Hund';

-- T06: Übersetzung von dog abrufen - Erwartung: Hund
SELECT t1.term AS term_a, t2.term AS term_b
FROM translations AS tr
JOIN terms AS t1 ON tr.term_a_id = t1.id
JOIN terms AS t2 ON tr.term_b_id = t2.id
WHERE t1.term = 'dog' OR t2.term = 'dog';

-- T07: Hund - dog erneut einfügen - Erwartung: UNIQUE-Fehler
INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Hund' AND t2.term = 'dog';

-- T08: Hund - dog mit umgekehrter ID Reihenfolge einfügen - Erwartung: CHECK-Fehler
INSERT INTO translations (term_a_id, term_b_id)
SELECT MAX(t1.id, t2.id), MIN(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Hund' AND t2.term = 'dog';

-- T09: Hund - Hund - Erwartung: CHECK-Fehler
INSERT INTO translations (term_a_id,term_b_id)
SELECT t1.id, t2.id
FROM terms AS t1, terms AS t2
WHERE t1.term='Hund' AND t2.term='Hund';

-- T10: Haus - house unter Verwendung von Min und Max einfügen - Erwartung: erfolgreich
INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'house' AND t2.term = 'Haus';

-- T11: Nicht existierende ID als term_a_id einfügen - Erwartung: FOREIGN-KEY-Fehler
INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(id)-1, MIN(id)
FROM terms;

-- T12: Nicht existierende ID als term_b_id einfügen - Erwartung: FOREIGN-KEY-Fehler
INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(id), MAX(id)+1
FROM terms;

-- T13: NULL als term_a_id verwenden - Erwartung: NOT-NULL-Fehler
INSERT INTO translations (term_a_id, term_b_id)
SELECT NULL, MIN(id)
FROM terms;

-- T14: NULL als term_b_id verwenden - Erwartung: NOT-NULL-Fehler
INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(id), NULL
FROM terms;

-- T15: Neue gültige Verbindung mit bereits vergebener Übersetzungs-ID prüfen - Erwartung PRIMARY-KEY-Fehler
INSERT INTO translations (id, term_a_id, term_b_id)
SELECT (SELECT MIN(id) FROM translations), MIN(id), MAX(id)
FROM terms;

-- T16: Automatisch vergebene ID und Anzahl der Übersetzungen prüfen - Erwartung: 4 Datensätze, 4 IDs
SELECT
    COUNT(*) AS number_of_translations,
    COUNT(DISTINCT id) AS unique_ids
FROM translations;

-- T17: Haus - house zu Haus - hound ändern - Erwartung: erfolgreich
UPDATE translations
SET term_a_id = MIN((SELECT id FROM terms WHERE term='hound'), (SELECT id FROM terms WHERE term='Haus')),
    term_b_id = MAX((SELECT id FROM terms WHERE term='hound'), (SELECT id FROM terms WHERE term='Haus'))
WHERE term_a_id = MIN(
        (SELECT id FROM terms WHERE term = 'Haus'),
        (SELECT id FROM terms WHERE term = 'house')
    )
AND term_b_id = MAX(
        (SELECT id FROM terms WHERE term = 'Haus'),
        (SELECT id FROM terms WHERE term = 'house')
    );

-- nach T17: Überprüfung ob Veränderung stattgefunden hat (muss das noch verändert werden)
SELECT 
    tr.id AS translation_id,
    t1.id AS term_a_id,
    t1.term AS term_a,
    t2.id AS term_b_id,
    t2.term AS term_b,
    t1.language_id AS language_a_id,
    t2.language_id AS language_b_id
FROM translations AS tr
JOIN terms AS t1 ON tr.term_a_id = t1.id
JOIN terms AS t2 ON tr.term_b_id = t2.id;

-- T18: Bestehende Verbdinung in bereits vorhandene ändern - Erwartung: UNIQUE-Fehler
UPDATE translations
SET term_a_id=(SELECT term_a_id FROM translations WHERE id=(SELECT MIN(id) FROM translations)),
    term_b_id=(SELECT term_b_id FROM translations WHERE id=(SELECT MIN(id) FROM translations))
WHERE id=(SELECT MAX(id) FROM translations);

-- T19: Bestehende Verbindung zu einer Selbstverbindung ändern - Erwartung: CHECK-Fehler
UPDATE translations
SET term_a_id=term_b_id
WHERE id=(SELECT MAX(id) FROM translations);

-- T20: Bestehende Verbindung auf eine nicht-existente ID ändern - Erwartung: FOREIGN-KEY-Fehler
UPDATE translations
SET term_b_id = (SELECT MAX(id) + 1 FROM terms)
WHERE id = (SELECT MAX(id) FROM translations);

-- T21: Hund löschen, aber Übersetzung existiert - Erwartung: FOREIGN-KEY-Fehler
DELETE FROM terms
WHERE term='Hund';

-- T22: dog löschen, aber Übersetzung existiert - Erwartung: FOREIGN-KEY-Fehler
DELETE FROM terms
WHERE term='dog';

--T23: Hund - dog löschen - Erwartung: erfolgreich
DELETE FROM translations
WHERE term_a_id = MIN(
        (SELECT id FROM terms WHERE term = 'Hund'),
        (SELECT id FROM terms WHERE term = 'dog')
    )
AND term_b_id = MAX(
        (SELECT id FROM terms WHERE term = 'Hund'),
        (SELECT id FROM terms WHERE term = 'dog')
    );

-- nach T23 prüfen, ob richtig gelöscht
SELECT tr.id, t1.term AS term_a, t2.term AS term_b
FROM translations AS tr
JOIN terms AS t1 ON tr.term_a_id = t1.id
JOIN terms AS t2 ON tr.term_b_id = t2.id;

-- T24: Begriffe dog und Hund nach dem löschen aufrufen - Erwartung: erfolgreich
SELECT term
FROM terms
WHERE term IN('Hund','dog');

-- T25: nach löschen alle Übersetzungen für Hund abrufen - Erwartung: hound
SELECT t1.term AS term_a, t2.term AS term_b
FROM translations AS tr
JOIN terms AS t1 on tr.term_a_id = t1.id
JOIN terms AS t2 ON tr.term_b_id = t2.id
WHERE t1.term = 'Hund' OR t2.term='Hund';

-- T26: dog erneut veruschen zu löschen - Erwartung: erfolgreich
DELETE FROM terms
WHERE term='dog';

-- nach T26 überprüfen
SELECT *
FROM terms
WHERE term = 'dog';

-- T27: suchen ob Verbindungen innerhalb einer Sprache exisitieren - Erwartung: erfolgreich - 0 Zeilen
SELECT 
    tr.id AS translation_id,
    t1.id AS term_a_id,
    t1.term AS term_a,
    t2.id AS term_b_id,
    t2.term AS term_b,
    t1.language_id AS language_a_id,
    t2.language_id AS language_b_id
FROM translations AS tr
JOIN terms AS t1 ON tr.term_a_id = t1.id
JOIN terms AS t2 ON tr.term_b_id = t2.id
WHERE t1.language_id = t2.language_id;

-- Aufräumen am Ende
-- 1. Zuerst die Verknüpfungen (verweist auf terms)
DELETE FROM translations;

-- 2. Danach die Begriffe (verweist auf languages)
DELETE FROM terms;

-- 3. Zum Schluss die Sprachen
DELETE FROM languages;

-- Kontrolle: Alle Tabellen müssen wieder leer sein
SELECT
    (SELECT COUNT(*) FROM translations) AS number_of_translations,
    (SELECT COUNT(*) FROM terms) AS number_of_terms,
    (SELECT COUNT(*) FROM languages) AS number_of_languages;