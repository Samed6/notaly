import '../database/database_helper.dart';
import '../models/note.dart';

class NoteService {
  NoteService._internal();
  static final NoteService instance = NoteService._internal();

  Future<List<Note>> getNotes(int userId) async {
    final db = await DatabaseHelper.instance.database;
    final rows = await db.query(
      'notes',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'updated_at DESC',
    );
    return rows.map(Note.fromMap).toList();
  }

  Future<Note> createNote(Note note) async {
    final db = await DatabaseHelper.instance.database;
    final id = await db.insert('notes', note.toMap());
    return note.copyWith(id: id);
  }

  Future<void> updateNote(Note note) async {
    final db = await DatabaseHelper.instance.database;
    await db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  Future<void> deleteNote(int id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}
