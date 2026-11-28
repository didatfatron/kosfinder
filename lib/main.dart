import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/supabase_config.dart';
import 'providers/kos_provider.dart';
import 'providers/owner_kos_provider.dart';
import 'repositories/kos_repository.dart';
import 'services/supabase_kos_service.dart';
import 'ui/screens/kos_list_screen.dart';
import 'providers/auth_provider.dart';
import 'repositories/auth_repository.dart';
import 'services/supabase_auth_service.dart';

Future<void> initializeSupabase() async {
  final config = SupabaseConfig.fromEnvironment();

  await Supabase.initialize(url: config.url, publishableKey: config.anonKey);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeSupabase();

  runApp(
    KosFinderApp(
      isSupabaseInitialized: true,
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(
            AuthRepository(SupabaseAuthService(Supabase.instance.client)),
          ),
        ),
        ChangeNotifierProvider<KosProvider>(
          create: (_) => KosProvider(
            KosRepository(SupabaseKosService(Supabase.instance.client)),
          )..loadKos(),
        ),
        ChangeNotifierProxyProvider<AuthProvider, OwnerKosProvider>(
          create: (context) => OwnerKosProvider(
            KosRepository(SupabaseKosService(Supabase.instance.client)),
            ownerId: context.read<AuthProvider>().userId,
          ),
          update: (_, authProvider, ownerKosProvider) =>
              ownerKosProvider!..setOwnerId(authProvider.userId),
        ),
      ],
      home: const KosListScreen(),
    ),
  );
}

class AppBootstrapState {
  const AppBootstrapState({required this.isSupabaseInitialized});

  final bool isSupabaseInitialized;
}

class KosFinderApp extends StatelessWidget {
  const KosFinderApp({
    super.key,
    this.providers = const <SingleChildWidget>[],
    this.home,
    this.isSupabaseInitialized = false,
  });

  final List<SingleChildWidget> providers;
  final Widget? home;
  final bool isSupabaseInitialized;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AppBootstrapState>.value(
          value: AppBootstrapState(
            isSupabaseInitialized: isSupabaseInitialized,
          ),
        ),
        ...providers,
      ],
      child: MaterialApp(
        title: 'KosFinder',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        home: home ?? const _BootstrapHomeScreen(),
      ),
    );
  }
}

class _BootstrapHomeScreen extends StatelessWidget {
  const _BootstrapHomeScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('KosFinder')),
      body: const Center(child: Text('KosFinder')),
    );
  }
}
