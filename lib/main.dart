import 'package:expense_tracker/constants/color.dart';
import 'package:expense_tracker/providers/app_state.dart';
import 'package:expense_tracker/widgets/skeleton_loading.dart';
import 'package:expense_tracker/screens/add_business_screen.dart';
import 'package:expense_tracker/screens/dashboard_screen.dart';
import 'package:expense_tracker/screens/login_screen.dart';
import 'package:expense_tracker/screens/reset_password_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");

  final supabaseUrl = dotenv.env['SUPABASE_URL'];
  final supabaseKey = dotenv.env['SUPABASE_PUBLISHABLE_KEY'];

  if (supabaseUrl == null ||
      supabaseUrl.isEmpty ||
      supabaseKey == null ||
      supabaseKey.isEmpty) {
    throw StateError(
      'Missing SUPABASE_URL or SUPABASE_PUBLISHABLE_KEY in .env',
    );
  }

  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);

  // Wait until Supabase has restored any persisted session before the
  // first frame, so a signed-in user on reopen goes straight to the
  // Dashboard and never sees the Login screen flash for ~1 second.
  final startupState = AppState();
  await startupState.waitForInitialSession();
  startupState.startListeningAuth();

  runApp(ExpenseTrackerApp(initialState: startupState));
}

class ExpenseTrackerApp extends StatefulWidget {
  final AppState? initialState;

  const ExpenseTrackerApp({super.key, this.initialState});

  @override
  State<ExpenseTrackerApp> createState() => _ExpenseTrackerAppState();
}

class _ExpenseTrackerAppState extends State<ExpenseTrackerApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();
  late final AppState _appState;
  bool _wasAuthenticated = false;
  bool _wasRecovery = false;

  @override
  void initState() {
    super.initState();
    _appState = widget.initialState ?? (AppState()..startListeningAuth());
    _wasAuthenticated = _appState.isAuthenticated;
    _wasRecovery = _appState.isPasswordRecovery;
    _appState.addListener(_handleAuthNavigation);
  }

  void _handleAuthNavigation() {
    final isAuth = _appState.isAuthenticated;
    final isRecovery = _appState.isPasswordRecovery;
    final linkError = _appState.authLinkError;

    if (linkError != null) {
      _appState.clearAuthLinkError();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _messengerKey.currentState?.showSnackBar(
          SnackBar(content: Text(linkError)),
        );
      });
    }

    if ((isAuth && !_wasAuthenticated) ||
        (!isAuth && _wasAuthenticated) ||
        (isRecovery && !_wasRecovery)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigatorKey.currentState?.popUntil((route) => route.isFirst);
      });
    }

    _wasAuthenticated = isAuth;
    _wasRecovery = isRecovery;
  }

  @override
  void dispose() {
    _appState.removeListener(_handleAuthNavigation);
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _appState,
      child: MaterialApp(
        navigatorKey: _navigatorKey,
        scaffoldMessengerKey: _messengerKey,
        debugShowCheckedModeBanner: false,
        title: 'FinCorp Solutions',
        theme: ThemeData(fontFamily: 'Roboto', useMaterial3: true),
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatefulWidget {
  const _AuthGate();

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  bool _hasShownLogin = false;

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);

    if (appState.isPasswordRecovery) {
      return const ResetPasswordScreen();
    }

    if (!appState.isAuthenticated) {
      _hasShownLogin = true;
      return const LoginScreen();
    }

    if (appState.isInitializing) {
      // Until businesses are known, keep the current screen instead of
      // flashing a new one:
      // - Manual login in progress → stay on Login (button spinner).
      // - Cold start with a restored session → spinner, NEVER Login.
      if (appState.businesses.isNotEmpty) {
        return const DashboardScreen();
      }
      if (_hasShownLogin) {
        return const LoginScreen();
      }
      // Cold start with a restored session: show the dashboard-shaped
      // skeleton instead of a blank white spinner screen.
      return const Scaffold(
        backgroundColor: BrandColor.brand1,
        body: SafeArea(bottom: false, child: DashboardSkeletonBody()),
      );
    }

    if (appState.businesses.isEmpty) {
      if (appState.errorMessage != null) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.cloud_off_outlined,
                    size: 56,
                    color: BrandColor.brand1,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Unable to Load Data',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: BrandColor.brand1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    appState.errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Gray_palette.gray10,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: appState.loadInitialData,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BrandColor.brand1,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Text('Retry'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: appState.signOut,
                    child: const Text(
                      'Sign Out',
                      style: TextStyle(color: BrandColor.brand5),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      return const AddBusinessScreen(isOnboarding: true);
    }

    return const DashboardScreen();
  }
}
