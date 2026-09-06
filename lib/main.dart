import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme.dart';
import 'core/role_router.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase Initialization Error: $e');
  }
  
  runApp(
    const ProviderScope(
      child: SakhiCareApp(),
    ),
  );
}

class SakhiCareApp extends StatelessWidget {
  const SakhiCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: MaterialApp(
        title: 'SakhiCare',
        theme: AppTheme.lightTheme,
        home: const RoleRouter(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
