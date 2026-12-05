import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../widgets/agent/app_logo.dart';
import '../../widgets/agent/field_decoration.dart';
import '../agent/main_screen.dart';

// Page de connexion : c'est la première page de l'application.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _hidePassword = true; // true = les caractères sont cachés
  bool _loading = false; // true pendant la connexion
  String? _error; // message d'erreur (null = pas d'erreur)

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    // 1. Vérifier que les champs sont remplis.
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    // 2. Demander au service de vérifier l'e-mail et le mot de passe.
    final ok = await AuthService.login(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) return; // la page a été fermée entre-temps

    // 3. Bon : on ouvre l'application. Mauvais : on affiche une erreur.
    if (ok) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
      );
    } else {
      setState(() {
        _loading = false;
        _error = 'E-mail ou mot de passe incorrect.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                children: [
                  const AppLogo(size: 96),
                  const SizedBox(height: 14),
                  Text('ONEE - Branche Eau',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          color: colors.onSurface)),
                  const SizedBox(height: 4),
                  Text('Espace de soumission des demandes',
                      style: TextStyle(
                          fontSize: 13, color: colors.onSurfaceVariant)),
                  const SizedBox(height: 28),

                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: fieldDecoration(label: 'E-mail'),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Saisissez votre e-mail';
                            }
                            if (!v.contains('@')) return 'E-mail invalide';
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _hidePassword,
                          // Entrée sur le clavier = se connecter.
                          onFieldSubmitted: (_) => _login(),
                          decoration: fieldDecoration(
                            label: 'Mot de passe',
                            // Œil pour montrer / cacher le mot de passe.
                            suffixIcon: IconButton(
                              tooltip: _hidePassword ? 'Afficher' : 'Masquer',
                              icon: Icon(_hidePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined),
                              onPressed: () => setState(
                                  () => _hidePassword = !_hidePassword),
                            ),
                          ),
                          validator: (v) => (v == null || v.isEmpty)
                              ? 'Saisissez votre mot de passe'
                              : null,
                        ),

                        // Message d'erreur (si la connexion a échoué).
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          Text(_error!,
                              style: TextStyle(
                                  fontSize: 13, color: colors.error)),
                        ],

                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: _loading ? null : _login,
                          child:
                              Text(_loading ? 'Connexion...' : 'Se connecter'),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  // Compte de test : à supprimer quand le back end sera branché.
                  Text(
                    'Compte de test : ${AuthService.demoEmail} / ${AuthService.demoPassword}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 11, color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Office National de l\'Électricité et de l\'Eau Potable\nBranche Eau',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 11, color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}