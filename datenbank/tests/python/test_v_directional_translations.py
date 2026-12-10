import sqlite3
import pytest

# VDT01: Überprüft Anzahl, Bezeichnungen und Reihenfolge der Attribute der gerichteten Übersetzungsview.
def test_vdt01_view_columns(db_translations):
    result = db_translations.execute(
        "PRAGMA table_info(v_directional_translations);"
    ).fetchall()

    columns = [row[1] for row in result]

    expected = [
        "translation_id",
        "source_term_id",
        "source_term",
        "source_language_id",
        "source_language_code",
        "target_term_id",
        "target_term",
        "target_language_id",
        "target_language_code"
    ]

    assert columns == expected

# VDT02: Überprüft das Verhältnis zwischen gespeicherten und gerichteten Übersetzungsverbindungen.
def test_vdt02_directional_row_count(db_translations):
    result = db_translations.execute(
        """
        SELECT
            (SELECT COUNT(*) FROM translations) AS number_of_translations,
            COUNT(*) AS number_of_directional_translations
        FROM v_directional_translations;
        """
    ).fetchone()

    assert result == (5, 10)

# VDT03: Überprüft, ob jede gespeicherte Übersetzungsverbindung genau zwei gerichtete Ergebniszeilen besitzt.
def test_vdt03_two_directions_per_translation(db_translations):
    result = db_translations.execute(
        """
        SELECT
            translation_id,
            COUNT(*) AS number_of_directions
        FROM v_directional_translations
        GROUP BY translation_id;
        """
    ).fetchall()

    expected = {
        (1, 2),
        (2, 2),
        (3, 2),
        (4, 2),
        (5, 2)
    }

    assert len(result) == len(expected)
    assert set(result) == expected

# VDT04: Überprüft beide Richtungen einer Übersetzungsverbindung einschließlich korrekt vertauschter Begriffs- und Sprachinformationen.
def test_vdt04_get_both_directions(db_translations):
    result = db_translations.execute(
        """
        SELECT *
        FROM v_directional_translations
        WHERE (source_term = 'Hund' AND target_term = 'dog')
           OR (source_term = 'dog' AND target_term = 'Hund');
        """
    ).fetchall()

    expected = {
        (1, 1, "Hund", 1, "de", 2, "dog", 2, "en"),
        (1, 2, "dog", 2, "en", 1, "Hund", 1, "de")
    }

    assert len(result) == len(expected)
    assert set(result) == expected

# VDT05: Überprüft, ob keine doppelten gerichteten Begriffspaare vorhanden sind.
def test_vdt05_no_duplicate_directional_translations(db_translations):
    result = db_translations.execute(
        """
        SELECT
            source_term_id,
            target_term_id,
            COUNT(*) AS number_of_occurrences
        FROM v_directional_translations
        GROUP BY source_term_id, target_term_id
        HAVING COUNT(*) > 1;
        """
    ).fetchall()

    # HAVING COUNT(*) > 1 gibt ausschließlich mehrfach vorkommende Begriffspaare zurück; eine leere Ergebnisliste bedeutet, dass keine Duplikate existieren.
    assert result == []

# VDT06: Überprüft die Übersetzung von Hund aus dem Deutschen ins Englische.
def test_vdt06_translate_hund_de_to_en(db_translations):
    result = db_translations.execute(
        """
        SELECT source_term, target_term
        FROM v_directional_translations
        WHERE source_term = 'Hund'
        AND source_language_code = 'de'
        AND target_language_code = 'en';
        """
    ).fetchall()

    expected = {
        ("Hund", "dog"),
        ("Hund", "hound")
    }

    assert len(result) == len(expected)
    assert set(result) == expected

# VDT07: Überprüft die Übersetzung von dog aus dem Englischen ins Deutsche.
def test_vdt07_translate_dog_en_to_de(db_translations):
    result = db_translations.execute(
        """
        SELECT source_term, target_term
        FROM v_directional_translations
        WHERE source_term = 'dog'
        AND source_language_code = 'en'
        AND target_language_code = 'de';
        """
    ).fetchall()

    assert result == [("dog", "Hund")]

