-- Gemeinsame Testdaten für eine neue SQLite-Testdatenbank. Je Testdatei nur die im Dateikopf genannten Abschnitte ausführen.

-- A: Sprachen. Erwartet: de, en, fr.
INSERT INTO languages (language_code, name)
VALUES
    ('de', 'Deutsch'),
    ('en', 'Englisch'),
    ('fr', 'Französisch');

SELECT * FROM languages;

-- B: Begriffe. Benötigt A. Erwartet: 8 Begriffe.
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
SELECT * FROM terms;

-- C: Übersetzungen. Benötigt A und B. Erwartet: 5 Verbindungen.
-- Das Eingabepaar house–Haus prüft MIN/MAX auch bei umgekehrter Eingabereihenfolge.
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
WHERE t1.term = 'house' AND t2.term = 'Haus';

INSERT INTO translations (term_a_id, term_b_id)
SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
FROM terms AS t1, terms AS t2
WHERE t1.term = 'Hund' AND t2.term = 'chien';
SELECT * FROM translations;