import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../../data/models/users/user_model.dart';
import '../../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _pinController = TextEditingController();

  String _selectedRole = 'eleveur';
  String _selectedGenre = 'homme';
  bool _isPinObscured = true;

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
    _usernameController.dispose();
    _phoneController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _submit(AuthProvider authProvider) async {
    if (_formKey.currentState!.validate()) {
      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);

      final newUser = UserModel(
        id: const Uuid().v4(),
        username: _usernameController.text.trim(),
        telephone: _phoneController.text.trim(),
        passwordHash: _pinController.text.trim(),
        role: _selectedRole,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final success = await authProvider.register(newUser);

      if (success) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_genre_${newUser.id}', _selectedGenre);
        messenger.showSnackBar(
          const SnackBar(
            content: Text("Compte créé avec succès ! Bienvenue."),
            backgroundColor: Color(0xFF17762B),
            duration: Duration(seconds: 3),
          ),
        );
        navigator.pushReplacementNamed('/home');
      }
    }
  }

  InputDecoration _pillInputDecoration({
    required String hintText,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        color: Colors.grey.shade600,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      counterText: "",
      prefixIcon: Padding(
        padding: const EdgeInsets.only(left: 16, right: 12),
        child: Icon(icon, color: const Color(0xFF157A2E), size: 24),
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: const BorderSide(color: Color(0xFF157A2E), width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: const BorderSide(color: Color(0xFFC62828), width: 1.4),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: const BorderSide(color: Color(0xFFC62828), width: 1.8),
      ),
    );
  }

  Widget _wrapWithCardShadow(Widget child) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.045),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9F4),
      body: Stack(
        children: [
          // ====================================================
          // 1. DÉCOR COLLINES VERTES EN BAS DE L'ÉCRAN
          // ====================================================
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: SizedBox(
                height: 92,
                child: CustomPaint(
                  painter: _RegisterBottomHillsPainter(),
                  child: const Stack(
                    children: [
                      Positioned(
                        left: 12,
                        bottom: 34,
                        child: Icon(
                          Icons.eco_rounded,
                          color: Color(0xFF2E8B34),
                          size: 32,
                        ),
                      ),
                      Positioned(
                        right: 12,
                        bottom: 30,
                        child: Icon(
                          Icons.eco_rounded,
                          color: Color(0xFF2E8B34),
                          size: 32,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ====================================================
          // 2. CONTENU PRINCIPAL DÉFILABLE
          // ====================================================
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 96),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ====================================================
                // EN-TÊTE ILLUSTRÉ COURBÉ + BOUTON RETOUR ROND
                // ====================================================
                SizedBox(
                  height: topPadding + 148,
                  child: Stack(
                    children: [
                      // Ruban vert courbé + photo vache & grange en haut à droite
                      Positioned(
                        top: 0,
                        right: 0,
                        left: 0,
                        height: topPadding + 146,
                        child: CustomPaint(
                          painter: _RegisterTopSweepPainter(),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        right: 0,
                        left: MediaQuery.of(context).size.width * 0.34,
                        height: topPadding + 138,
                        child: ClipPath(
                          clipper: _RegisterTopImageClipper(),
                          child: Image.asset(
                            'assets/images/type_bovins.jpg',
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                            errorBuilder: (_, _, _) => Container(
                              color: const Color(0xFFC8E6C9),
                            ),
                          ),
                        ),
                      ),

                      // Bouton retour rond vert pastel en haut à gauche
                      Positioned(
                        top: topPadding + 12,
                        left: 18,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(26),
                          onTap: () {
                            authProvider.clearError();
                            Navigator.pop(context);
                          },
                          child: Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFE7F3E4),
                              border: Border.all(
                                color: const Color(0xFFCDE4C8),
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.arrow_back_rounded,
                              color: Color(0xFF144D22),
                              size: 24,
                            ),
                          ),
                        ),
                      ),

                      // Titre "Créer un compte" + icône utilisateur vert + feuille
                      Positioned(
                        left: 18,
                        right: 18,
                        bottom: 4,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: 58,
                                  height: 58,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFFD5EED2), Color(0xFFEDF8EC)],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.person_add_alt_1_rounded,
                                    color: Color(0xFF136826),
                                    size: 32,
                                  ),
                                ),
                                const Positioned(
                                  left: -10,
                                  top: 8,
                                  child: Icon(
                                    Icons.eco_rounded,
                                    color: Color(0xFF3E9C38),
                                    size: 22,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 12),
                            const Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  "Créer un compte",
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF114B1E),
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Sous-titre + petite barre verte centrée
                const SizedBox(height: 4),
                const Text(
                  "Inscrivez-vous pour démarrer la collecte",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4B5C50),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Container(
                    width: 54,
                    height: 3.5,
                    decoration: BoxDecoration(
                      color: const Color(0xFF4CAF50),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // ====================================================
                // FORMULAIRE D'INSCRIPTION
                // ====================================================
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (authProvider.errorMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.red.shade200),
                            ),
                            child: Text(
                              authProvider.errorMessage!,
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],

                        // 1. Nom d'utilisateur / Nom complet
                        _wrapWithCardShadow(
                          TextFormField(
                            controller: _usernameController,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF143D1D),
                            ),
                            decoration: _pillInputDecoration(
                              hintText: "Nom d'utilisateur / Nom complet",
                              icon: Icons.person_rounded,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return "Veuillez entrer votre nom";
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(height: 12),

                        // 2. Numéro de Téléphone
                        _wrapWithCardShadow(
                          TextFormField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF143D1D),
                            ),
                            decoration: _pillInputDecoration(
                              hintText: "Numéro de Téléphone",
                              icon: Icons.phone_rounded,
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
                        ),
                        const SizedBox(height: 12),

                        // 3. Code PIN (6 chiffres)
                        _wrapWithCardShadow(
                          TextFormField(
                            controller: _pinController,
                            keyboardType: TextInputType.number,
                            obscureText: _isPinObscured,
                            maxLength: 6,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF143D1D),
                            ),
                            decoration: _pillInputDecoration(
                              hintText: "Code PIN (6 chiffres)",
                              icon: Icons.lock_rounded,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _isPinObscured
                                      ? Icons.visibility_rounded
                                      : Icons.visibility_off_rounded,
                                  color: Colors.grey.shade600,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isPinObscured = !_isPinObscured;
                                  });
                                },
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Veuillez choisir un code PIN";
                              }
                              if (value.length != 6) {
                                return "Le code PIN doit comporter exactement 6 chiffres";
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(height: 12),

                        // 4. Votre Rôle : Éleveur (rôle unique de l'application mobile)
                        _wrapWithCardShadow(
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(color: Colors.grey.shade200, width: 1),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.verified_user_rounded,
                                  color: Color(0xFF157A2E),
                                  size: 24,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        "Votre Rôle",
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                      const SizedBox(height: 1),
                                      const Text(
                                        "Éleveur",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFF143D1D),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: Color(0xFF157A2E),
                                  size: 22,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // 5. Cartes Homme / Femme avec coche verte en haut à droite
                        Row(
                          children: [
                            Expanded(
                              child: _buildGenreCard(
                                label: "Homme",
                                emoji: "👨🏾‍🌾",
                                value: 'homme',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildGenreCard(
                                label: "Femme",
                                emoji: "👩🏾‍🌾",
                                value: 'femme',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),

                        // 6. Gros bouton pilule vert brillant "S'inscrire"
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(32),
                              gradient: const LinearGradient(
                                colors: [Color(0xFF39A93B), Color(0xFF106A23)],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                              border: Border.all(
                                color: const Color(0xFF7AD259),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF126B24).withValues(alpha: 0.32),
                                  blurRadius: 12,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(32),
                                onTap: authProvider.isLoading
                                    ? null
                                    : () => _submit(authProvider),
                                child: SizedBox(
                                  height: 56,
                                  child: Center(
                                    child: authProvider.isLoading
                                        ? const SizedBox(
                                            height: 24,
                                            width: 24,
                                            child: CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 2.5,
                                            ),
                                          )
                                        : const Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.person_add_alt_1_rounded,
                                                color: Colors.white,
                                                size: 26,
                                              ),
                                              SizedBox(width: 10),
                                              Text(
                                                "S'inscrire",
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 19,
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                            ],
                                          ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),

                        // 7. Lien "Déjà un compte ? Se connecter" encadré de traits fins
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Divider(
                                color: Colors.grey.shade300,
                                endIndent: 10,
                              ),
                            ),
                            const Text(
                              "Déjà un compte ? ",
                              style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF4A5A4E),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                authProvider.clearError();
                                Navigator.pop(context);
                              },
                              child: const Text(
                                "Se connecter",
                                style: TextStyle(
                                  fontSize: 14.5,
                                  color: Color(0xFF157A2E),
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Divider(
                                color: Colors.grey.shade300,
                                indent: 10,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenreCard({
    required String label,
    required String emoji,
    required String value,
  }) {
    final bool isSelected = _selectedGenre == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedGenre = value),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: 66,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFE4F4E3) : Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isSelected ? const Color(0xFF177E2E) : Colors.grey.shade300,
                width: isSelected ? 1.8 : 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 32)),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: isSelected
                        ? const Color(0xFF124F20)
                        : const Color(0xFF2B3D30),
                  ),
                ),
              ],
            ),
          ),
          if (isSelected)
            Positioned(
              top: -6,
              right: 8,
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF177E2E),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RegisterTopSweepPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Ruban vert tendre sous la courbe
    final lightPaint = Paint()..color = const Color(0xFFB5E08A);
    final lightPath = Path()
      ..moveTo(size.width * 0.27, 0)
      ..quadraticBezierTo(
        size.width * 0.38,
        size.height * 0.62,
        size.width * 0.72,
        size.height * 0.76,
      )
      ..quadraticBezierTo(
        size.width * 0.90,
        size.height * 0.84,
        size.width,
        size.height,
      )
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(lightPath, lightPaint);

    // Bande verte foncée décorative
    final darkPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF4CAF50), Color(0xFF1B772E)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Offset.zero & size);

    final darkPath = Path()
      ..moveTo(size.width * 0.34, 0)
      ..quadraticBezierTo(
        size.width * 0.44,
        size.height * 0.56,
        size.width * 0.76,
        size.height * 0.70,
      )
      ..quadraticBezierTo(
        size.width * 0.92,
        size.height * 0.78,
        size.width,
        size.height * 0.95,
      )
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(darkPath, darkPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RegisterTopImageClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(size.width * 0.14, 0)
      ..quadraticBezierTo(
        size.width * 0.08,
        size.height * 0.56,
        size.width * 0.56,
        size.height * 0.68,
      )
      ..quadraticBezierTo(
        size.width * 0.85,
        size.height * 0.76,
        size.width,
        size.height * 0.94,
      )
      ..lineTo(size.width, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _RegisterBottomHillsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final backHill = Paint()..color = const Color(0xFFBFE491);
    final backPath = Path()
      ..moveTo(0, size.height * 0.48)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.24,
        size.width * 0.54,
        size.height * 0.44,
      )
      ..quadraticBezierTo(
        size.width * 0.80,
        size.height * 0.60,
        size.width,
        size.height * 0.28,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(backPath, backHill);

    final frontHill = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF79CC3E), Color(0xFF21822E)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Offset.zero & size);

    final frontPath = Path()
      ..moveTo(0, size.height * 0.44)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.30,
        size.width * 0.58,
        size.height * 0.66,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        size.height * 0.86,
        size.width,
        size.height * 0.50,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(frontPath, frontHill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
