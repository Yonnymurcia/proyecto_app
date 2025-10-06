// screen/loading_screen.dart

import 'package:flutter/material.dart';

/// LoadingScreen: pantalla sencilla que se muestra mientras AuthProvider carga sesión.
/// No es un splash avanzado, solo un indicador visual para UX.
class LoadingScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(), // indicador de carga
            SizedBox(height: 12),
            Text('Cargando sesión...', style: TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
