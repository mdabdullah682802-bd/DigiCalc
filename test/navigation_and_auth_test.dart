import 'package:digicalc/app/app.dart';
import 'package:digicalc/app/app_providers.dart';
import 'package:digicalc/core/constants/storage_keys.dart';
import 'package:digicalc/core/utils/result.dart';
import 'package:digicalc/data/local/database_helper.dart';
import 'package:digicalc/data/models/user_profile.dart';
import 'package:digicalc/data/repositories/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository({
    required super.dbHelper,
    required super.prefs,
  });

  final UserProfile _demoUser = UserProfile(
    id: 'test-user-1',
    email: 'demo@digicalc.local',
    fullName: 'Test Explorer',
    emailVerified: true,
    isDemoAccount: true,
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );

  @override
  Future<Result<UserProfile?>> restoreSession() async {
    return Success(_demoUser);
  }
}

void main() {
  testWidgets('renders all five mandatory tabs and opens sub-pages', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.onboardingCompleted: true,
    });
    final prefs = await SharedPreferences.getInstance();
    final dbHelper = DatabaseHelper(dbPathOverride: ':memory:');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseHelperProvider.overrideWithValue(dbHelper),
          authRepositoryProvider.overrideWithValue(
            _FakeAuthRepository(dbHelper: dbHelper, prefs: prefs),
          ),
        ],
        child: const DigiCalcApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Productivity'), findsOneWidget);
    expect(find.text('Study'), findsOneWidget);
    expect(find.text('Setting'), findsOneWidget);

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('Screen Time Overview'), findsOneWidget);

    await tester.tap(find.text('Productivity'));
    await tester.pumpAndSettle();
    expect(find.text('Deep Focus Environment'), findsOneWidget);

    await tester.tap(find.text('Study'));
    await tester.pumpAndSettle();
    expect(find.text('Academic Workspace'), findsOneWidget);

    await tester.tap(find.text('Setting'));
    await tester.pumpAndSettle();
    expect(find.text('Privacy & Permissions'), findsOneWidget);
  });
}
