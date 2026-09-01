import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Repositories
import 'data/repositories/user_repository_impl.dart';
import 'data/repositories/ferme_repository_impl.dart';

// Use Cases
import 'domain/usecases/user/login_usecase.dart';
import 'domain/usecases/user/register_usecase.dart';
import 'domain/usecases/ferme/ajouter_ferme_usecase.dart';
import 'domain/usecases/ferme/obtenir_fermes_usecase.dart';

// Presentation
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/ferme_provider.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/auth/register_screen.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/ferme/ferme_list_screen.dart';
import 'presentation/screens/ferme/ajouter_ferme_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Repositories
  final userRepository = UserRepositoryImpl();
  final fermeRepository = FermeRepositoryImpl();

  // 2. Use Cases
  final loginUseCase = LoginUseCase(userRepository);
  final registerUseCase = RegisterUseCase(userRepository);
  final ajouterFermeUseCase = AjouterFermeUseCase(fermeRepository);
  final obtenirFermesUseCase = ObtenirFermesUseCase(fermeRepository);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(loginUseCase, registerUseCase),
        ),
        ChangeNotifierProvider(
          create: (_) => FermeProvider(ajouterFermeUseCase, obtenirFermesUseCase),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Élevage Rural au Sénégal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4A6B4E)),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(),
        '/fermes': (context) => const FermeListScreen(),
        '/ajouter-ferme': (context) => const AjouterFermeScreen(),
      },
    );
  }
}
