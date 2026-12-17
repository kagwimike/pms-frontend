import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'widgets/landing_page.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/accept_invitation_screen.dart';
import 'screens/owner_dashboard.dart';
import 'screens/tenant_dashboard.dart';
import 'screens/communication/communication_inbox_screen.dart';
import 'features/caretaker/caretaker_dashboard_screen.dart';
import 'features/vendor/vendor_dashboard_screen.dart';

import 'screens/workspace_onboarding_screen.dart';

import 'package:provider/provider.dart';
import 'providers/chat_provider.dart';
import 'providers/search_provider.dart';
import 'providers/theme_provider.dart';

import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthService().initGoogleSignIn();
  runApp(const PmsProApp());
}

class PmsProApp extends StatelessWidget {
  const PmsProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => SearchProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'PMS Pro - Property Management',
            theme: AppTheme.theme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            debugShowCheckedModeBanner: false,
            home: const LandingPage(),
            routes: {
              '/login': (_) => const LoginScreen(),
              '/register': (_) => const RegisterScreen(),
              '/owner-dashboard': (_) => const OwnerDashboard(),
              '/tenant-dashboard': (_) => const TenantDashboard(),
              '/caretaker-dashboard': (_) => const CaretakerDashboardScreen(),
              '/vendor-dashboard': (_) => const VendorDashboardScreen(),
              '/communication-inbox': (_) => const CommunicationInboxScreen(),
              '/workspace-onboarding': (_) => const WorkspaceOnboardingScreen(),
            },
            onGenerateRoute: (settings) {
              final uri = Uri.tryParse(settings.name ?? '');
              if (uri?.path == '/accept-invitation') {
                return MaterialPageRoute<void>(
                  settings: settings,
                  builder: (_) => AcceptInvitationScreen(
                    token: uri!.queryParameters['token'] ?? '',
                  ),
                );
              }
              return null;
            },
          );
        },
      ),
    );
  }
}
