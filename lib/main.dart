import 'package:flutter/material.dart';
import 'core/routes/app_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_better_auth/flutter_better_auth.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'feature/farmer/data/model/farmer_local_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Register Hive adapters
  Hive.registerAdapter(FarmerLocalModelAdapter());
  
  // Initialize FlutterBetterAuth with your network IP
  await FlutterBetterAuth.initialize(
    url: 'http://192.168.21.134:3000/api/auth',
  );

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);

    return BetterAuthProvider(
      child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          routerConfig: router,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF27A27D),
              brightness: Brightness.light,
            ),
            textTheme: GoogleFonts.interTextTheme(),
          )),
    );
  }
}