import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/qna/providers/qna_provider.dart';
import 'features/agenda/providers/agenda_provider.dart';
import 'features/feedback/providers/feedback_provider.dart';
import 'features/networking/providers/networking_provider.dart';
import 'features/networking/services/networking_service.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/home/screens/home_screen.dart';
import 'firebase_options.dart'; 
import 'package:firebase_messaging/firebase_messaging.dart';
import 'core/services/push_notification_service.dart';
import 'core/widgets/responsive_layout.dart';
import 'features/admin/screens/admin_web_dashboard.dart';
import 'core/constants/app_colors.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint("Handling a background message: ${message.messageId}");
}

/// Entry point for the AIMLSystems 2026 conference app.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock portrait orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Dark status bar
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarBrightness: Brightness.dark,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  // Initialise Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Set up Firebase Messaging
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  
  // Initialize Push Notification Service
  final pushService = PushNotificationService();
  await pushService.initialize();

  runApp(const AIMLSystemsApp());
}

class AIMLSystemsApp extends StatelessWidget {
  const AIMLSystemsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => QnaProvider()),
        ChangeNotifierProvider(create: (_) => AgendaProvider()),
        ChangeNotifierProvider(create: (_) => FeedbackProvider()),
        ChangeNotifierProvider(create: (_) => NetworkingProvider(NetworkingService())),
      ],
      child: MaterialApp(
        title: 'AIMLSystems 2026',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const AuthGate(),
      ),
    );
  }
}

/// Routes the user to [HomeScreen], [AdminWebDashboard], or [LoginScreen] based on auth state and platform.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (auth.user != null) {
          // If Admin on Desktop/Web, show the Admin Dashboard Shell
          if (auth.user!.role == 'admin') {
            return ResponsiveLayout(
              mobile: const HomeScreen(),
              desktop: const AdminWebDashboard(),
            );
          }
          return const HomeScreen();
        }

        // Initial setup and loading states
        if (auth.status == AuthStatus.initial || auth.status == AuthStatus.loading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppColors.neonCyan),
            ),
          );
        }

        return const LoginScreen();
      },
    );
  }
}
