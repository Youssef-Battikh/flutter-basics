import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// The login database (SQLite): one table, `users`.
///
/// | column        | type             |
/// |---------------|------------------|
/// | username      | TEXT PRIMARY KEY |
/// | password_hash | TEXT (bcrypt)    |
///
/// The password itself is never stored.
class AuthDatabase {
  AuthDatabase._();

  static final AuthDatabase instance = AuthDatabase._();

  Future<Database>? _database;

  /// Opened on first use, then reused.
  Future<Database> _open() => _database ??= _create();

  Future<Database> _create() async {
    return openDatabase(
      p.join(await getDatabasesPath(), 'auth.db'),
      version: 1,
      onCreate: (db, version) => db.execute(
        'CREATE TABLE users ('
        'username TEXT PRIMARY KEY NOT NULL, '
        'password_hash TEXT NOT NULL)',
      ),
    );
  }

  Future<bool> hasUsers() async {
    final db = await _open();
    final rows = await db.query('users', columns: ['username'], limit: 1);
    return rows.isNotEmpty;
  }

  /// The stored hash of [username], or null if there is no such user.
  Future<String?> passwordHash(String username) async {
    final db = await _open();
    final rows = await db.query(
      'users',
      columns: ['password_hash'],
      where: 'username = ?',
      whereArgs: [username],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['password_hash'] as String;
  }

  /// Fails if [username] is already taken (primary key).
  Future<void> insertUser(String username, String passwordHash) async {
    final db = await _open();
    await db.insert('users', {
      'username': username,
      'password_hash': passwordHash,
    });
  }
}