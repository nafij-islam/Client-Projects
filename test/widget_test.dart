import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:animal_care_stock/repositories/data_repository.dart';
import 'package:animal_care_stock/features/auth/auth_provider.dart';
import 'package:animal_care_stock/features/auth/login_screen.dart';

// Fake Repository to bypass all file I/O during testing
class FakeDataRepository extends DataRepository {
  @override
  Future<void> load() async {
    // No-op: Do not load files from disk in test environment
  }

  @override
  Future<void> save() async {
    // No-op: Do not save files to disk in test environment
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App renders LoginScreen on startup', (WidgetTester tester) async {
    final dataRepo = FakeDataRepository();
    await dataRepo.load();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<DataRepository>.value(value: dataRepo),
          ChangeNotifierProvider<AuthProvider>(
            create: (_) => AuthProvider(dataRepo),
          ),
        ],
        child: const MaterialApp(
          home: LoginScreen(),
        ),
      ),
    );

    // Verify that the login screen header is shown
    expect(find.text('Animal Care Stock'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
