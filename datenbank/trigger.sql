-- Verhindert das Einfügen von Übersetzungsverbindungen zwischen unterschiedlichen Begriffen derselben Sprache.
CREATE TRIGGER IF NOT EXISTS trg_translations_language_insert
BEFORE INSERT ON translations   -- Greift, bevor die neue Zeile gespeichert wird
FOR EACH ROW
WHEN NEW.term_a_id < NEW.term_b_id  -- Prüft nur gültige Reihenfolge (Rest fängt CHECK-Constraint ab)
AND (
    SELECT language_id
    FROM terms
    WHERE id = NEW.term_a_id    -- Sprache des ersten Begriffs (NEW = der neu einzufügende Datensatz)
) = (
    SELECT language_id
    FROM terms
    WHERE id = NEW.term_b_id    -- Sprache des zweiten Begriffs -> wenn identisch, greift der Trigger
)
BEGIN
    SELECT RAISE(ABORT, 'Term muss eine andere Sprache haben'); -- Bricht den INSERT-Befehl sofort mit Fehlermeldung ab
END;


-- Verhindert, dass eine bestehende Übersetzungsverbindung in eine gleichsprachige Verbindung geändert wird.
CREATE TRIGGER IF NOT EXISTS trg_translations_language_update
BEFORE UPDATE OF term_a_id, term_b_id ON translations   -- Greift nur, wenn sich einer der beiden Begriffe ändert
FOR EACH ROW
WHEN NEW.term_a_id < NEW.term_b_id
AND (
    SELECT language_id
    FROM terms
    WHERE id = NEW.term_a_id    -- Vergleicht wieder die Sprachen der beiden neuen Begriffs-IDs
) = (
    SELECT language_id
    FROM terms
    WHERE id = NEW.term_b_id
)
BEGIN
    SELECT RAISE(ABORT, 'Term muss eine andere Sprache haben');
END;


-- Verhindert, dass durch die Änderung der Sprache eines Begriffs eine bestehende gleichsprachige Übersetzungsverbindung entsteht.
CREATE TRIGGER IF NOT EXISTS trg_terms_language_update
BEFORE UPDATE OF language_id ON terms   -- Greift nur, wenn die Sprache eines Begriffs geändert wird
FOR EACH ROW
WHEN NEW.language_id <> OLD.language_id -- Nur ausführen, wenn sich die Sprache wirklich ändert
AND EXISTS (
    SELECT 1    -- Ja/Nein-Prüfung (1 = Platzhalter): Gibt es mindestens einen Partner mit der neuen Sprache?
    FROM translations AS tr
    JOIN terms AS t
        ON (
            tr.term_a_id = OLD.id
            AND tr.term_b_id = t.id -- Fall A: Unser Wort (OLD.id) steht links -> hole rechten Partner (t)
        )
        OR (
            tr.term_b_id = OLD.id
            AND tr.term_a_id = t.id -- Fall B: Unser Wort (OLD.id) steht rechts -> hole linken Partner (t)
        )
    WHERE t.language_id = NEW.language_id   -- Konflikt: Der Partner hat bereits genau die Sprache, die unser Wort neu bekommen soll
)
BEGIN
    SELECT RAISE(ABORT, 'Term muss eine andere Sprache haben');
END;