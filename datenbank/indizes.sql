-- Der automatische UNIQUE-Index auf (term_a_id, term_b_id) unterstützt Abfragen nach dem Paar oder nach seiner ersten Spalte.
-- Dieser nicht eindeutige Index ergänzt Abfragen nach term_b_id allein, auch bei der Fremdschlüsselprüfung beim Löschen eines Begriffs.
CREATE INDEX IF NOT EXISTS idx_translations_term_b
ON translations (term_b_id);