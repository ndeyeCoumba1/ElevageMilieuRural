import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Repositories
import 'data/repositories/user_repository_impl.dart';
import 'data/repositories/ferme_repository_impl.dart';
import 'data/repositories/animal_repository_impl.dart';
import 'data/repositories/naissance_repository_impl.dart';
import 'data/repositories/vaccination_repository_impl.dart';

// Use Cases
import 'domain/usecases/user/login_usecase.dart';
import 'domain/usecases/user/register_usecase.dart';
import 'domain/usecases/ferme/ajouter_ferme_usecase.dart';
import 'domain/usecases/ferme/obtenir_fermes_usecase.dart';
import 'domain/usecases/animal/ajouter_animal_usecase.dart';
import 'domain/usecases/animal/obtenir_animaux_usecase.dart';
import 'domain/usecases/animal/mettre_a_jour_status_sante_usecase.dart';
import 'domain/usecases/naissance/ajouter_naissance_usecase.dart';
import 'domain/usecases/naissance/obtenir_naissances_usecase.dart';
import 'domain/usecases/vaccination/ajouter_vaccination_usecase.dart';
import 'domain/usecases/vaccination/obtenir_vaccinations_usecase.dart';

// Presentation
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/ferme_provider.dart';
import 'presentation/providers/animal_provider.dart';
import 'presentation/providers/naissance_provider.dart';
import 'presentation/providers/vaccination_provider.dart';
import 'presentation/providers/production_lait_provider.dart';
import 'presentation/providers/language_provider.dart';
import 'presentation/providers/sync_provider.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/auth/register_screen.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/ferme/ferme_list_screen.dart';
import 'presentation/screens/ferme/ajouter_ferme_screen.dart';
import 'presentation/screens/animal/animal_list_screen.dart';
import 'presentation/screens/animal/ajouter_animal_screen.dart';
import 'presentation/screens/naissance/naissance_list_screen.dart';
import 'presentation/screens/naissance/ajouter_naissance_screen.dart';
import 'presentation/screens/vaccination/vaccination_list_screen.dart';
import 'presentation/screens/vaccination/ajouter_vaccination_screen.dart';
import 'presentation/screens/lait/lait_list_screen.dart';
import 'presentation/screens/lait/ajouter_lait_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Repositories
  final userRepository = UserRepositoryImpl();
  final fermeRepository = FermeRepositoryImpl();
  final animalRepository = AnimalRepositoryImpl();
  final naissanceRepository = NaissanceRepositoryImpl();
  final vaccinationRepository = VaccinationRepositoryImpl();

  // 2. Use Cases
  final loginUseCase = LoginUseCase(userRepository);
  final registerUseCase = RegisterUseCase(userRepository);
  final ajouterFermeUseCase = AjouterFermeUseCase(fermeRepository);
  final obtenirFermesUseCase = ObtenirFermesUseCase(fermeRepository);
  final ajouterAnimalUseCase = AjouterAnimalUseCase(animalRepository);
  final obtenirAnimauxUseCase = ObtenirAnimauxUseCase(animalRepository);
  final mettreAJourStatusSanteUseCase = MettreAJourStatusSanteUseCase(animalRepository);
  final ajouterNaissanceUseCase = AjouterNaissanceUseCase(naissanceRepository);
  final obtenirNaissancesUseCase = ObtenirNaissancesUseCase(naissanceRepository);
  final ajouterVaccinationUseCase = AjouterVaccinationUseCase(vaccinationRepository);
  final obtenirVaccinationsUseCase = ObtenirVaccinationsUseCase(vaccinationRepository);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(loginUseCase, registerUseCase),
        ),
        ChangeNotifierProvider(
          create: (_) => FermeProvider(ajouterFermeUseCase, obtenirFermesUseCase),
        ),
        ChangeNotifierProvider(
          create: (_) => AnimalProvider(
            ajouterAnimalUseCase,
            obtenirAnimauxUseCase,
            mettreAJourStatusSanteUseCase,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => NaissanceProvider(
            ajouterNaissanceUseCase,
            obtenirNaissancesUseCase,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => VaccinationProvider(
            ajouterVaccinationUseCase,
            obtenirVaccinationsUseCase,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => ProductionLaitProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => LanguageProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => SyncProvider(),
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
        '/animaux': (context) => const AnimalListScreen(),
        '/ajouter-animal': (context) => const AjouterAnimalScreen(),
        '/naissances': (context) => const NaissanceListScreen(),
        '/ajouter-naissance': (context) => const AjouterNaissanceScreen(),
        '/vaccinations': (context) => const VaccinationListScreen(),
        '/ajouter-vaccination': (context) => const AjouterVaccinationScreen(),
        '/lait': (context) => const LaitListScreen(),
        '/ajouter-lait': (context) => const AjouterLaitScreen(),
      },
    );
  }
}
