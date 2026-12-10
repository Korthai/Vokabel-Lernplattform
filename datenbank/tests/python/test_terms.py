import sqlite3
import pytest

# TT01: Überprüft, ob alle Begriffstestdaten mit korrekter Sprachzuordnung vorhanden sind.
def test_tt01_get_terms(db_terms):
    
    result = db_terms.execute(
        """
        SELECT t.id, t.term, t.language_id, l.language_code
        FROM terms AS t
        JOIN languages AS l ON t.language_id = l.id;
        """
    ).fetchall()
    
    expected = {
        (1, "Hund", 1, "de"),
        (2, "dog", 2, "en"),
        (3, "hound", 2, "en"),
        (4, "Katze", 1, "de"),
        (5, "cat", 2, "en"),
        (6, "Haus", 1, "de"),
        (7, "house", 2, "en"),
        (8, "chien", 3, "fr")
    }

    # Anzahl und Inhalt unabhängig von der Ergebnisreihenfolge prüfen
    assert len(result) == len(expected)
    assert set(result) == expected

# TT02: Überprüft, ob doppelte Begriffe innerhalb derselben Sprache verhindert werden.
def test_tt02_duplicate_term(db_terms):
    with pytest.raises(
        sqlite3.IntegrityError,
        match=r"UNIQUE constraint failed: terms\.language_id, terms\.term"
    ):
        db_terms.execute(
        """
        INSERT INTO terms (language_id, term)
        SELECT id, 'Hund'
        FROM languages
        WHERE language_code='de';
        """
        )

# TT03: Überprüft, ob gleich geschriebene Begriffe in verschiedenen Sprachen zulässig sind.
def test_tt03_same_term_different_languages(db_terms):

    # Denselben Begriff in zwei verschiedenen Sprachen einfügen.
    db_terms.execute(
        """
        INSERT INTO terms (language_id, term)
        SELECT id, 'Hand'
        FROM languages
        WHERE language_code IN ('de', 'en');
        """
    )
    
    result = db_terms.execute(
        """
        SELECT l.language_code, t.term
        FROM terms AS t
        JOIN languages AS l ON t.language_id=l.id
        WHERE t.term='Hand';
        """
    ).fetchall()

    expected = {
        ("de","Hand",),
        ("en","Hand",)
    }
        
    assert len(result) == len(expected)
    assert set(result) == expected

# TT04: Überprüft, ob Begriffe mit unterschiedlicher Groß- und Kleinschreibung innerhalb einer Sprache zulässig sind.
def test_tt04_case_sensitive_terms(db_terms):
    
    db_terms.execute(
        """
        INSERT INTO terms (language_id, term)
        SELECT id, 'arm'
        FROM languages
        WHERE language_code='de';
        """
    )

    db_terms.execute(
        """
        INSERT INTO terms (language_id, term)
        SELECT id, 'Arm'
        FROM languages AS language_id
        WHERE language_code='de';
        """
    )

    result = db_terms.execute(
        """
        SELECT l.language_code, t.term
        FROM terms AS t
        JOIN languages AS l ON t.language_id=l.id
        WHERE t.term IN('Arm','arm');
        """
    ).fetchall()
        
    expected = {
        ("de","arm",),
        ("de","Arm",)
    }
                
    assert len(result) == len(expected)
    assert set(result) == expected

# TT05: Überprüft, ob Begriffe mit einer nicht vorhandenen Sprach-ID verhindert werden.
def test_tt05_invalid_language_id(db_terms):
    with pytest.raises(
        sqlite3.IntegrityError,
        match="FOREIGN KEY constraint failed"
    ):
        db_terms.execute(
            """
            INSERT INTO terms(language_id, term)
            VALUES ((SELECT MAX(id) + 1 FROM languages), 'Test');
            """
        )

# TT06: Überprüft, ob NULL als Sprach-ID verhindert wird.
def test_tt06_null_language_id(db_terms):
    with pytest.raises(
        sqlite3.IntegrityError,
        match=r"NOT NULL constraint failed: terms\.language_id"
    ):
        db_terms.execute(
            """
            INSERT INTO terms(language_id, term)
            VALUES (NULL,'Test');
            """
        )

# TT07: Überprüft, ob NULL als Begriffstext verhindert wird.
def test_tt07_null_term(db_terms):
    with pytest.raises(
        sqlite3.IntegrityError,
        match=r"NOT NULL constraint failed: terms\.term"
    ):
        db_terms.execute(
            """
            INSERT INTO terms (language_id, term)
            SELECT id, NULL
            FROM languages
            WHERE language_code = 'de';
            """
        )

# TT08: Überprüft, ob leere Begriffstexte verhindert werden.
def test_tt08_empty_term(db_terms):
    with pytest.raises(
        sqlite3.IntegrityError,
        match="CHECK constraint failed"
    ):
        db_terms.execute(
            """
            INSERT INTO terms (language_id, term)
            SELECT id, ''
            FROM languages
            WHERE language_code = 'de';
            """
        )

# TT09: Überprüft, ob Begriffe mit führenden Leerzeichen verhindert werden.
def test_tt09_term_with_leading_space(db_terms):
    with pytest.raises(
        sqlite3.IntegrityError,
        match="CHECK constraint failed"
    ):
        db_terms.execute(
            """
            INSERT INTO terms (language_id, term)
            SELECT id, ' Hund'
            FROM languages
            WHERE language_code = 'de';
            """
        )

