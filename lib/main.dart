import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app/theme.dart';
import 'repositories/data_repository.dart';
import 'features/auth/auth_provider.dart';
import 'features/auth/login_screen.dart';
import 'features/dashboard/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dataRepository = DataRepository();
  // Load initial offline data (and sample data on first run)
  await dataRepository.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<DataRepository>.value(value: dataRepository),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(dataRepository),
        ),
      ],
      child: const AnimalCareApp(),
    ),
  );
}

class AnimalCareApp extends StatelessWidget {
  const AnimalCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Animal Care Stock',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainAuthGate(),
    );
  }
}

class MainAuthGate extends StatelessWidget {
  const MainAuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final dataRepo = Provider.of<DataRepository>(context);

    // If repository is loading or initializing files, show a premium loading indicator
    if (dataRepo.isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor:
                    AlwaysStoppedAnimation<Color>(AppTheme.primaryGreen),
              ),
              SizedBox(height: 16),
              Text(
                'Loading Offline Data...',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Toggle between login and dashboard based on auth state
    if (authProvider.isLoggedIn) {
      return const DashboardScreen();
    } else {
      return const LoginScreen();
    }
  }
}
