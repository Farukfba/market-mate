import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'src/core/config/firebase_config.dart';
import 'src/core/theme/app_theme.dart';
import 'src/core/utils/connectivity_service.dart';
import 'src/data/service_locator.dart';
import 'src/data/services/notification_service.dart';
import 'src/blocs/auth/auth_bloc.dart';
import 'src/blocs/request/request_bloc.dart';
import 'src/blocs/chat/chat_bloc.dart';
import 'src/ui/auth/login_screen.dart';
import 'src/presentation/screens/customer/customer_home_screen.dart';
import 'src/presentation/screens/customer/create_request_screen.dart';
import 'src/presentation/screens/customer/track_delivery_screen.dart';
import 'src/presentation/screens/customer/chat_screen.dart';
import 'src/presentation/screens/customer/rate_agent_screen.dart';
import 'src/presentation/screens/customer/customer_profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await FirebaseConfig.initialize();

  // Set up background message handler
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Initialize Hive for local storage
  await Hive.initFlutter();

  // Initialize Service Locator
  await ServiceLocator().initialize();

  // Initialize Notification Service
  await NotificationService().initialize();

  // Initialize Connectivity Service
  await ConnectivityService().initialize();

  runApp(const MarketMateApp());
}

class MarketMateApp extends StatelessWidget {
  const MarketMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => AuthBloc(
            authRepository: ServiceLocator().authRepository,
          )..add(const AuthCheckStatus()),
        ),
        BlocProvider(
          create: (context) => RequestBloc(
            requestRepository: ServiceLocator().requestRepository,
          ),
        ),
        BlocProvider(
          create: (context) => ChatBloc(
            chatRepository: ServiceLocator().chatRepository,
          ),
        ),
      ],
      child: MaterialApp(
        title: 'MarketMate',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routes: {
          '/customer/create-request': (context) => const CreateRequestScreen(),
          '/customer/track-delivery': (context) {
            final requestId = ModalRoute.of(context)!.settings.arguments as String;
            return TrackDeliveryScreen(requestId: requestId);
          },
          '/customer/chat': (context) {
            final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
            return ChatScreen(
              chatId: args['chatId'] ?? args['requestId'],
              otherUserId: args['agentId'],
              otherUserName: args['agentName'] ?? 'Agent',
            );
          },
          '/customer/rate-agent': (context) {
            final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
            return RateAgentScreen(
              requestId: args['requestId'],
              agentId: args['agentId'],
            );
          },
          '/customer/profile': (context) => const CustomerProfileScreen(),
        },
        home: ConnectivityIndicator(
          child: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              if (state is AuthLoading || state is AuthInitial) {
                return const SplashScreen();
              } else if (state is AuthAuthenticated) {
                // Navigate based on user role
                if (state.user.role == 'customer') {
                  return const CustomerHomeScreen();
                } else if (state.user.role == 'agent') {
                  return Scaffold(
                    body: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.construction,
                            size: 80,
                            color: Colors.orange,
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Agent Dashboard',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Coming Soon',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 32),
                          ElevatedButton.icon(
                            onPressed: () {
                              context.read<AuthBloc>().add(const AuthSignOut());
                            },
                            icon: const Icon(Icons.logout),
                            label: const Text('Logout'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                } else {
                  // Admin or other roles
                  return const Scaffold(
                    body: Center(
                      child: Text('Admin dashboard coming soon'),
                    ),
                  );
                }
              } else {
                return const LoginScreen();
              }
            },
          ),
        ),
      ),
    );
  }
}

/// Temporary splash screen
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.local_shipping,
              size: 100,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              'MarketMate',
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Connect. Deliver. Earn.',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.secondary,
                  ),
            ),
            const SizedBox(height: 48),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
