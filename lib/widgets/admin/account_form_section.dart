import 'package:flutter/material.dart';

import '../agent/field_decoration.dart';

// Widget : un bloc "compte" du formulaire (titre, e-mail et mot de passe).
// On l'utilise une fois (compte personnel) ou deux fois (compte responsable
// + compte personnel) selon le rôle.
class AccountFormSection extends StatelessWidget {
  final String title; // ex : "Compte personnel"
  final String hint; // ex : "Accès à l'espace de soumission des demandes"
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final String? Function(String?) emailValidator;

  const AccountFormSection({
    super.key,
    required this.title,
    required this.hint,
    required this.emailController,
    required this.passwordController,
    required this.emailValidator,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            hint,
            style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: fieldDecoration(label: 'E-mail *', hint: 'nom@onee.ma'),
            validator: emailValidator,
          ),
          const SizedBox(height: 12),
          _PasswordField(controller: passwordController),
        ],
      ),
    );
  }
}

// Champ "mot de passe" avec l'œil pour afficher / cacher.
// Le "_" devant le nom = privé : utilisé seulement dans ce fichier.
class _PasswordField extends StatefulWidget {
  final TextEditingController controller;

  const _PasswordField({required this.controller});

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _hidden = true; // true = les caractères sont cachés

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _hidden,
      decoration: fieldDecoration(
        label: 'Mot de passe *',
        hint: '••••••••',
        suffixIcon: IconButton(
          tooltip: _hidden ? 'Afficher' : 'Masquer',
          icon: Icon(_hidden
              ? Icons.visibility_outlined
              : Icons.visibility_off_outlined),
          onPressed: () => setState(() => _hidden = !_hidden),
        ),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return 'Saisissez un mot de passe';
        if (v.length < 6) return '6 caractères minimum';
        return null;
      },
    );
  }
}