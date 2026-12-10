import sqlite3
import pytest

# TrT01: Überprüft alle zentralen Übersetzungstestdaten einschließlich Übersetzungs-IDs, Begriffs-IDs, Begriffstexten und Sprach-IDs.
def test_trt01_get_translations(db_translations):
    result = db_translations.execute(
        """
        SELECT
            tr.id AS translation_id,
            t1.id AS term_a_id,
            t1.term AS term_a,
            t2.id AS term_b_id,
            t2.term AS term_b,
            t1.language_id AS language_a_id,
            t2.language_id AS language_b_id
        FROM translations AS tr
        JOIN terms AS t1 ON tr.term_a_id = t1.id
        JOIN terms AS t2 ON tr.term_b_id = t2.id;
        """
    ).fetchall()

    expected = {
        (1, 1, "Hund", 2, "dog", 1, 2),
        (2, 1, "Hund", 3, "hound", 1, 2),
        (3, 4, "Katze", 5, "cat", 1, 2),
        (4, 6, "Haus", 7, "house", 1, 2),
        (5, 1, "Hund", 8, "chien", 1, 3)
    }

    # Anzahl prüfen, da set() doppelte Ergebniszeilen entfernt.
    assert len(result) == len(expected)
    assert set(result) == expected

# TrT02: Überprüft alle Übersetzungsverbindungen von Hund.
def test_trt02_get_translations_for_hund(db_translations):
    result = db_translations.execute(
        """
        SELECT t1.term AS term_a, t2.term AS term_b
        FROM translations AS tr
        JOIN terms AS t1 ON tr.term_a_id = t1.id
        JOIN terms AS t2 ON tr.term_b_id = t2.id
        WHERE t1.term = 'Hund' OR t2.term = 'Hund';
        """
    ).fetchall()

    expected = {
        ("Hund", "dog"),
        ("Hund", "hound"),
        ("Hund", "chien")
    }

    assert len(result) == len(expected)
    assert set(result) == expected

# TrT03: Überprüft den Abruf der Übersetzungsverbindung von dog.
def test_trt03_get_translations_for_dog(db_translations):
    result = db_translations.execute(
        """
        SELECT t1.term AS term_a, t2.term AS term_b
        FROM translations AS tr
        JOIN terms AS t1 ON tr.term_a_id = t1.id
        JOIN terms AS t2 ON tr.term_b_id = t2.id
        WHERE t1.term = 'dog' OR t2.term = 'dog';
        """
    ).fetchall()

    assert result == [("Hund", "dog")]

# TrT04: Überprüft, ob doppelte Übersetzungsverbindungen verhindert werden.
def test_trt04_duplicate_translation(db_translations):
    with pytest.raises(
        sqlite3.IntegrityError,
        match=r"UNIQUE constraint failed: translations\.term_a_id, translations\.term_b_id"
    ):
        db_translations.execute(
            """
            INSERT INTO translations (term_a_id, term_b_id)
            SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
            FROM terms AS t1, terms AS t2
            WHERE t1.term = 'Hund' AND t2.term = 'dog';
            """
        )

# TrT05: Überprüft, ob Verbindungen mit umgekehrter ID-Reihenfolge verhindert werden.
def test_trt05_reversed_term_ids(db_translations):
    with pytest.raises(
        sqlite3.IntegrityError,
        match="CHECK constraint failed"
    ):
        db_translations.execute(
            """
            INSERT INTO translations (term_a_id, term_b_id)
            SELECT MAX(t1.id, t2.id), MIN(t1.id, t2.id)
            FROM terms AS t1, terms AS t2
            WHERE t1.term = 'Hund' AND t2.term = 'dog';
            """
        )

# TrT06: Überprüft, ob Selbstverbindungen verhindert werden.
def test_trt06_self_translation(db_translations):
    with pytest.raises(
        sqlite3.IntegrityError,
        match="CHECK constraint failed"
    ):
        db_translations.execute(
            """
            INSERT INTO translations (term_a_id, term_b_id)
            SELECT t1.id, t2.id
            FROM terms AS t1, terms AS t2
            WHERE t1.term = 'Hund' AND t2.term = 'Hund';
            """
        )

# TrT07: Überprüft, ob eine nicht vorhandene term_a_id verhindert wird.
def test_trt07_invalid_term_a_id(db_translations):
    with pytest.raises(
        sqlite3.IntegrityError,
        match="FOREIGN KEY constraint failed"
    ):
        db_translations.execute(
            """
            INSERT INTO translations (term_a_id, term_b_id)
            SELECT MIN(id) - 1, MIN(id)
            FROM terms;
            """
        )

# TrT08: Überprüft, ob eine nicht vorhandene term_b_id verhindert wird.
def test_trt08_invalid_term_b_id(db_translations):
    with pytest.raises(
        sqlite3.IntegrityError,
        match="FOREIGN KEY constraint failed"
    ):
        db_translations.execute(
            """
            INSERT INTO translations (term_a_id, term_b_id)
            SELECT MIN(id), MAX(id) + 1
            FROM terms;
            """
        )

