import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';

Future<void> showForgotPasswordDialog(BuildContext context) async {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  var isSubmitting = false;

  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (dialogContext, setState) {
          Future<void> submit() async {
            if (!formKey.currentState!.validate()) return;
            setState(() => isSubmitting = true);
            try {
              await AuthService.instance.resetPassword(
                email: emailController.text,
                newPassword: passwordController.text,
              );
              if (!dialogContext.mounted) return;
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Mot de passe mis à jour. Vous pouvez vous connecter.')),
              );
            } on AuthException catch (e) {
              setState(() => isSubmitting = false);
              if (!dialogContext.mounted) return;
              ScaffoldMessenger.of(dialogContext).showSnackBar(
                SnackBar(content: Text(e.message)),
              );
            } catch (_) {
              setState(() => isSubmitting = false);
              if (!dialogContext.mounted) return;
              ScaffoldMessenger.of(dialogContext).showSnackBar(
                const SnackBar(content: Text('Une erreur est survenue. Veuillez réessayer.')),
              );
            }
          }

          return AlertDialog(
            backgroundColor: AppColors.surfaceContainerLowest,
            title: const Text('Réinitialiser le mot de passe'),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    "Indiquez l'adresse e-mail de votre compte et choisissez un nouveau mot de passe.",
                    style: AppTextStyles.bodyMd,
                  ),
                  const SizedBox(height: AppSpacing.stackMd),
                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Adresse e-mail'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return 'Ce champ est requis';
                      if (!value.contains('@')) return 'Adresse e-mail invalide';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.stackMd),
                  TextFormField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Nouveau mot de passe'),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Ce champ est requis';
                      if (value.length < 6) return '6 caractères minimum';
                      return null;
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSubmitting ? null : () => Navigator.of(dialogContext).pop(),
                child: const Text('Annuler'),
              ),
              FilledButton(
                onPressed: isSubmitting ? null : submit,
                style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                child: isSubmitting
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Valider'),
              ),
            ],
          );
        },
      );
    },
  );
}
