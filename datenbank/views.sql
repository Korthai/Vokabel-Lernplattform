-- Lesesicht mit einer Zeile je gespeichertem Paar. Die JOINs ergänzen aktuelle Texte, Sprach-IDs und Sprachcodes. A und B folgen der Speicherreihenfolge.
CREATE VIEW IF NOT EXISTS v_translations AS
SELECT
    tr.id AS translation_id,
    tr.term_a_id,
    t1.term AS term_a,
    t1.language_id AS language_a_id,
    l1.language_code AS language_a_code,
    tr.term_b_id,
    t2.term AS term_b,
    t2.language_id AS language_b_id,
    l2.language_code AS language_b_code
FROM translations AS tr
JOIN terms AS t1 ON tr.term_a_id=t1.id
JOIN terms AS t2 ON tr.term_b_id=t2.id
JOIN languages AS l1 ON t1.language_id=l1.id
JOIN languages AS l2 ON t2.language_id=l2.id;

-- UNION ALL liefert aus jedem Paar zwei gerichtete Zeilen mit derselben ID. Texte, IDs und Sprachcodes wechseln gemeinsam die Seite.
-- Abfragen können nach Quell- und Zielsprache filtern.
CREATE VIEW IF NOT EXISTS v_directional_translations AS
SELECT
    translation_id,
    term_a_id AS source_term_id,
    term_a AS source_term,
    language_a_id AS source_language_id,
    language_a_code AS source_language_code,
    term_b_id AS target_term_id,
    term_b AS target_term,
    language_b_id AS target_language_id,
    language_b_code AS target_language_code
FROM v_translations

UNION ALL

SELECT
    translation_id,
    term_b_id AS source_term_id,
    term_b AS source_term,
    language_b_id AS source_language_id,
    language_b_code AS source_language_code,
    term_a_id AS target_term_id,
    term_a AS target_term,
    language_a_id AS target_language_id,
    language_a_code AS target_language_code
FROM v_translations;