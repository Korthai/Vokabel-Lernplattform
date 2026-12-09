import sqlite3
import pytest
from pathlib import Path

# Dateipfade ausgehend vom Speicherort der conftest.py bestimmen.
DATABASE_DIR = Path(__file__).resolve().parents[2] #Geht von dieser Datei nach oben zu /datenbank und speichert den Pfad in DATABASE_DIR
SQL_TEST_DIR = DATABASE_DIR / "tests" / "sql"       #Geht nach unten zu /tests/sql und speichert den Pfad in SQL_TEST_DIR

# Liest eine SQL-Datei ein und führt deren Anweisungen aus.
def execute_sql_file(connection, file_path):    #Funktion, die eine SQL-Datei ausführt
    sql = file_path.read_text(encoding="utf-8") #SQL-Datei wird gelesen, in Variable sql gespeichert; Inhalt als Text gelesen; Kodierung UTF-8 für orrekte Interpretation Sonderzeichen
    connection.executescript(sql)               #Ausführung des SQL-Skripts auf der Datenbankverbindung

# Erstellt für jeden Test eine unabhängige SQLite-Datenbank mit vollständiger Datenbankstruktur, aber ohne Testdaten.
@pytest.fixture
def db_empty():
    connection = sqlite3.connect(":memory:")

    try:
        # Fremdschlüsselprüfung für diese Verbindung aktivieren.
        connection.execute("PRAGMA foreign_keys = ON;")

        # Datenbankstruktur in der benötigten Reihenfolge erstellen.
        execute_sql_file(connection, DATABASE_DIR / "schema.sql")
        execute_sql_file(connection, DATABASE_DIR / "indizes.sql")
        execute_sql_file(connection, DATABASE_DIR / "trigger.sql")
        execute_sql_file(connection, DATABASE_DIR / "views.sql")

        # Datenbankverbindung dem Test oder einer weiteren Fixture bereitstellen.
        yield connection

    finally:
        # Verbindung auch bei fehlgeschlagenen Tests schließen
        connection.close()

# Erweitert die leere Testdatenbank um die Sprachtestdaten.
@pytest.fixture
def db_languages(db_empty):

    execute_sql_file(db_empty, SQL_TEST_DIR / "00a_languages_data.sql")

    return db_empty

# Erweitert die Testdatenbank mit Sprachen um die Terme.
@pytest.fixture
def db_terms(db_languages):

    execute_sql_file(db_languages, SQL_TEST_DIR / "00b_terms_data.sql")

    return db_languages

# Erweitert die Testdatenbank mit Sprachen und Termen um die Übersetzungen.
@pytest.fixture
def db_translations(db_terms):

    execute_sql_file(db_terms, SQL_TEST_DIR / "00c_translations_data.sql")

    return db_terms