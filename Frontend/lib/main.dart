import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/dashboard_provider.dart';
import 'core/providers/theme_provider.dart';
import 'core/providers/warehouse_provider.dart';
import 'core/services/api_service.dart';
import 'core/theme/vistar_tokens.dart';
import 'features/auth/login_screen.dart';
import 'features/navigation/main_navigation_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WarehouseBankApp());
}

class WarehouseBankApp extends StatelessWidget {
  final http.Client? transport;

  const WarehouseBankApp({super.key, this.transport});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider(transport: transport)),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, auth, _) => MultiProvider(
          // A fresh set for every sign-in and sign-out: one user never sees what
          // another loaded, and pages opened in an ended session are closed.
          key: ValueKey(auth.sessionId),
          providers: [
            ChangeNotifierProvider(create: (_) => WarehouseProvider(ApiService(client: auth.client))),
            ChangeNotifierProvider(create: (_) => DashboardProvider(ApiService(client: auth.client))),
          ],
          child: Consumer<ThemeProvider>(
            builder: (context, themeProv, _) {
              return MaterialApp(
                title: 'Vistar Warehouse Bank',
                debugShowCheckedModeBanner: false,
                themeMode: themeProv.themeMode,
                theme: VistarTokens.lightThemeData,
                darkTheme: VistarTokens.darkThemeData,
                home: const AuthWrapper(),
              );
            },
          ),
        ),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.isRestoring) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!auth.isAuthenticated) {
      return const LoginScreen();
    }
    return const MainNavigationShell();
  }
}
