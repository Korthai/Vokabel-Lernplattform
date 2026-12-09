-- Sprachcode eindeutig; lower() prüft in der Standardkonfiguration ASCII-Großbuchstaben; trim() entfernt standardmäßig äußere Leerzeichen.
CREATE TABLE languages(
    id INTEGER PRIMARY KEY,

    language_code TEXT NOT NULL UNIQUE
        CHECK(
            length(language_code)>0
            AND language_code=trim(language_code)
            AND language_code=lower(language_code)
        ),
    
    name TEXT NOT NULL
        CHECK(
            length(name)>0
            AND name=trim(name)
        )
);

-- Begriffe gehören zu genau einer Sprache. Gleich geschriebene Begriffe in verschiedenen Sprachen sowie Groß-/Kleinschreibvarianten sind zulässig.
-- Änderungen der Sprach-ID werden durch einen Trigger überprüft, damit keine gleichsprachigen Übersetzungsverbindungen entstehen.
CREATE TABLE terms(
    id INTEGER PRIMARY KEY,

    language_id INTEGER NOT NULL,

    term TEXT NOT NULL
        CHECK(
            length(term)>0
            AND term=trim(term)
        ),
    
    FOREIGN KEY(language_id)
        REFERENCES languages(id)
        ON DELETE RESTRICT, -- Eine Sprache mit zugeordneten Begriffen bleibt erhalten.

    UNIQUE (language_id, term) -- lässt jeden Begriff in jeder Sprache nur einmal zu       
);

-- Eine Zeile pro ungeordnetem Begriffspaar. Aufsteigende Begriffs-IDs verhindern Selbstverbindungen und legen eine eindeutige Speicherreihenfolge fest.
-- Der UNIQUE-Constraint verhindert doppelte Begriffspaare. Übersetzungsverbindungen sind ausschließlich zwischen Begriffen unterschiedlicher Sprachen zulässig.
-- Diese Anforderung wird durch die Trigger in triggers.sql abgesichert.
CREATE TABLE translations(
    id INTEGER PRIMARY KEY,

    term_a_id INTEGER NOT NULL,
    term_b_id INTEGER NOT NULL,

    FOREIGN KEY (term_a_id)
        REFERENCES terms(id)
        ON DELETE RESTRICT,
    
    FOREIGN KEY (term_b_id)
        REFERENCES terms(id)
        ON DELETE RESTRICT,
    
    UNIQUE(term_a_id,term_b_id),

    CHECK(term_a_id<term_b_id)
);