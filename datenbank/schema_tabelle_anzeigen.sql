-- Struktur der Tabellen, Indizes und Ansichten von Hand prüfen.
SELECT type, name, sql
FROM sqlite_schema
WHERE name IN ('languages', 'terms', 'translations', 'idx_translations_term_b',
               'v_translations', 'v_directional_translations')
ORDER BY type, name;
