# DS01: Überprüft, ob die Fremdschlüsselprüfung aktiviert ist.
def test_ds01_foreign_keys_enabled(db_empty):
    result = db_empty.execute("PRAGMA foreign_keys;").fetchone()

    # 1=aktiviert; 0=deaktiviert
    assert result[0] == 1

# DS02: Überprüft, ob alle benötigten Tabellen vorhanden sind.
def test_ds02_table_exists(db_empty):
    result = db_empty.execute("SELECT name FROM sqlite_master WHERE type = 'table';").fetchall()

    expected = {
        ("languages",),("terms",),("translations",)
    }

    # Anzahl unabhängig von der Ergebnisreihenfolge prüfen.
    assert len(result) == len(expected)
    # Mengenvergleich unabhängig von der Ergebnisreihenfolge (ohne set() unterschieldich Datentypen [] und {})
    assert set(result) == expected

# DS03: Überprüft, ob der manuell definierte Index vorhanden ist.
def test_ds03_index_exists(db_empty):
    result = db_empty.execute("SELECT name FROM sqlite_master WHERE type = 'index';").fetchall()

    assert ("idx_translations_term_b",) in result

# DS04: Überprüft, ob alle benötigten Trigger vorhanden sind.
def test_ds04_view_exists(db_empty):
    result = db_empty.execute("SELECT name FROM sqlite_master WHERE type = 'view';").fetchall()

    expected = {
        ("v_translations",),("v_directional_translations",)
    }

    # Anzahl und Inhalt unabhängig von der Ergebnisreihenfolge prüfen.
    assert len(result) == len(expected)
    assert set(result) == expected

# DS05: Überprüft, ob beide benötigten Views vorhanden sind.
def test_ds05_trigger_exists(db_empty):
    result = db_empty.execute("SELECT name FROM sqlite_master WHERE type = 'trigger';").fetchall()

    expected = {
        ("trg_terms_language_update",),("trg_translations_language_insert",),("trg_translations_language_update",)
    }

    # Anzahl und Inhalt unabhängig von der Ergebnisreihenfolge prüfen.
    assert len(result) == len(expected)
    assert set(result) == expected

# DS06: Überprüft, ob db_empty eine Datenbank ohne Testdaten bereitstellt.
def test_ds06_tables_are_empty(db_empty):
    # fetchone() liefert ein Tupel (0,); [0] greift auf dessen ersten Wert zu.
    assert db_empty.execute("SELECT COUNT(*) FROM languages;").fetchone()[0] == 0
    assert db_empty.execute("SELECT COUNT(*) FROM terms;").fetchone()[0] == 0
    assert db_empty.execute("SELECT COUNT(*) FROM translations;").fetchone()[0] == 0

# DS07: Überprüft den erwarteten Datenbestand der Fixture db_languages.
def test_ds07_languages_fixture(db_languages):
    assert db_languages.execute("SELECT COUNT(*) FROM languages;").fetchone()[0] == 3
    assert db_languages.execute("SELECT COUNT(*) FROM terms;").fetchone()[0] == 0
    assert db_languages.execute("SELECT COUNT(*) FROM translations;").fetchone()[0] == 0

# DS08: Überprüft den erwarteten Datenbestand der Fixture db_terms. 
def test_ds08_terms_fixture(db_terms):
    assert db_terms.execute("SELECT COUNT(*) FROM languages;").fetchone()[0] == 3
    assert db_terms.execute("SELECT COUNT(*) FROM terms;").fetchone()[0] == 8
    assert db_terms.execute("SELECT COUNT(*) FROM translations;").fetchone()[0] == 0

# DS09: Überprüft den erwarteten Datenbestand der Fixture db_translations.
def test_ds09_translations_fixture(db_translations):
    assert db_translations.execute("SELECT COUNT(*) FROM languages;").fetchone()[0] == 3
    assert db_translations.execute("SELECT COUNT(*) FROM terms;").fetchone()[0] == 8
    assert db_translations.execute("SELECT COUNT(*) FROM translations;").fetchone()[0] == 5