# TrT09: Überprüft, ob NULL als term_a_id verhindert wird.
def test_trt09_null_term_a_id(db_translations):
    with pytest.raises(
        sqlite3.IntegrityError,
        match=r"NOT NULL constraint failed: translations\.term_a_id"
    ):
        db_translations.execute(
            """
            INSERT INTO translations (term_a_id, term_b_id)
            SELECT NULL, MIN(id)
            FROM terms;
            """
        )

# TrT10: Überprüft, ob NULL als term_b_id verhindert wird.
def test_trt10_null_term_b_id(db_translations):
    with pytest.raises(
        sqlite3.IntegrityError,
        match=r"NOT NULL constraint failed: translations\.term_b_id"
    ):
        db_translations.execute(
            """
            INSERT INTO translations (term_a_id, term_b_id)
            SELECT MIN(id), NULL
            FROM terms;
            """
        )

# TrT11: Überprüft, ob doppelte Übersetzungs-IDs verhindert werden.
def test_trt11_duplicate_translation_id(db_translations):
    with pytest.raises(
        sqlite3.IntegrityError,
        match=r"UNIQUE constraint failed: translations\.id"
    ):
        db_translations.execute(
            """
            INSERT INTO translations (id, term_a_id, term_b_id)
            SELECT
                (SELECT MIN(id) FROM translations),
                MIN(t1.id, t2.id),
                MAX(t1.id, t2.id)
            FROM terms AS t1, terms AS t2
            WHERE t1.term = 'Katze' AND t2.term = 'house';
            """
        )

# TrT12: Überprüft die Anzahl der Übersetzungsverbindungen und die Eindeutigkeit ihrer automatisch vergebenen IDs.
def test_trt12_unique_translation_ids(db_translations):
    result = db_translations.execute(
        """
        SELECT
            COUNT(*) AS number_of_translations,
            COUNT(DISTINCT id) AS unique_ids
        FROM translations;
        """
    ).fetchone()

    assert result == (5, 5)

# TrT13: Überprüft, ob eine bestehende Übersetzungsverbindung erfolgreich geändert werden kann.
def test_trt13_update_translation(db_translations):

    # Haus - house zu hound - Haus ändern; MIN und MAX gewährleisten die korrekte ID-Reihenfolge.
    db_translations.execute(
        """
        UPDATE translations
        SET term_a_id = MIN(
                (SELECT id FROM terms WHERE term = 'hound'),
                (SELECT id FROM terms WHERE term = 'Haus')
            ),
            term_b_id = MAX(
                (SELECT id FROM terms WHERE term = 'hound'),
                (SELECT id FROM terms WHERE term = 'Haus')
            )
        WHERE term_a_id = MIN(
                (SELECT id FROM terms WHERE term = 'Haus'),
                (SELECT id FROM terms WHERE term = 'house')
            )
        AND term_b_id = MAX(
                (SELECT id FROM terms WHERE term = 'Haus'),
                (SELECT id FROM terms WHERE term = 'house')
            );
        """
    )

    result = db_translations.execute(
        """
        SELECT t1.term AS term_a, t2.term AS term_b
        FROM translations AS tr
        JOIN terms AS t1 ON tr.term_a_id = t1.id
        JOIN terms AS t2 ON tr.term_b_id = t2.id
        WHERE t1.term = 'Haus' OR t2.term = 'Haus';
        """
    ).fetchall()

    assert result == [("hound", "Haus")]

    # Die Gesamtanzahl der Verbindungen muss unverändert bleiben.
    result = db_translations.execute(
        "SELECT COUNT(*) FROM translations;"
    ).fetchone()[0]

    assert result == 5

# TrT14: Überprüft, ob die Änderung zu einer bereits vorhandenen Übersetzungsverbindung verhindert wird.
def test_trt14_update_to_duplicate_translation(db_translations):
    with pytest.raises(
        sqlite3.IntegrityError,
        match=r"UNIQUE constraint failed: translations\.term_a_id, translations\.term_b_id"
    ):
        db_translations.execute(
            """
            UPDATE translations
            SET term_a_id = (
                    SELECT term_a_id FROM translations
                    WHERE id = (SELECT MIN(id) FROM translations)
                ),
                term_b_id = (
                    SELECT term_b_id FROM translations
                    WHERE id = (SELECT MIN(id) FROM translations)
                )
            WHERE id = (SELECT MAX(id) FROM translations);
            """
        )

# TrT15: Überprüft, ob die Änderung zu einer Selbstverbindung verhindert wird.
def test_trt15_update_to_self_translation(db_translations):
    with pytest.raises(
        sqlite3.IntegrityError,
        match="CHECK constraint failed"
    ):
        db_translations.execute(
            """
            UPDATE translations
            SET term_a_id = term_b_id
            WHERE id = (SELECT MAX(id) FROM translations);
            """
        )

