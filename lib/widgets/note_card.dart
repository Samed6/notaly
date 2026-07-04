import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/note.dart';
import '../theme/app_theme.dart';

/// Retire les marqueurs `**`/`*` pour l'aperçu en texte brut de la liste.
String _stripMarkdown(String text) {
  return text.replaceAllMapped(RegExp(r'\*\*([^*\n]+)\*\*|\*([^*\n]+)\*'), (match) {
    return match.group(1) ?? match.group(2) ?? '';
  });
}

class NoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat('d MMM y', 'fr_FR').format(note.updatedAt);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.dflt),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.gutter),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          border: Border.all(color: AppColors.outlineVariant),
          borderRadius: BorderRadius.circular(AppRadius.dflt),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (note.attachmentPath != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.dflt),
                child: Image.file(
                  File(note.attachmentPath!),
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 56,
                    height: 56,
                    color: AppColors.surfaceContainer,
                    child: const Icon(Icons.broken_image_outlined, color: AppColors.secondary),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.gutter),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          note.title.isEmpty ? 'Sans titre' : note.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.headlineMd,
                        ),
                      ),
                      IconButton(
                        onPressed: onDelete,
                        icon: const Icon(Icons.delete_outline, size: 20),
                        color: AppColors.secondary,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        splashRadius: 20,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.stackSm),
                  Text(
                    _stripMarkdown(note.content),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMd,
                  ),
                  const SizedBox(height: AppSpacing.stackSm),
                  Text(dateLabel, style: AppTextStyles.labelSm),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