# TT10: Überprüft, ob Begriffe mit nachgestellten Leerzeichen verhindert werden.
def test_tt10_term_with_trailing_space(db_terms):
    with pytest.raises(
        sqlite3.IntegrityError,
        match="CHECK constraint failed"
    ):
        db_terms.execute(
            """
            INSERT INTO terms (language_id, term)
            SELECT id, 'Hund '
            FROM languages
            WHERE language_code = 'de';
            """
        )

# TT11: Überprüft, ob Begriffe, die ausschließlich aus gewöhnlichen Leerzeichen bestehen, verhindert werden.
def test_tt11_spaces_only_term(db_terms):
    with pytest.raises(
        sqlite3.IntegrityError,
        match="CHECK constraint failed"
    ):
        db_terms.execute(
            """
            INSERT INTO terms (language_id, term)
            SELECT id, ' '
            FROM languages
            WHERE language_code = 'de';
            """
        )

# TT12: Überprüft, ob Begriffe aus mehreren Wörtern mit inneren Leerzeichen zulässig sind.
def test_tt12_term_with_inner_spaces(db_terms):
    
    db_terms.execute(
        """
        INSERT INTO terms (language_id, term)
        SELECT id, 'Guten Morgen'
        FROM languages
        WHERE language_code = 'de';
        """
    )

    # Erfolgreiches Einfügen einschließlich Sprachzuordnung überprüfen.
    result = db_terms.execute(
        """
        SELECT l.language_code, t.term
        FROM terms AS t
        JOIN languages AS l ON t.language_id = l.id
        WHERE t.term = 'Guten Morgen';
        """
    ).fetchall()

    assert result == [("de", "Guten Morgen")]

# TT13: Überprüft, ob doppelte Begriffs-IDs verhindert werden
def test_tt13_duplicate_term_id(db_terms):
    with pytest.raises(
        sqlite3.IntegrityError,
        match=r"UNIQUE constraint failed: terms\.id"
    ):
        db_terms.execute(
            """
            INSERT INTO terms (id, language_id, term)
            SELECT id, language_id, 'Test'
            FROM terms
            WHERE term = 'Hund';
            """
        )

# TT14: Überprüft die Anzahl der Begriffe und die Eindeutigkeit ihrer automatisch vergebenen IDs.
def test_tt14_unique_term_ids(db_terms):
    
    result = db_terms.execute(
        """
        SELECT
            COUNT(*) AS number_of_terms,
            COUNT(DISTINCT id) AS unique_ids
        FROM terms;
        """
    ).fetchone()
    
    assert result == (8,8)

# TT15: Überprüft, ob der Text eines vorhandenen Begriffs geändert werden kann.
def test_tt15_update_term(db_terms):

    # Vorhandenen Begriff ändern.
    db_terms.execute(
        """
        UPDATE terms
        SET term = 'Hunde'
        WHERE term = 'Hund';
        """
    )

    # Überprüfen, ob ausschließlich der geänderte Begriff vorhanden ist.
    result = db_terms.execute(
        """
        SELECT term
        FROM terms
        WHERE term IN ('Hund', 'Hunde');
        """
    ).fetchall()
        
    assert result == [("Hunde",)]

# TT16: Überprüft, ob die Änderung zu einem bereits vorhandenen Begriff derselben Sprache verhindert wird.
def test_tt16_update_to_duplicate_term(db_terms):
    with pytest.raises(
        sqlite3.IntegrityError,
        match=r"UNIQUE constraint failed: terms\.language_id, terms\.term"
    ):
        db_terms.execute(
            """
            UPDATE terms
            SET term = 'Katze'
            WHERE term = 'Hund';
            """
        )

# TT17: Überprüft, ob die Änderung der Sprach-ID zu einer nicht vorhandenen Sprache verhindert wird.
def test_tt17_update_to_invalid_language_id(db_terms):
    with pytest.raises(
        sqlite3.IntegrityError,
        match="FOREIGN KEY constraint failed"
    ):
        db_terms.execute(
            """
            UPDATE terms
            SET language_id = (SELECT MAX(id) + 1 FROM languages)
            WHERE term = 'Hund';
            """
        )

# TT18: Überprüft, ob ein Begriff ohne zugehörige Übersetzungsverbindungen gelöscht werden kann.
def test_tt18_delete_term(db_terms):
    
    # Vorhandenen Begriff löschen.
    db_terms.execute(
        """
        DELETE FROM terms
        WHERE term = 'Hund';
        """
    )
    
    result = db_terms.execute(
        """
        SELECT *
        FROM terms
        WHERE term = 'Hund';
        """
    ).fetchone()

    # fetchone() liefert None, wenn kein Datensatz gefunden wurde.        
    assert result is None

    result = db_terms.execute(
        """
        SELECT COUNT(*)
        FROM terms;
        """
    ).fetchone()[0]

    # Überprüfen, ob genau ein Begriff entfernt wurde.            
    assert result == 7

# TT19: Überprüft, ob das Löschen einer Sprache mit noch zugeordneten Begriffen verhindert wird
def test_tt19_delete_referenced_language(db_terms):
    with pytest.raises(
        sqlite3.IntegrityError,
        match="FOREIGN KEY constraint failed"
    ):
        db_terms.execute(
            """
            DELETE FROM languages
            WHERE language_code='en';
            """
        )