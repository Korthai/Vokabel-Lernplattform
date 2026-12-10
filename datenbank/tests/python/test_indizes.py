# IT01: Überprüft die Existenz und Eindeutigkeit der Indizes der Tabelle translations.
def test_it01_indexes_exist(db_translations):
    result = db_translations.execute(
        "PRAGMA index_list('translations');"
    ).fetchall()

    # Aufbau: (Indexname, UNIQUE-Eigenschaft, Ursprung); UNIQUE: 1 = eindeutig, 0 = nicht eindeutig; Ursprung: u = UNIQUE-Constraint, c = CREATE INDEX
    expected = {
        ("sqlite_autoindex_translations_1", 1, "u"),
        ("idx_translations_term_b", 0, "c")
    }

    actual = {
        (row[1], row[2], row[3])
        for row in result
    }   #abgekürzte for-Schleife; hier kommt es darauf an, dass genau diese Elemente vorhanden sind und keine weiteren

    assert len(result) == len(expected)
    assert actual == expected

# IT02: Überprüft, ob der manuelle Index ausschließlich das Attribut term_b_id enthält.
def test_it02_index_columns(db_translations):
    result = db_translations.execute(
        "PRAGMA index_info('idx_translations_term_b');"
    ).fetchall()

    columns = [row[2] for row in result]    #hier wird nicht nur der Inhalt, sondern auch die Reihenfolge festgehalten

    assert columns == ["term_b_id"]

# IT03: Überprüft, ob SQLite den manuellen Index bei einer Abfrage anhand von term_b_id verwendet.
def test_it03_index_usage(db_translations):
    result = db_translations.execute(
        """
        EXPLAIN QUERY PLAN
        SELECT *
        FROM translations
        WHERE term_b_id = (
            SELECT id
            FROM terms
            WHERE term = 'dog'
        );
        """
    ).fetchall()

    # row[3] enthält die Beschreibung des jeweiligen Abfrageschritts; any() liefert True: mind. ein Abfrageschritt alle drei Bed. gleichzeitig erfüllt.
    assert any(
        "SEARCH translations" in row[3]
        and "idx_translations_term_b" in row[3]
        and "term_b_id=?" in row[3]
        for row in result
    )

# IT04: Überprüft, ob mehrere Übersetzungsverbindungen mit derselben term_b_id gespeichert werden können.
def test_it04_insert_with_existing_term_b_id(db_translations):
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
        SELECT t1.term AS term_a, t2.term AS term_b
        FROM translations AS tr
        JOIN terms AS t1 ON tr.term_a_id = t1.id
        JOIN terms AS t2 ON tr.term_b_id = t2.id
        WHERE tr.term_b_id = (
            SELECT id FROM terms WHERE term = 'house'
        );
        """
    ).fetchall()

    expected = {
        ("Haus", "house"),
        ("Katze", "house")
    }

    assert len(result) == len(expected)
    assert set(result) == expected


# IT05: Überprüft, ob nach dem Löschen einer Verbindung andere Verbindungen mit derselben term_b_id erhalten bleiben.
def test_it05_delete_with_shared_term_b_id(db_translations):

    # Testvorbereitung: Zweite Verbindung mit house als term_b_id einfügen.
    db_translations.execute(
        """
        INSERT INTO translations (term_a_id, term_b_id)
        SELECT MIN(t1.id, t2.id), MAX(t1.id, t2.id)
        FROM terms AS t1, terms AS t2
        WHERE t1.term = 'Katze' AND t2.term = 'house';
        """
    )

    # Sicherstellen, dass vor der Löschung beide Verbindungen existieren.
    result = db_translations.execute(
        """
        SELECT t1.term AS term_a, t2.term AS term_b
        FROM translations AS tr
        JOIN terms AS t1 ON tr.term_a_id = t1.id
        JOIN terms AS t2 ON tr.term_b_id = t2.id
        WHERE tr.term_b_id = (
            SELECT id FROM terms WHERE term = 'house'
        );
        """
    ).fetchall()

    expected = {
        ("Haus", "house"),
        ("Katze", "house")
    }

    assert len(result) == len(expected)
    assert set(result) == expected

    # Vorbereitete Verbindung wieder löschen.
    db_translations.execute(
        """
        DELETE FROM translations
        WHERE term_a_id = (
            SELECT id FROM terms WHERE term = 'Katze'
        )
        AND term_b_id = (
            SELECT id FROM terms WHERE term = 'house'
        );
        """
    )

    result = db_translations.execute(
        """
        SELECT t1.term AS term_a, t2.term AS term_b
        FROM translations AS tr
        JOIN terms AS t1 ON tr.term_a_id = t1.id
        JOIN terms AS t2 ON tr.term_b_id = t2.id
        WHERE tr.term_b_id = (
            SELECT id FROM terms WHERE term = 'house'
        );
        """
    ).fetchall()

    assert result == [("Haus", "house")]

    result = db_translations.execute(
        "SELECT COUNT(*) FROM translations;"
    ).fetchone()[0]

    assert result == 5