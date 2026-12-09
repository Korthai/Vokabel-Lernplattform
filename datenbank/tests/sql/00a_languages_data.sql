-- A: Sprachen. Erwartet: de, en, fr.
INSERT INTO languages (language_code, name)
VALUES
    ('de', 'Deutsch'),
    ('en', 'Englisch'),
    ('fr', 'Französisch');

SELECT * FROM languages;