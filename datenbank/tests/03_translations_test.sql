-- Tabelle: translations

-- Nur in einer frischen SQLite-Testdatenbank ausführen.
-- Voraussetzung: Schema, Index, Trigger und Views vorhanden.
-- Voraussetzung: 00_testdaten.sql (A, B und C).
-- Fremdschlüsselprüfung muss aktiviert sein.
-- Die Fälle einzeln und in Dateireihenfolge ausführen.

-- TrT01: Alle Übersetzungen abrufen - Erwartung: alle Übersetzungen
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

-- TrT02: Alle Übersetzungen für Hund abrufen - Erwartung: dog, hound und chien
SELECT t1.term AS term_a, t2.term AS term_b
FROM translations AS tr
JOIN terms AS t1 on tr.term_a_id = t1.id
JOIN terms AS t2 ON tr.term_b_id = t2.id
WHERE t1.term = 'Hund' OR t2.term='Hund';

-- TrT03: Übersetzung von dog abrufen - Erwartung: Hund
SELECT t1.term AS term_a, t2.term AS term_b
FROM translations AS tr
JOIN terms AS t1 ON tr.term_a_id = t1.id
JOIN terms AS t2 ON tr.term_b_id = t2.id
WHERE t1.term = 'dog' OR t2.term = 'dog';

-- TrT4: Hund - dog erneut einfügen - Erwartung: UNIQUE-Fehler
INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Hund' AND t2.term = 'dog';

-- TrT05: Hund - dog mit umgekehrter ID Reihenfolge einfügen - Erwartung: CHECK-Fehler
INSERT INTO translations (term_a_id, term_b_id)
SELECT MAX(t1.id, t2.id), MIN(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Hund' AND t2.term = 'dog';

-- TrT06: Hund - Hund - Erwartung: CHECK-Fehler
INSERT INTO translations (term_a_id,term_b_id)
SELECT t1.id, t2.id
FROM terms AS t1, terms AS t2
WHERE t1.term='Hund' AND t2.term='Hund';

-- TrT07: Nicht existierende ID als term_a_id einfügen - Erwartung: FOREIGN-KEY-Fehler
INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(id)-1, MIN(id)
FROM terms;

-- TrT08: Nicht existierende ID als term_b_id einfügen - Erwartung: FOREIGN-KEY-Fehler
INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(id), MAX(id)+1
FROM terms;

-- TrT09: NULL als term_a_id verwenden - Erwartung: NOT-NULL-Fehler
INSERT INTO translations (term_a_id, term_b_id)
SELECT NULL, MIN(id)
FROM terms;

-- TrT10: NULL als term_b_id verwenden - Erwartung: NOT-NULL-Fehler
INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(id), NULL
FROM terms;

-- TrT11: Neue gültige Verbindung mit bereits vergebener Übersetzungs-ID prüfen - Erwartung PRIMARY-KEY-Fehler
INSERT INTO translations (id, term_a_id, term_b_id)
SELECT (SELECT MIN(id) FROM translations), MIN(t1.id, t2.id), MAX(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Katze' AND t2.term = 'house';

-- TrT12: Automatisch vergebene ID und Anzahl der Übersetzungen prüfen - Erwartung: 5 Datensätze, 5 IDs
SELECT
    COUNT(*) AS number_of_translations,
    COUNT(DISTINCT id) AS unique_ids
FROM translations;

-- TrT3: Haus - house zu Haus - hound ändern - Erwartung: erfolgreich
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

-- Kontrolle nach TrT13: Nur hound - Haus erscheint; Haus - house ist verschwunden.
SELECT t1.term AS term_a, t2.term AS term_b
FROM translations AS tr
JOIN terms AS t1 ON tr.term_a_id = t1.id
JOIN terms AS t2 ON tr.term_b_id = t2.id
WHERE t1.term = 'Haus' OR t2.term = 'Haus';

-- TrT14: Bestehende Verbdinung in bereits vorhandene ändern - Erwartung: UNIQUE-Fehler
UPDATE translations
SET term_a_id=(SELECT term_a_id FROM translations WHERE id=(SELECT MIN(id) FROM translations)),
    term_b_id=(SELECT term_b_id FROM translations WHERE id=(SELECT MIN(id) FROM translations))
WHERE id=(SELECT MAX(id) FROM translations);

-- TrT15: Bestehende Verbindung zu einer Selbstverbindung ändern - Erwartung: CHECK-Fehler
UPDATE translations
SET term_a_id=term_b_id
WHERE id=(SELECT MAX(id) FROM translations);

-- TrT16: Bestehende Verbindung auf eine nicht-existente ID ändern - Erwartung: FOREIGN-KEY-Fehler
UPDATE translations
SET term_b_id = (SELECT MAX(id) + 1 FROM terms)
WHERE id = (SELECT MAX(id) FROM translations);

-- TrT17: Hund löschen, aber Übersetzung existiert - Erwartung: FOREIGN-KEY-Fehler
DELETE FROM terms
WHERE term='Hund';

-- TrT18: dog löschen, aber Übersetzung existiert - Erwartung: FOREIGN-KEY-Fehler
DELETE FROM terms
WHERE term='dog';

-- TrT19: Hund - dog löschen - Erwartung: erfolgreich
DELETE FROM translations
WHERE term_a_id = MIN(
        (SELECT id FROM terms WHERE term = 'Hund'),
        (SELECT id FROM terms WHERE term = 'dog')
    )
AND term_b_id = MAX(
        (SELECT id FROM terms WHERE term = 'Hund'),
        (SELECT id FROM terms WHERE term = 'dog')
    );

-- nach TrT19 prüfen, ob richtig gelöscht
SELECT tr.id, t1.term AS term_a, t2.term AS term_b
FROM translations AS tr
JOIN terms AS t1 ON tr.term_a_id = t1.id
JOIN terms AS t2 ON tr.term_b_id = t2.id;

-- TrT20: Begriffe dog und Hund nach dem löschen aufrufen - Erwartung: erfolgreich
SELECT term
FROM terms
WHERE term IN('Hund','dog');

-- TrT21: nach dem Löschen alle Übersetzungen für Hund abrufen - Erwartung: hound und chien
SELECT t1.term AS term_a, t2.term AS term_b
FROM translations AS tr
JOIN terms AS t1 on tr.term_a_id = t1.id
JOIN terms AS t2 ON tr.term_b_id = t2.id
WHERE t1.term = 'Hund' OR t2.term='Hund';

-- TrT22: dog erneut veruschen zu löschen - Erwartung: erfolgreich
DELETE FROM terms
WHERE term='dog';

-- nach TrT22 überprüfen
SELECT *
FROM terms
WHERE term = 'dog';

-- TrT23: suchen ob Verbindungen innerhalb einer Sprache existieren - Erwartung für die Testdaten: 0 Zeilen
-- Gleichsprachige Verbindungen werden durch die Trigger verhindert.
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

-- Aufräumen der DB
DELETE FROM translations;
DELETE FROM terms;
DELETE FROM languages;