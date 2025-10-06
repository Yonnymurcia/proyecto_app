// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:proyecto_app/screen/home_screen.dart';
import 'package:proyecto_app/screen/login_screen.dart';
import 'providers/auth_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AuthProvider())],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'App de Geolocalización',
      theme: ThemeData(primarySwatch: Colors.indigo),

      // definimos rutas
      routes: {
        '/home': (context) => const HomeScreen(),
        '/login': (context) => const LoginScreen(),
      },

      // pantalla inicial depende de si el usuario está autenticado
      home: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          if (authProvider.isAuthenticated) {
            return const HomeScreen(); // Si hay sesión, entra a Home
          } else {
            return const LoginScreen(); // Si no, pide login
          }
        },
      ),
    );
  }
}
