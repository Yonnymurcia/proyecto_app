//

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

/// Pantalla de inicio de sesión
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controladores para los campos de texto
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Variable para mostrar mensajes de error
  String? _errorMessage;

  /// Método para manejar el inicio de sesión
  void _handleLogin(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      // Si los campos están vacíos, mostramos error
      setState(() {
        _errorMessage = "Por favor, ingrese usuario y contraseña";
      });
      return;
    }

    // Llamamos al método login del AuthProvider
    authProvider.login(username, password);
    // Si el login fue exitoso, la navegación la maneja main.dart
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Iniciar Sesión"), centerTitle: true),

      //  Contenedor principal de la pantalla
      body: Padding(
        padding: const EdgeInsets.all(20.0),

        // Usamos SingleChildScrollView para evitar desbordes con teclado
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Imagen del logo o ícono principal
              Image.asset(
                'assets/logo.JPG', // ruta configurada en pubspec.yaml
                width: 130,
                height: 130,
              ),

              const SizedBox(height: 25),

              //  Título o texto de bienvenida
              Text(
                "Bienvenido",
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: const Color.fromARGB(116, 239, 17, 17),
                ),
              ),

              const SizedBox(height: 40),

              //  Campo de texto para el usuario
              TextField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: "Usuario",
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              //  Campo de texto para la contraseña
              TextField(
                controller: _passwordController,
                obscureText: true, // oculta la contraseña
                decoration: const InputDecoration(
                  labelText: "Contraseña",
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              //  Mensaje de error si hay problema
              if (_errorMessage != null)
                Text(_errorMessage!, style: const TextStyle(color: Colors.red)),

              const SizedBox(height: 20),

              // 🚪 Botón de inicio de sesión
              ElevatedButton(
                onPressed: () => _handleLogin(context),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text("Ingresar", style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
