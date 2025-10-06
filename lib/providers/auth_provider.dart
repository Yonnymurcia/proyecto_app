import 'package:flutter/foundation.dart';

/// AuthProvider es la clase que maneja el estado de autenticación del usuario.

class AuthProvider extends ChangeNotifier {
  // Estado interno: si el usuario está autenticado o no
  bool _isAuthenticated = false;

  // Guardamos el nombre de usuario cuando inicia sesión
  String _username = "";

  // Getter para saber si hay sesión activa
  bool get isAuthenticated => _isAuthenticated;

  // Getter para obtener el nombre del usuario logueado
  String get username => _username;

  /// Método para iniciar sesión
  /// Recibe usuario y contraseña (simulado).

  void login(String username, String password) {
    // Validación básica simulada
    if (username.isNotEmpty && password.isNotEmpty) {
      _isAuthenticated = true; // marcamos como logueado
      _username = username; // guardamos el usuario

      // Notificamos a los widgets que escuchan este estado
      notifyListeners();
    }
  }

  /// Método para cerrar sesión
  void logout() {
    _isAuthenticated = false; // se borra sesión
    _username = "";

    // Notificamos a los widgets
    notifyListeners();
  }
}
