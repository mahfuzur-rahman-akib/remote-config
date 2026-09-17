import 'package:app_remote_config/app_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'cubit/remote_config_cubit.dart';
import 'cubit/remote_config_state.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Initialize the Remote Config facade
  await AppRemoteConfig.instance.initialize(
    minimumFetchInterval: const Duration(seconds: 0),
    fetchTimeout: const Duration(seconds: 100),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RemoteConfigCubit(currentVersion: '1.0.0'),
      child: MaterialApp(
        navigatorKey: navigatorKey,
        title: 'Remote Config Example',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        home: BlocConsumer<RemoteConfigCubit, RemoteConfigState>(
          listener: (context, state) {
            if (state.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error: ${state.errorMessage}')),
              );
            }
          },
          builder: (context, state) {
            if (state.config == null) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            return RemoteConfigGate(
              status: state.status,
              config: state.config,
              navigatorKey: navigatorKey,
              child: MyHomePage(
                title: 'Remote Config Demo (Freezed Cubit)',
                config: state.config!,
                isLoading: state.isLoading,
              ),
            );
          },
        ),
      ),
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({
    super.key,
    required this.title,
    required this.config,
    required this.isLoading,
  });

  final String title;
  final AppConfig config;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final maintenance = config.maintenance;
    final update = config.update;
    final review = config.review;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(title),
        actions: [
          IconButton(
            icon: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
            onPressed: isLoading
                ? null
                : () => context.read<RemoteConfigCubit>().refreshConfig(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                key: const ValueKey('maintenance_card'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Maintenance Status',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Divider(),
                    Text('Enabled: ${maintenance.enabled}'),
                    Text('Title: ${maintenance.title}'),
                    Text('Message: ${maintenance.message}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                key: const ValueKey('update_card'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Update Configurations',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Divider(),
                    Text('Latest Version: ${update.latestVersion}'),
                    Text('Title: ${update.title}'),
                    Text('Message: ${update.message}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                key: const ValueKey('review_card'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Review Feature',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Divider(),
                    Text('Enabled: ${review.enabled}'),
                    Text('Min Good Sessions: ${review.minGoodSessions}'),
                    Text('Max Bad Sessions: ${review.maxBadSessions}'),
                    Text('Cooldown Days: ${review.cooldownDays}'),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.star_rate),
                        label: const Text('Record Good Session'),
                        onPressed: () async {
                          final triggered = await AppRemoteConfig.instance
                              .recordGoodSession(context);
                          if (!triggered) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Good session recorded. Threshold not reached yet.',
                                  ),
                                ),
                              );
                            }
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}