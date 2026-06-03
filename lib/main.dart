import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:find_pet/firebase_options.dart';
import 'package:find_pet/screens/home_screen.dart';
import 'package:find_pet/screens/login_screen.dart';
import 'package:find_pet/screens/splash_screen.dart';
import 'package:find_pet/widgets/message_notification_bridge.dart';
import 'package:find_pet/services/auth_service.dart';
import 'package:find_pet/services/chat_service.dart';
import 'package:find_pet/services/mascota_service.dart';
import 'package:find_pet/services/notification_service.dart';
import 'package:find_pet/services/seed_service.dart';
import 'package:find_pet/services/storage_service.dart';
import 'package:find_pet/services/theme_provider.dart';
import 'package:find_pet/utils/app_theme.dart';
import 'package:find_pet/config/app_constants.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await NotificationService.instance.handleBackgroundMessage(message);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  await NotificationService.instance.initialize(appNavigatorKey);

  // Inicializar ThemeProvider
  final ThemeProvider themeProvider = ThemeProvider();
  await themeProvider.initialize();

  runApp(FindPetApp(themeProvider: themeProvider));
}

class FindPetApp extends StatelessWidget {
  final ThemeProvider themeProvider;

  const FindPetApp({super.key, required this.themeProvider});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: <ChangeNotifierProvider<dynamic>>[
        ChangeNotifierProvider<ThemeProvider>.value(
          value: themeProvider,
        ),
        ChangeNotifierProvider<AuthService>(
          create: (_) => AuthService(FirebaseAuth.instance),
        ),
      ],
      child: MultiProvider(
        providers: <Provider<dynamic>>[
          Provider<MascotaService>(
            create: (_) => MascotaService(FirebaseFirestore.instance),
          ),
          Provider<StorageService>(
            create: (_) => StorageService(
              SupabaseClient(
                AppConstants.supabaseUrl,
                AppConstants.supabaseAnonKey,
              ),
            ),
          ),
          Provider<ChatService>(
            create: (_) => ChatService(FirebaseFirestore.instance),
          ),
          Provider<SeedService>(
            create: (BuildContext context) =>
                SeedService(context.read<MascotaService>()),
          ),
        ],
        child: Consumer<ThemeProvider>(
          builder: (_, ThemeProvider themeProvider, __) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              navigatorKey: appNavigatorKey,
              title: 'Find Pet',
              theme: AppTheme.lightTheme(themeProvider.themeVariant),
              darkTheme: AppTheme.darkTheme(themeProvider.themeVariant),
              themeMode: themeProvider.themeMode,
              home: const SplashScreen(),
            );
          },
        ),
      ),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => AuthGateState();
}

class AuthGateState extends State<AuthGate> {
  Future<void>? _seedFuture;

  @override
  Widget build(BuildContext context) {
    final AuthService authService = context.watch<AuthService>();
    return StreamBuilder<User?>(
      stream: authService.authChanges(),
      builder: (BuildContext context, AsyncSnapshot<User?> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.data == null) {
          _seedFuture = null;
          return const LoginScreen();
        }

        _seedFuture ??= context.read<SeedService>().seedInitialPetsIfNeeded();

        return FutureBuilder<void>(
          future: _seedFuture,
          builder: (BuildContext context, AsyncSnapshot<void> seedSnap) {
            if (seedSnap.hasError) {
              return Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const Text(
                          'No se pudieron guardar las mascotas de ejemplo en Firestore.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          seedSnap.error.toString(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.redAccent,
                          ),
                        ),
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: () {
                            setState(() {
                              _seedFuture = context
                                  .read<SeedService>()
                                  .seedInitialPetsIfNeeded();
                            });
                          },
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }
            if (seedSnap.connectionState != ConnectionState.done) {
              return const Scaffold(
                body: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Preparando mascotas de ejemplo...'),
                    ],
                  ),
                ),
              );
            }
            return const MessageNotificationBridge(
              child: HomeScreen(),
            );
          },
        );
      },
    );
  }
}
