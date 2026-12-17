
import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../widgets/agent/app_logo.dart';
import '../../widgets/agent/field_decoration.dart';
import '../../navigation/auth_redirect.dart';

// Page de connexion : première page de l'application.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _hidePassword = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Connexion de l'utilisateur.
  Future<void> _login() async {
    // 1. Vérifier les champs du formulaire.
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // 2. Appeler AuthService pour vérifier les identifiants.
      final user = await AuthService.login(
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (!mounted) return;

      // 3. Vérifier si la connexion a réussi.
      if (user != null) {
        // 4. Rediriger selon le rôle et le type de compte.
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => AuthRedirect.getHome(user),
          ),
        );
      } else {
        setState(() {
          _loading = false;
          _error = 'E-mail ou mot de passe incorrect.';
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = 'Une erreur est survenue. Réessayez.';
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

                  Text(
                    'ONEE - Branche Eau',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      color: colors.onSurface,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    'Espace de soumission des demandes',
                    style: TextStyle(
                      fontSize: 13,
                      color: colors.onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 28),

                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Champ E-mail.
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: fieldDecoration(
                            label: 'E-mail',
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Saisissez votre e-mail';
                            }

                            if (!v.contains('@')) {
                              return 'E-mail invalide';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 12),

                        // Champ Mot de passe.
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _hidePassword,
                          onFieldSubmitted: (_) => _login(),
                          decoration: fieldDecoration(
                            label: 'Mot de passe',
                            suffixIcon: IconButton(
                              tooltip: _hidePassword
                                  ? 'Afficher'
                                  : 'Masquer',
                              icon: Icon(
                                _hidePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () {
                                setState(() {
                                  _hidePassword = !_hidePassword;
                                });
                              },
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Saisissez votre mot de passe';
                            }

                            return null;
                          },
                        ),

                        // Message d'erreur.
                        if (_error != null) ...[
                          const SizedBox(height: 12),

                          Text(
                            _error!,
                            style: TextStyle(
                              fontSize: 13,
                              color: colors.error,
                            ),
                          ),
                        ],

                        const SizedBox(height: 20),

                        // Bouton Connexion.
                        FilledButton(
                          onPressed: _loading ? null : _login,
                          child: Text(
                            _loading
                                ? 'Connexion...'
                                : 'Se connecter',
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Information sur les comptes de test.
                  Text(
                    'Comptes de test : mot de passe commun 123456',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: colors.onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    'Office National de l\'Électricité '
                    'et de l\'Eau Potable\nBranche Eau',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: colors.onSurfaceVariant,
                    ),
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
