import 'package:flutter/material.dart';

import '../models/note.dart';
import '../services/auth_service.dart';
import '../services/note_service.dart';
import '../theme/app_theme.dart';
import '../widgets/delete_confirmation_dialog.dart';
import '../widgets/note_card.dart';
import 'login_screen.dart';
import 'note_edit_screen.dart';

class NotesListScreen extends StatefulWidget {
  const NotesListScreen({super.key});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();

  List<Note> _notes = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadNotes();
    _searchController.addListener(() {
      setState(() => _query = _searchController.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final userId = AuthService.instance.currentUser!.id!;
      final notes = await NoteService.instance.getNotes(userId);
      if (!mounted) return;
      setState(() => _notes = notes);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Impossible de charger vos notes.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<Note> get _filteredNotes {
    if (_query.isEmpty) return _notes;
    return _notes
        .where((note) =>
            note.title.toLowerCase().contains(_query) ||
            note.content.toLowerCase().contains(_query))
        .toList();
  }

  Future<void> _openNote([Note? note]) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => NoteEditScreen(note: note)),
    );
    if (result == true) _loadNotes();
  }

  Future<void> _deleteNote(Note note) async {
    final confirmed = await showDeleteConfirmationDialog(
      context,
      note.title.isEmpty ? 'Sans titre' : note.title,
    );
    if (!confirmed) return;

    try {
      await NoteService.instance.deleteNote(note.id!);
      if (!mounted) return;
      setState(() => _notes.removeWhere((n) => n.id == note.id));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Note supprimée.')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La suppression a échoué. Veuillez réessayer.')),
      );
    }
  }

  void _logout() {
    AuthService.instance.logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _showAccountMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (context) {
        final user = AuthService.instance.currentUser;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.stackLg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user?.fullName ?? '', style: AppTextStyles.headlineMd),
                const SizedBox(height: AppSpacing.stackSm),
                Text(user?.email ?? '', style: AppTextStyles.bodyMd),
                const SizedBox(height: AppSpacing.stackLg),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.logout, color: AppColors.error),
                  title: Text(
                    'Déconnexion',
                    style: AppTextStyles.labelLg.copyWith(color: AppColors.error),
                  ),
                  onTap: () {
                    Navigator.of(context).pop();
                    _logout();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Mes Notes'),
        actions: [
          IconButton(
            onPressed: _showAccountMenu,
            icon: const Icon(Icons.account_circle),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginHorizontal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.stackMd),
              TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                decoration: const InputDecoration(
                  hintText: 'Rechercher des notes...',
                  prefixIcon: Icon(Icons.search, size: 20, color: AppColors.secondary),
                ),
              ),
              const SizedBox(height: AppSpacing.stackMd),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openNote(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_errorMessage!, style: AppTextStyles.bodyMd),
            const SizedBox(height: AppSpacing.stackMd),
            OutlinedButton(onPressed: _loadNotes, child: const Text('Réessayer')),
          ],
        ),
      );
    }

    final notes = _filteredNotes;
    if (notes.isEmpty) {
      return Center(
        child: Text(
          _query.isEmpty
              ? "Vous n'avez pas encore de note.\nAppuyez sur + pour en créer une."
              : 'Aucune note ne correspond à votre recherche.',
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMd,
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadNotes,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: notes.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.stackMd),
        itemBuilder: (context, index) {
          final note = notes[index];
          return NoteCard(
            note: note,
            onTap: () => _openNote(note),
            onDelete: () => _deleteNote(note),
          );
        },
      ),
    );
  }
}
