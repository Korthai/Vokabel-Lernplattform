-- Index für die zweite Begriffs-ID - deckt die Suche nach term_b_id ab (term_a_id wird bereits durch den automatischen UNIQUE-Index auf (term_a_id, term_b_id) abgedeckt)
CREATE INDEX IF NOT EXISTS idx_translations_term_b
ON translations (term_b_id);

-- Alle Indizes lassen sich so aufrufen - dort alle automatischen und manuellen sichtbar
PRAGMA index_list('translations');