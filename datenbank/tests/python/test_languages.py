import sqlite3
import pytest

# LT01: Überprüft, ob alle zentralen Sprachtestdaten vorhanden sind.
def test_lt01_get_languages(db_languages):
    result = db_languages.execute(
        """
        SELECT id, language_code, name
        FROM languages;
        """
    ).fetchall()

    expected = {
        (1,"de", "Deutsch"),
        (2,"en", "Englisch"),
        (3,"fr", "Französisch")
    }

    # Anzahl und Inhalt unabhängig von der Ergebnisreihenfolge prüfen.
    assert len(result) == len(expected)
    assert set(result) == expected

# LT02: Überprüft, ob doppelte Sprachcodes verhindert werden.
def test_lt02_duplicate_language_code(db_languages):

    # Erwartet eine Verletzung des UNIQUE-Constraints.
    with pytest.raises(
        sqlite3.IntegrityError,
        match=r"UNIQUE constraint failed: languages\.language_code"
    ):
        db_languages.execute(
            """
            INSERT INTO languages (language_code, name)
            VALUES ('de', 'Deutsch');
            """
        )

# LT03: Überprüft, ob leere Sprachcodes verhindert werden.
def test_lt03_empty_language_code(db_languages):
    with pytest.raises(
        sqlite3.IntegrityError,
        match="CHECK constraint failed"
    ):
        db_languages.execute(
            """
            INSERT INTO languages (language_code, name)
            VALUES ('', 'Testsprache');
            """
        )

# LT04: Überprüft, ob Sprachcodes mit Großbuchstaben verhindert werden.
def test_lt04_uppercase_language_code(db_languages):
    with pytest.raises(
        sqlite3.IntegrityError,
        match="CHECK constraint failed"
    ):
        db_languages.execute(
            """
            INSERT INTO languages (language_code, name)
            VALUES ('FR', 'Französisch');
            """
        )

# LT05: Überprüft, ob Sprachcodes mit führenden oder
# nachgestellten Leerzeichen verhindert werden.
def test_lt05_language_code_with_outer_spaces(db_languages):

    # Führende Leerzeichen überprüfen.
    with pytest.raises(
        sqlite3.IntegrityError,
        match="CHECK constraint failed"
    ):
        db_languages.execute(
            """
            INSERT INTO languages (language_code, name)
            VALUES (' fr', 'Französisch');
            """
        )

    # Nachgestellte Leerzeichen überprüfen.
    with pytest.raises(
        sqlite3.IntegrityError,
        match="CHECK constraint failed"
    ):
        db_languages.execute(
            """
            INSERT INTO languages (language_code, name)
            VALUES ('fr ', 'Französisch');
            """
        )

# LT06: Überprüft, ob NULL als Sprachcode verhindert wird.
def test_lt06_null_language_code(db_languages):
    with pytest.raises(
        sqlite3.IntegrityError,
        match=r"NOT NULL constraint failed: languages\.language_code"
    ):
        db_languages.execute(
            """
            INSERT INTO languages (language_code, name)
            VALUES (NULL, 'Testsprache');
            """
        )

# LT07: Überprüft, ob leere Sprachnamen verhindert werden.
def test_lt07_empty_language_name(db_languages):
    with pytest.raises(
        sqlite3.IntegrityError,
        match="CHECK constraint failed"
    ):
        db_languages.execute(
            """
            INSERT INTO languages (language_code, name)
            VALUES ('it', '');
            """
        )

# LT08: Überprüft, ob Sprachnamen mit führenden oder
# nachgestellten Leerzeichen verhindert werden.
def test_lt08_language_name_with_outer_spaces(db_languages):

    # Führende Leerzeichen überprüfen.
    with pytest.raises(
        sqlite3.IntegrityError,
        match="CHECK constraint failed"
    ):
        db_languages.execute(
            """
            INSERT INTO languages (language_code, name)
            VALUES ('it', ' Italienisch');
            """
        )

    # Nachgestellte Leerzeichen überprüfen.
    with pytest.raises(
        sqlite3.IntegrityError,
        match="CHECK constraint failed"
    ):
        db_languages.execute(
            """
            INSERT INTO languages (language_code, name)
            VALUES ('it', 'Italienisch ');
            """
        )

# LT09: Überprüft, ob NULL als Sprachname verhindert wird.
def test_lt09_null_language_name(db_languages):
    with pytest.raises(
        sqlite3.IntegrityError,
        match=r"NOT NULL constraint failed: languages\.name"
    ):
        db_languages.execute(
            """
            INSERT INTO languages (language_code, name)
            VALUES ('it', NULL);
            """
        )

# LT10: Überprüft, ob der Name einer vorhandenen Sprache geändert werden kann.
def test_lt10_update_language_name(db_languages):
    
    # Sprachname ändern.
    db_languages.execute(
        """
        UPDATE languages
        SET name = 'German'
        WHERE language_code = 'de';
        """
    )

    # Geänderten Datensatz auslesen und überprüfen.
    result = db_languages.execute(
            """
            SELECT language_code, name
            FROM languages
            WHERE language_code = 'de';
            """
        ).fetchone()

    assert result == ("de","German")

# LT11: Überprüft das Hinzufügen und Löschen einer unbenutzten Sprache.
def test_lt11_insert_and_delete_language(db_languages):
    
    # Neue Sprache hinzufügen.
    db_languages.execute(
        """
        INSERT INTO languages (language_code, name)
        VALUES ('es', 'Spanisch');
        """
    )

    # Erfolgreiches Einfügen überprüfen.
    result = db_languages.execute(
        """
        SELECT language_code, name
        FROM languages
        WHERE language_code = 'es';
        """
    ).fetchone()

    assert result == ("es", "Spanisch")

    # Neu hinzugefügte Sprache löschen.
    db_languages.execute(
        """
        DELETE FROM languages
        WHERE language_code = 'es';
        """
    )

    result = db_languages.execute(
        """
        SELECT language_code, name
        FROM languages
        WHERE language_code = 'es';
        """
    ).fetchone()

    # fetchone() liefert None, wenn kein Datensatz gefunden wurde.
    assert result is None

# LT12: Überprüft, ob doppelte Sprach-IDs verhindert werden.
def test_lt12_duplicate_language_id(db_languages):
    with pytest.raises(
        sqlite3.IntegrityError,
        match=r"UNIQUE constraint failed: languages\.id"
    ):
        db_languages.execute(
            """
            INSERT INTO languages (id, language_code, name)
            SELECT id, 'it', 'Italienisch'
            FROM languages
            WHERE language_code = 'de';
            """
        )

# LT13: Überprüft die Anzahl der Sprachen und die Eindeutigkeit ihrer IDs.
def test_lt13_unique_language_ids(db_languages):
    result = db_languages.execute(
        """
        SELECT
            COUNT(*) AS number_of_languages,
            COUNT(DISTINCT id) AS unique_ids
        FROM languages;
        """
    ).fetchone()

    assert result == (3,3)