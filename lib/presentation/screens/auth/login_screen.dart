import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _phoneController = TextEditingController();
  final _pinController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<AuthProvider>().clearError();
      }
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  void _onKeypadTap(String value) {
    if (_pinController.text.length < 6) {
      setState(() {
        _pinController.text += value;
      });
    }
  }

  void _onBackspaceTap() {
    if (_pinController.text.isNotEmpty) {
      setState(() {
        _pinController.text = _pinController.text.substring(0, _pinController.text.length - 1);
      });
    }
  }

  void _submit(AuthProvider authProvider) async {
    if (_formKey.currentState!.validate()) {
      if (_pinController.text.length != 6) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Veuillez entrer un code PIN complet à 6 chiffres."),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final navigator = Navigator.of(context);

      final success = await authProvider.login(
        _phoneController.text.trim(),
        _pinController.text.trim(),
      );

      if (success) {
        navigator.pushReplacementNamed('/home');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final currentPinLength = _pinController.text.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF9F8F3), // Fond sable très clair
      body: SafeArea(
        top: false, // Permet à l'image d'aller jusqu'en haut de l'écran
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Image Bannière d'en-tête (Toute la largeur en haut)
                Image.asset(
                  'assets/images/logo.png',
                  width: double.infinity,
                  fit: BoxFit.fitWidth,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 180,
                      color: const Color(0xFF2C4A2E),
                      child: const Center(
                        child: Icon(Icons.agriculture, size: 80, color: Colors.white),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 2. Titre et sous-titre de bienvenue
                      const Text(
                        "Bienvenue !",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2C4A2E),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Connectez-vous pour continuer",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      const SizedBox(height: 20),

                      // Affichage d'erreur
                      if (authProvider.errorMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: Text(
                            authProvider.errorMessage!,
                            style: const TextStyle(color: Colors.red, fontSize: 13),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // 3. Champ Numéro de Téléphone (Grand clavier numérique 0-9)
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.number, // Ouvre directement le clavier numérique 0-9
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: InputDecoration(
                          hintText: "Numéro de Téléphone",
                          prefixIcon: const Icon(Icons.phone_outlined, color: Color(0xFF2C4A2E)),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(vertical: 16),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Veuillez entrer votre numéro de téléphone";
                          }
                          if (value.trim().length < 9) {
                            return "Veuillez entrer un numéro valide (au moins 9 chiffres)";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // 4. Carte du Pavé Numérique Visuel pour le Code PIN
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            const Text(
                              "Entrez votre code PIN",
                              style: TextStyle(fontSize: 13, color: Colors.grey),
                            ),
                            const SizedBox(height: 8),

                            // Les 6 points indicateurs
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(6, (index) {
                                final isFilled = index < currentPinLength;
                                return Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 5),
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isFilled ? const Color(0xFF2C4A2E) : Colors.transparent,
                                    border: Border.all(
                                      color: isFilled ? const Color(0xFF2C4A2E) : Colors.grey.shade400,
                                      width: 1.5,
                                    ),
                                  ),
                                );
                              }),
                            ),
                            const SizedBox(height: 16),

                            // Grille des touches numériques (1 à 9)
                            _buildKeypadRow(["1", "2", "3"], ["", "ABC", "DEF"]),
                            const SizedBox(height: 10),
                            _buildKeypadRow(["4", "5", "6"], ["GHI", "JKL", "MNO"]),
                            const SizedBox(height: 10),
                            _buildKeypadRow(["7", "8", "9"], ["PQRS", "TUV", "WXYZ"]),
                            const SizedBox(height: 10),

                            // Dernière ligne (Empreinte / 0 / Effacer)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                InkWell(
                                  onTap: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text("Biométrie disponible prochainement")),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(30),
                                  child: Container(
                                    width: 58,
                                    height: 58,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.transparent,
                                    ),
                                    child: const Icon(Icons.center_focus_weak, color: Color(0xFF2C4A2E), size: 26),
                                  ),
                                ),
                                _buildKeyButton("0", ""),
                                InkWell(
                                  onTap: _onBackspaceTap,
                                  borderRadius: BorderRadius.circular(30),
                                  child: Container(
                                    width: 58,
                                    height: 58,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.transparent,
                                    ),
                                    child: const Icon(Icons.backspace_outlined, color: Color(0xFF2C4A2E), size: 24),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // 5. Bouton Se Connecter avec icône feuille
                      ElevatedButton.icon(
                        onPressed: authProvider.isLoading ? null : () => _submit(authProvider),
                        icon: const Icon(Icons.eco, color: Colors.white, size: 20),
                        label: authProvider.isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                "Se connecter",
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2C4A2E),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 2,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 6. Séparateur "ou" et lien d'inscription
                      Row(
                        children: [
                          Expanded(child: Divider(color: Colors.grey.shade300)),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12.0),
                            child: Text(
                              "ou",
                              style: TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                          ),
                          Expanded(child: Divider(color: Colors.grey.shade300)),
                        ],
                      ),
                      const SizedBox(height: 12),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Pas encore de compte ? "),
                          GestureDetector(
                            onTap: () {
                              authProvider.clearError();
                              Navigator.pushNamed(context, '/register');
                            },
                            child: const Row(
                              children: [
                                Text(
                                  "S'inscrire",
                                  style: TextStyle(
                                    color: Color(0xFF2C4A2E),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Icon(Icons.chevron_right, size: 18, color: Color(0xFF2C4A2E)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKeypadRow(List<String> digits, List<String> letters) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(3, (index) {
        return _buildKeyButton(digits[index], letters[index]);
      }),
    );
  }

  Widget _buildKeyButton(String digit, String subtext) {
    return InkWell(
      onTap: () => _onKeypadTap(digit),
      borderRadius: BorderRadius.circular(30),
      child: Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFF7F7F7),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              digit,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C4A2E),
              ),
            ),
            if (subtext.isNotEmpty)
              Text(
                subtext,
                style: const TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
          ],
        ),
      ),
    );
  }
}