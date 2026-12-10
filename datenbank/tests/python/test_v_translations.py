import sqlite3
import pytest

# VTT01: Überprüft Anzahl, Bezeichnungen und Reihenfolge der Attribute der View v_translations.
def test_vtt01_view_columns(db_translations):
    result = db_translations.execute(
        "PRAGMA table_info(v_translations);"
    ).fetchall()

    # PRAGMA table_info liefert eine Ergebniszeile je Attribut; row[1] enthält den Attributnamen
    columns = [row[1] for row in result]

    expected = [
        "translation_id",
        "term_a_id",
        "term_a",
        "language_a_id",
        "language_a_code",
        "term_b_id",
        "term_b",
        "language_b_id",
        "language_b_code"
    ]

    assert columns == expected

# VTT02: Überprüft, ob jede gespeicherte Übersetzungsverbindung genau einmal in der View erscheint.
def test_vtt02_view_row_count(db_translations):
    result = db_translations.execute(
        """
        SELECT
            (SELECT COUNT(*) FROM translations) AS number_of_translations,
            COUNT(*) AS number_of_view_rows,
            COUNT(DISTINCT translation_id) AS unique_ids
        FROM v_translations;
        """
    ).fetchone()

    assert result == (5, 5, 5)

# VTT03: Überprüft die vollständige Darstellung der Übersetzungsverbindung Hund - dog.
def test_vtt03_get_translation(db_translations):
    result = db_translations.execute(
        """
        SELECT *
        FROM v_translations
        WHERE term_a = 'Hund' AND term_b = 'dog';
        """
    ).fetchall()

    assert result == [
        (1, 1, "Hund", 1, "de", 2, "dog", 2, "en")
    ]

# VTT04: Überprüft alle Übersetzungsverbindungen von Hund.
def test_vtt04_get_translations_for_hund(db_translations):
    result = db_translations.execute(
        """
        SELECT *
        FROM v_translations
        WHERE term_a = 'Hund' OR term_b = 'Hund';
        """
    ).fetchall()

    expected = {
        (1, 1, "Hund", 1, "de", 2, "dog", 2, "en"),
        (2, 1, "Hund", 1, "de", 3, "hound", 2, "en"),
        (5, 1, "Hund", 1, "de", 8, "chien", 3, "fr")
    }

    assert len(result) == len(expected)
    assert set(result) == expected

# VTT05: Überprüft die Filterung der Übersetzungsverbindungen zwischen Deutsch und Englisch.
def test_vtt05_filter_by_languages(db_translations):
    result = db_translations.execute(
        """
        SELECT term_a, term_b
        FROM v_translations
        WHERE (language_a_code = 'de' AND language_b_code = 'en')
           OR (language_a_code = 'en' AND language_b_code = 'de');
        """
    ).fetchall()

    expected = {
        ("Hund", "dog"),
        ("Hund", "hound"),
        ("Katze", "cat"),
        ("Haus", "house")
    }

    assert len(result) == len(expected)
    assert set(result) == expected

# VTT06: Überprüft, ob neu eingefügte Übersetzungsverbindungen unmittelbar in der View erscheinen.
def test_vtt06_insert_translation(db_translations):
    db_translations.execute(
        """
        INSERT INTO translations (term_a_id, term_b_id)
        SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
        FROM terms AS t1, terms AS t2
        WHERE t1.term = 'Katze' AND t2.term = 'house';
        """
    )

    result = db_translations.execute(
        """
        SELECT *
        FROM v_translations
        WHERE term_a = 'Katze' AND term_b = 'house';
        """
    ).fetchall()

    assert result == [
        (6, 4, "Katze", 1, "de", 7, "house", 2, "en")
    ]

    # Die neue Verbindung muss auch die Anzahl der View-Zeilen erhöhen.
    result = db_translations.execute(
        "SELECT COUNT(*) FROM v_translations;"
    ).fetchone()[0]

    assert result == 6

# VTT07: Überprüft, ob Änderungen eines Begriffstextes in allen betroffenen View-Zeilen erscheinen.
def test_vtt07_update_term(db_translations):
    db_translations.execute(
        """
        UPDATE terms
        SET term = 'Hunde'
        WHERE term = 'Hund';
        """
    )

    result = db_translations.execute(
        """
        SELECT term_a, term_b
        FROM v_translations
        WHERE term_a IN ('Hund', 'Hunde')
           OR term_b IN ('Hund', 'Hunde');
        """
    ).fetchall()

    expected = {
        ("Hunde", "dog"),
        ("Hunde", "hound"),
        ("Hunde", "chien")
    }

    assert len(result) == len(expected)
    assert set(result) == expected