# VDT08a: Überprüft alle gerichteten Übersetzungsverbindungen aus dem Deutschen ins Englische.
def test_vdt08a_filter_de_to_en(db_translations):
    result = db_translations.execute(
        """
        SELECT source_term, target_term
        FROM v_directional_translations
        WHERE source_language_code = 'de'
        AND target_language_code = 'en';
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

# VDT08b: Überprüft alle gerichteten Übersetzungsverbindungen aus dem Englischen ins Deutsche.
def test_vdt08b_filter_en_to_de(db_translations):
    result = db_translations.execute(
        """
        SELECT source_term, target_term
        FROM v_directional_translations
        WHERE source_language_code = 'en'
        AND target_language_code = 'de';
        """
    ).fetchall()

    expected = {
        ("dog", "Hund"),
        ("hound", "Hund"),
        ("cat", "Katze"),
        ("house", "Haus")
    }

    assert len(result) == len(expected)
    assert set(result) == expected

# VDT08c: Überprüft alle gerichteten Übersetzungsverbindungen aus dem Deutschen ins Französische.
def test_vdt08c_filter_de_to_fr(db_translations):
    result = db_translations.execute(
        """
        SELECT source_term, target_term
        FROM v_directional_translations
        WHERE source_language_code = 'de'
        AND target_language_code = 'fr';
        """
    ).fetchall()

    assert result == [("Hund", "chien")]

# VDT08d: Überprüft alle gerichteten Übersetzungsverbindungen aus dem Französischen ins Deutsche.
def test_vdt08d_filter_fr_to_de(db_translations):
    result = db_translations.execute(
        """
        SELECT source_term, target_term
        FROM v_directional_translations
        WHERE source_language_code = 'fr'
        AND target_language_code = 'de';
        """
    ).fetchall()

    assert result == [("chien", "Hund")]

# VDT08e: Überprüft, ob ausschließlich direkte Übersetzungsverbindungen zwischen Sprachen ausgegeben werden.
def test_vdt08e_filter_en_to_fr(db_translations):
    result = db_translations.execute(
        """
        SELECT source_term, target_term
        FROM v_directional_translations
        WHERE source_language_code = 'en'
        AND target_language_code = 'fr';
        """
    ).fetchall()

    # Es darf keine indirekte Übersetzung über Deutsch erzeugt werden.
    assert result == []

# VDT09: Überprüft den Abruf einer nicht vorhandenen gerichteten Übersetzungsverbindung.
def test_vdt09_nonexistent_translation(db_translations):
    result = db_translations.execute(
        """
        SELECT source_term, target_term
        FROM v_directional_translations
        WHERE source_term = 'Hund'
        AND source_language_code = 'de'
        AND target_term = 'cat'
        AND target_language_code = 'en';
        """
    ).fetchall()

    assert result == []

# VDT10: Überprüft alle Übersetzungen von Hund ohne Einschränkung der Zielsprache.
def test_vdt10_translate_without_target_language(db_translations):
    result = db_translations.execute(
        """
        SELECT target_term, target_language_code
        FROM v_directional_translations
        WHERE source_term = 'Hund'
        AND source_language_code = 'de';
        """
    ).fetchall()

    expected = {
        ("dog", "en"),
        ("hound", "en"),
        ("chien", "fr")
    }

    assert len(result) == len(expected)
    assert set(result) == expected

# VDT11: Überprüft die Übersetzung von Hund aus dem Deutschen ins Französische.
def test_vdt11_translate_hund_de_to_fr(db_translations):
    result = db_translations.execute(
        """
        SELECT source_term, target_term
        FROM v_directional_translations
        WHERE source_term = 'Hund'
        AND source_language_code = 'de'
        AND target_language_code = 'fr';
        """
    ).fetchall()

    assert result == [("Hund", "chien")]

# VDT12: Überprüft die Übersetzung von chien aus dem Französischen ins Deutsche.
def test_vdt12_translate_chien_fr_to_de(db_translations):
    result = db_translations.execute(
        """
        SELECT source_term, target_term
        FROM v_directional_translations
        WHERE source_term = 'chien'
        AND source_language_code = 'fr'
        AND target_language_code = 'de';
        """
    ).fetchall()

    assert result == [("chien", "Hund")]

# VDT13: Überprüft, ob eine neu eingefügte Übersetzungsverbindung in beiden Richtungen in der View erscheint.
def test_vdt13_insert_translation(db_translations):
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
        FROM v_directional_translations
        WHERE (source_term = 'Katze' AND target_term = 'house')
           OR (source_term = 'house' AND target_term = 'Katze');
        """
    ).fetchall()

    expected = {
        (6, 4, "Katze", 1, "de", 7, "house", 2, "en"),
        (6, 7, "house", 2, "en", 4, "Katze", 1, "de")
    }

    assert len(result) == len(expected)
    assert set(result) == expected

    # Eine neue gespeicherte Verbindung erzeugt zwei neue View-Zeilen.
    result = db_translations.execute(
        "SELECT COUNT(*) FROM v_directional_translations;"
    ).fetchone()[0]

    assert result == 12

# VDT14: Überprüft, ob Änderungen eines Begriffstextes in beiden Übersetzungsrichtungen erscheinen.
def test_vdt14_update_term(db_translations):
    db_translations.execute(
        """
        UPDATE terms
        SET term = 'Hunde'
        WHERE term = 'Hund';
        """
    )

    result = db_translations.execute(
        """
        SELECT source_term, target_term
        FROM v_directional_translations
        WHERE source_term IN ('Hund', 'Hunde')
           OR target_term IN ('Hund', 'Hunde');
        """
    ).fetchall()

    expected = {
        ("Hunde", "dog"),
        ("dog", "Hunde"),
        ("Hunde", "hound"),
        ("hound", "Hunde"),
        ("Hunde", "chien"),
        ("chien", "Hunde")
    }

    assert len(result) == len(expected)
    assert set(result) == expected

