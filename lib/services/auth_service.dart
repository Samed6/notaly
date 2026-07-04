import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../models/app_user.dart';

class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => message;
}

class AuthService {
  AuthService._internal();
  static final AuthService instance = AuthService._internal();

  AppUser? _currentUser;
  AppUser? get currentUser => _currentUser;

  String _hash(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  Future<AppUser> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final db = await DatabaseHelper.instance.database;
    try {
      final id = await db.insert(
        'users',
        AppUser(
          fullName: fullName,
          email: email.trim().toLowerCase(),
          passwordHash: _hash(password),
        ).toMap(),
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
      final user = AppUser(
        id: id,
        fullName: fullName,
        email: email.trim().toLowerCase(),
        passwordHash: _hash(password),
      );
      _currentUser = user;
      return user;
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw AuthException('Un compte existe déjà avec cet e-mail.');
      }
      throw AuthException('Impossible de créer le compte. Veuillez réessayer.');
    }
  }

  Future<AppUser> login({
    required String usernameOrEmail,
    required String password,
  }) async {
    final db = await DatabaseHelper.instance.database;
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [usernameOrEmail.trim().toLowerCase()],
      limit: 1,
    );

    if (rows.isEmpty || rows.first['password_hash'] != _hash(password)) {
      throw AuthException(
        "Nom d'utilisateur ou mot de passe invalide. Veuillez réessayer.",
      );
    }

    final user = AppUser.fromMap(rows.first);
    _currentUser = user;
    return user;
  }

  void logout() {
    _currentUser = null;
  }

  Future<void> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final db = await DatabaseHelper.instance.database;
    final normalizedEmail = email.trim().toLowerCase();
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalizedEmail],
      limit: 1,
    );

    if (rows.isEmpty) {
      throw AuthException("Aucun compte n'est associé à cette adresse e-mail.");
    }

    await db.update(
      'users',
      {'password_hash': _hash(newPassword)},
      where: 'email = ?',
      whereArgs: [normalizedEmail],
    );
  }
}
