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