# TrT16: Überprüft, ob die Änderung zu einer nicht vorhandenen Begriffs-ID verhindert wird.
def test_trt16_update_to_invalid_term_id(db_translations):
    with pytest.raises(
        sqlite3.IntegrityError,
        match="FOREIGN KEY constraint failed"
    ):
        db_translations.execute(
            """
            UPDATE translations
            SET term_b_id = (SELECT MAX(id) + 1 FROM terms)
            WHERE id = (SELECT MAX(id) FROM translations);
            """
        )

# TrT17: Überprüft, ob das Löschen eines verknüpften Begriffs an Position A verhindert wird.
def test_trt17_delete_referenced_term_a(db_translations):
    with pytest.raises(
        sqlite3.IntegrityError,
        match="FOREIGN KEY constraint failed"
    ):
        db_translations.execute(
            """
            DELETE FROM terms
            WHERE term = 'Hund';
            """
        )

# TrT18: Überprüft, ob das Löschen eines verknüpften Begriffs an Position B verhindert wird.
def test_trt18_delete_referenced_term_b(db_translations):
    with pytest.raises(
        sqlite3.IntegrityError,
        match="FOREIGN KEY constraint failed"
    ):
        db_translations.execute(
            """
            DELETE FROM terms
            WHERE term = 'dog';
            """
        )

# TrT19: Überprüft das erfolgreiche Löschen einer Übersetzungsverbindung.
def test_trt19_delete_translation(db_translations):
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
        SELECT tr.id, t1.term AS term_a, t2.term AS term_b
        FROM translations AS tr
        JOIN terms AS t1 ON tr.term_a_id = t1.id
        JOIN terms AS t2 ON tr.term_b_id = t2.id;
        """
    ).fetchall()

    expected = {
        (2, "Hund", "hound"),
        (3, "Katze", "cat"),
        (4, "Haus", "house"),
        (5, "Hund", "chien")
    }

    assert len(result) == len(expected)
    assert set(result) == expected

# TrT20: Überprüft, ob beide Begriffe nach dem Löschen ihrer Übersetzungsverbindung erhalten bleiben.
def test_trt20_terms_remain_after_translation_deletion(db_translations):

    # Testvorbereitung: Übersetzungsverbindung entfernen.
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
        SELECT term
        FROM terms
        WHERE term IN ('Hund', 'dog');
        """
    ).fetchall()

    expected = {
        ("Hund",),
        ("dog",)
    }

    assert len(result) == len(expected)
    assert set(result) == expected

    # Sicherstellen, dass die Verbindung tatsächlich entfernt wurde.
    result = db_translations.execute(
        "SELECT COUNT(*) FROM translations;"
    ).fetchone()[0]

    assert result == 4

# TrT21: Überprüft, ob andere Übersetzungsverbindungen eines Begriffs nach dem Löschen einer Verbindung erhalten bleiben.
def test_trt21_remaining_translations_after_deletion(db_translations):

    # Testvorbereitung: Verbindung Hund - dog entfernen.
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
        SELECT t1.term AS term_a, t2.term AS term_b
        FROM translations AS tr
        JOIN terms AS t1 ON tr.term_a_id = t1.id
        JOIN terms AS t2 ON tr.term_b_id = t2.id
        WHERE t1.term = 'Hund' OR t2.term = 'Hund';
        """
    ).fetchall()

    expected = {
        ("Hund", "hound"),
        ("Hund", "chien")
    }

    assert len(result) == len(expected)
    assert set(result) == expected

# TrT22: Überprüft, ob ein Begriff nach dem Entfernen seiner letzten Übersetzungsverbindung gelöscht werden kann.
def test_trt22_delete_unreferenced_term(db_translations):

    # Letzte Übersetzungsverbindung von dog entfernen.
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

    # Nicht mehr verknüpften Begriff löschen.
    db_translations.execute(
        """
        DELETE FROM terms
        WHERE term = 'dog';
        """
    )

    result = db_translations.execute(
        """
        SELECT *
        FROM terms
        WHERE term = 'dog';
        """
    ).fetchone()

    assert result is None

    # Anzahl der verbleibenden Begriffe und Verbindungen überprüfen.
    result = db_translations.execute(
        """
        SELECT
            (SELECT COUNT(*) FROM terms),
            (SELECT COUNT(*) FROM translations);
        """
    ).fetchone()

    assert result == (7, 4)

# TrT23: Überprüft, ob der Datenbestand frei von gleichsprachigen Übersetzungsverbindungen ist.
def test_trt23_no_same_language_translations(db_translations):
    result = db_translations.execute(
        """
        SELECT
            tr.id AS translation_id,
            t1.id AS term_a_id,
            t1.term AS term_a,
            t2.id AS term_b_id,
            t2.term AS term_b,
            t1.language_id AS language_a_id,
            t2.language_id AS language_b_id
        FROM translations AS tr
        JOIN terms AS t1 ON tr.term_a_id = t1.id
        JOIN terms AS t2 ON tr.term_b_id = t2.id
        WHERE t1.language_id = t2.language_id;
        """
    ).fetchall()

    assert result == []