# VTT08: Überprüft, ob Änderungen eines Sprachcodes in allen betroffenen View-Zeilen erscheinen.
def test_vtt08_update_language_code(db_translations):
    db_translations.execute(
        """
        UPDATE languages
        SET language_code = 'eng'
        WHERE language_code = 'en';
        """
    )

    result = db_translations.execute(
        """
        SELECT term_a, language_a_code, term_b, language_b_code
        FROM v_translations;
        """
    ).fetchall()

    # Vier deutsch-englische Verbindungen werden aktualisiert; die deutsch-französische Verbindung bleibt unverändert.
    expected = {
        ("Hund", "de", "dog", "eng"),
        ("Hund", "de", "hound", "eng"),
        ("Katze", "de", "cat", "eng"),
        ("Haus", "de", "house", "eng"),
        ("Hund", "de", "chien", "fr")
    }

    assert len(result) == len(expected)
    assert set(result) == expected

# VTT09: Überprüft, ob eine geänderte Übersetzungsverbindung mit korrekter Begriffs- und Sprachzuordnung in der View erscheint.
def test_vtt09_update_translation(db_translations):

    # Vorhandene Verbindung Haus - house zu hound - Haus ändern.
    db_translations.execute(
        """
        UPDATE translations
        SET term_a_id = MIN(
                (SELECT id FROM terms WHERE term = 'Haus'),
                (SELECT id FROM terms WHERE term = 'hound')
            ),
            term_b_id = MAX(
                (SELECT id FROM terms WHERE term = 'Haus'),
                (SELECT id FROM terms WHERE term = 'hound')
            )
        WHERE term_a_id = (
            SELECT id FROM terms WHERE term = 'Haus'
        )
        AND term_b_id = (
            SELECT id FROM terms WHERE term = 'house'
        );
        """
    )

    # Neue und alte Verbindung gemeinsam überprüfen.
    result = db_translations.execute(
        """
        SELECT *
        FROM v_translations
        WHERE (term_a = 'hound' AND term_b = 'Haus')
           OR (term_a = 'Haus' AND term_b = 'house');
        """
    ).fetchall()

    assert result == [
        (4, 3, "hound", 2, "en", 6, "Haus", 1, "de")
    ]

    # Der Sprachfilter muss Verbindungen unabhängig von ihrer A-/B-Speicherreihenfolge erfassen.
    result = db_translations.execute(
        """
        SELECT term_a, term_b
        FROM v_translations
        WHERE (language_a_code = 'de' AND language_b_code = 'en')
           OR (language_a_code = 'en' AND language_b_code = 'de');
        """
    ).fetchall()

    expected = {
        ("Hund", "dog"),
        ("Hund", "hound"),
        ("Katze", "cat"),
        ("hound", "Haus")
    }

    assert len(result) == len(expected)
    assert set(result) == expected

# VTT10: Überprüft, ob gelöschte Übersetzungsverbindungen unmittelbar aus der View verschwinden.
def test_vtt10_delete_translation(db_translations):
    db_translations.execute(
        """
        DELETE FROM translations
        WHERE term_a_id = (
            SELECT id FROM terms WHERE term = 'Hund'
        )
        AND term_b_id = (
            SELECT id FROM terms WHERE term = 'dog'
        );
        """
    )

    result = db_translations.execute(
        """
        SELECT term_a, term_b
        FROM v_translations;
        """
    ).fetchall()

    expected = {
        ("Hund", "hound"),
        ("Katze", "cat"),
        ("Haus", "house"),
        ("Hund", "chien")
    }

    assert len(result) == len(expected)
    assert set(result) == expected


# VTT11: Überprüft, ob direktes Einfügen in die View verhindert wird.
def test_vtt11_insert_into_view(db_translations):
    with pytest.raises(
        sqlite3.OperationalError,
        match="cannot modify v_translations because it is a view"
    ):
        db_translations.execute(
            """
            INSERT INTO v_translations (term_a_id, term_b_id)
            SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
            FROM terms AS t1, terms AS t2
            WHERE t1.term = 'Katze' AND t2.term = 'house';
            """
        )

# VTT12: Überprüft, ob direktes Ändern der View verhindert wird.
def test_vtt12_update_view(db_translations):
    with pytest.raises(
        sqlite3.OperationalError,
        match="cannot modify v_translations because it is a view"
    ):
        db_translations.execute(
            """
            UPDATE v_translations
            SET term_a = 'Hunde'
            WHERE term_a = 'Hund';
            """
        )

# VTT13: Überprüft, ob direktes Löschen aus der View verhindert wird.
def test_vtt13_delete_from_view(db_translations):
    with pytest.raises(
        sqlite3.OperationalError,
        match="cannot modify v_translations because it is a view"
    ):
        db_translations.execute(
            """
            DELETE FROM v_translations
            WHERE term_a = 'Hund' AND term_b = 'dog';
            """
        )

# VTT14: Überprüft, ob die View nach dem Löschen sämtlicher Übersetzungsverbindungen leer ist.
def test_vtt14_empty_view(db_translations):
    db_translations.execute(
        "DELETE FROM translations;"
    )

    result = db_translations.execute(
        "SELECT * FROM v_translations;"
    ).fetchall()

    assert result == []