# VDT15: Überprüft, ob Änderungen eines Sprachcodes in beiden Übersetzungsrichtungen erscheinen.
def test_vdt15_update_language_code(db_translations):
    db_translations.execute(
        """
        UPDATE languages
        SET language_code = 'eng'
        WHERE language_code = 'en';
        """
    )

    result = db_translations.execute(
        """
        SELECT
            source_term,
            source_language_code,
            target_term,
            target_language_code
        FROM v_directional_translations;
        """
    ).fetchall()

    # Vier de-en => acht aktualisierte; de-fr unverändert bleiben
    expected = {
        ("Hund", "de", "dog", "eng"),
        ("dog", "eng", "Hund", "de"),
        ("Hund", "de", "hound", "eng"),
        ("hound", "eng", "Hund", "de"),
        ("Katze", "de", "cat", "eng"),
        ("cat", "eng", "Katze", "de"),
        ("Haus", "de", "house", "eng"),
        ("house", "eng", "Haus", "de"),
        ("Hund", "de", "chien", "fr"),
        ("chien", "fr", "Hund", "de")
    }

    assert len(result) == len(expected)
    assert set(result) == expected

# VDT16: Überprüft, ob eine geänderte Übersetzungsverbindung in beiden Richtungen aktualisiert wird.
def test_vdt16_update_translation(db_translations):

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

    # Beide neuen Richtungen und die korrekte Zuordnung überprüfen.
    result = db_translations.execute(
        """
        SELECT *
        FROM v_directional_translations
        WHERE (source_term = 'hound' AND target_term = 'Haus')
           OR (source_term = 'Haus' AND target_term = 'hound');
        """
    ).fetchall()

    expected = {
        (4, 3, "hound", 2, "en", 6, "Haus", 1, "de"),
        (4, 6, "Haus", 1, "de", 3, "hound", 2, "en")
    }

    assert len(result) == len(expected)
    assert set(result) == expected

    # Beide alten Richtungen dürfen nicht mehr vorhanden sein.
    result = db_translations.execute(
        """
        SELECT *
        FROM v_directional_translations
        WHERE (source_term = 'Haus' AND target_term = 'house')
           OR (source_term = 'house' AND target_term = 'Haus');
        """
    ).fetchall()

    assert result == []

    result = db_translations.execute(
        "SELECT COUNT(*) FROM v_directional_translations;"
    ).fetchone()[0]

    assert result == 10

# VDT17: Überprüft, ob nach dem Löschen einer Übersetzungsverbindung beide Richtungen aus der View verschwinden.
def test_vdt17_delete_translation(db_translations):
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
        SELECT source_term, target_term
        FROM v_directional_translations;
        """
    ).fetchall()

    expected = {
        ("Hund", "hound"),
        ("hound", "Hund"),
        ("Katze", "cat"),
        ("cat", "Katze"),
        ("Haus", "house"),
        ("house", "Haus"),
        ("Hund", "chien"),
        ("chien", "Hund")
    }

    assert len(result) == len(expected)
    assert set(result) == expected

# VDT18: Überprüft, ob direktes Einfügen in die View verhindert wird.
def test_vdt18_insert_into_view(db_translations):
    with pytest.raises(
        sqlite3.OperationalError,
        match="cannot modify v_directional_translations because it is a view"
    ):
        db_translations.execute(
            """
            INSERT INTO v_directional_translations (
                source_term_id, target_term_id
            )
            SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
            FROM terms AS t1, terms AS t2
            WHERE t1.term = 'Katze' AND t2.term = 'house';
            """
        )

# VDT19: Überprüft, ob direktes Ändern der View verhindert wird.
def test_vdt19_update_view(db_translations):
    with pytest.raises(
        sqlite3.OperationalError,
        match="cannot modify v_directional_translations because it is a view"
    ):
        db_translations.execute(
            """
            UPDATE v_directional_translations
            SET source_term = 'Hunde'
            WHERE source_term = 'Hund';
            """
        )

# VDT20: Überprüft, ob direktes Löschen aus der View verhindert wird.
def test_vdt20_delete_from_view(db_translations):
    with pytest.raises(
        sqlite3.OperationalError,
        match="cannot modify v_directional_translations because it is a view"
    ):
        db_translations.execute(
            """
            DELETE FROM v_directional_translations
            WHERE source_term = 'Hund' AND target_term = 'dog';
            """
        )

# VDT21: Überprüft, ob die gerichtete View nach dem Löschen sämtlicher Übersetzungsverbindungen leer ist.
def test_vdt21_empty_view(db_translations):
    db_translations.execute(
        "DELETE FROM translations;"
    )

    result = db_translations.execute(
        "SELECT * FROM v_directional_translations;"
    ).fetchall()

    assert result == []