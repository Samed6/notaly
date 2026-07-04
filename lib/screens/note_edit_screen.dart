import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../models/note.dart';
import '../services/auth_service.dart';
import '../services/note_service.dart';
import '../theme/app_theme.dart';
import '../widgets/markdown_text_controller.dart';

class NoteEditScreen extends StatefulWidget {
  final Note? note;

  const NoteEditScreen({super.key, this.note});

  bool get isNew => note == null;

  @override
  State<NoteEditScreen> createState() => _NoteEditScreenState();
}

class _NoteEditScreenState extends State<NoteEditScreen> {
  late final TextEditingController _titleController;
  late final MarkdownTextEditingController _contentController;
  String? _attachmentPath;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController = MarkdownTextEditingController(text: widget.note?.content ?? '');
    _attachmentPath = widget.note?.attachmentPath;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  bool get _hasChanges {
    if (widget.isNew) {
      return _titleController.text.trim().isNotEmpty ||
          _contentController.text.trim().isNotEmpty ||
          _attachmentPath != null;
    }
    return _titleController.text != widget.note!.title ||
        _contentController.text != widget.note!.content ||
        _attachmentPath != widget.note!.attachmentPath;
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    if (title.isEmpty && content.isEmpty && _attachmentPath == null) {
      Navigator.of(context).pop(false);
      return;
    }

    setState(() => _isSaving = true);
    try {
      final userId = AuthService.instance.currentUser!.id!;
      final now = DateTime.now();

      if (widget.isNew) {
        await NoteService.instance.createNote(Note(
          userId: userId,
          title: title.isEmpty ? 'Sans titre' : title,
          content: content,
          attachmentPath: _attachmentPath,
          createdAt: now,
          updatedAt: now,
        ));
      } else {
        await NoteService.instance.updateNote(widget.note!.copyWith(
          title: title.isEmpty ? 'Sans titre' : title,
          content: content,
          attachmentPath: _attachmentPath,
          updatedAt: now,
        ));
      }

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("L'enregistrement a échoué. Veuillez réessayer.")),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _cancel() async {
    if (!_hasChanges) {
      Navigator.of(context).pop(false);
      return;
    }
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Abandonner les modifications ?'),
        content: const Text('Vos modifications non enregistrées seront perdues.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Continuer la modification'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Abandonner'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) Navigator.of(context).pop(false);
  }

  void _wrapSelection(String prefix, String suffix) {
    final selection = _contentController.selection;
    final text = _contentController.text;
    final start = selection.start < 0 ? text.length : selection.start;
    final end = selection.end < 0 ? text.length : selection.end;
    final selected = text.substring(start, end);
    final replacement = selected.isEmpty ? '$prefix$suffix' : '$prefix$selected$suffix';
    final newText = text.replaceRange(start, end, replacement);
    final newCursor = selected.isEmpty ? start + prefix.length : start + replacement.length;
    _contentController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newCursor),
    );
  }

  void _insertChecklistItem() {
    final text = _contentController.text;
    final selection = _contentController.selection;
    final cursor = selection.start < 0 ? text.length : selection.start;
    const item = '☐ ';
    final needsNewline = cursor > 0 && text[cursor - 1] != '\n';
    final insertion = (needsNewline ? '\n' : '') + item;
    final newText = text.replaceRange(cursor, cursor, insertion);
    _contentController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: cursor + insertion.length),
    );
  }

  Future<void> _pickAttachment() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choisir depuis la galerie'),
                onTap: () => Navigator.of(context).pop(ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Prendre une photo'),
                onTap: () => Navigator.of(context).pop(ImageSource.camera),
              ),
              if (_attachmentPath != null)
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: AppColors.error),
                  title: const Text(
                    "Retirer la pièce jointe",
                    style: TextStyle(color: AppColors.error),
                  ),
                  onTap: () {
                    setState(() => _attachmentPath = null);
                    Navigator.of(context).pop();
                  },
                ),
            ],
          ),
        );
      },
    );

    if (source == null) return;

    try {
      final picked = await ImagePicker().pickImage(source: source, imageQuality: 85);
      if (picked == null || !mounted) return;
      setState(() => _attachmentPath = picked.path);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Impossible d'ajouter la pièce jointe. Veuillez réessayer.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lastEdited = widget.note != null
        ? DateFormat('HH:mm').format(widget.note!.updatedAt)
        : null;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _cancel();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text('Modifier la note'),
          leading: IconButton(
            onPressed: _cancel,
            icon: const Icon(Icons.close),
          ),
          actions: [
            TextButton(
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      'Enregistrer',
                      style: AppTextStyles.labelLg.copyWith(color: AppColors.primary),
                    ),
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.marginHorizontal,
              vertical: AppSpacing.stackLg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _titleController,
                  style: AppTextStyles.headlineLgMobile,
                  decoration: const InputDecoration(
                    hintText: 'Titre',
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const Divider(color: AppColors.outlineVariant, height: AppSpacing.stackLg),
                if (_attachmentPath != null) ...[
                  Stack(
                    alignment: Alignment.topRight,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        child: Image.file(
                          File(_attachmentPath!),
                          width: double.infinity,
                          height: 160,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            height: 160,
                            color: AppColors.surfaceContainer,
                            alignment: Alignment.center,
                            child: const Icon(Icons.broken_image_outlined),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.stackSm),
                        child: CircleAvatar(
                          radius: 14,
                          backgroundColor: AppColors.inverseSurface.withValues(alpha: 0.7),
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.close, size: 16, color: Colors.white),
                            onPressed: () => setState(() => _attachmentPath = null),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.stackMd),
                ],
                Expanded(
                  child: TextField(
                    controller: _contentController,
                    style: AppTextStyles.bodyLg,
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                    decoration: const InputDecoration(
                      hintText: 'Commencez à écrire...',
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                const Divider(color: AppColors.outlineVariant, height: 1),
                const SizedBox(height: AppSpacing.stackSm),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'Gras',
                          onPressed: () => _wrapSelection('**', '**'),
                          icon: const Icon(Icons.format_bold),
                          color: AppColors.secondary,
                        ),
                        IconButton(
                          tooltip: 'Italique',
                          onPressed: () => _wrapSelection('*', '*'),
                          icon: const Icon(Icons.format_italic),
                          color: AppColors.secondary,
                        ),
                        IconButton(
                          tooltip: 'Checklist',
                          onPressed: _insertChecklistItem,
                          icon: const Icon(Icons.checklist),
                          color: AppColors.secondary,
                        ),
                        IconButton(
                          tooltip: 'Pièce jointe',
                          onPressed: _pickAttachment,
                          icon: Icon(
                            _attachmentPath != null ? Icons.attach_file : Icons.attach_file_outlined,
                          ),
                          color: _attachmentPath != null ? AppColors.primary : AppColors.secondary,
                        ),
                      ],
                    ),
                    if (lastEdited != null)
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.stackSm),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            'Dernière modification à $lastEdited',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelSm,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
