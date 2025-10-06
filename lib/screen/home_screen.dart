import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart'; //Para convertir coordenadas en direcciones
import '../providers/auth_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Position? _currentPosition;
  String? _currentAddress;
  bool _isTracking = false;
  StreamSubscription<Position>? _positionSubscription;

  // Verifica permisos de ubicación
  Future<bool> _handleLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El servicio de ubicación está deshabilitado'),
        ),
      );
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Permiso de ubicación denegado')),
        );
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Permiso de ubicación denegado permanentemente. Actívalo en ajustes.',
          ),
        ),
      );
      return false;
    }

    return true;
  }

  // Inicia el rastreo en tiempo real
  Future<void> _startTracking() async {
    final hasPermission = await _handleLocationPermission();
    if (!hasPermission) return;

    // Configuramos el stream continuo
    final positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 5, // Se actualiza cada 5 metros
      ),
    );

    _positionSubscription = positionStream.listen((Position position) async {
      setState(() {
        _currentPosition = position;
        _isTracking = true;
      });

      // Convertimos coordenadas en dirección legible
      await _getAddressFromLatLng(position);
    });
  }

  //  Detiene el rastreo
  Future<void> _stopTracking() async {
    await _positionSubscription?.cancel();
    setState(() {
      _isTracking = false;
      _currentPosition = null;
      _currentAddress = null; //  Limpiamos también la dirección
    });
  }

  //  Convierte latitud/longitud en dirección usando geocoding
  Future<void> _getAddressFromLatLng(Position position) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      Placemark place = placemarks[0];

      setState(() {
        _currentAddress =
            "${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.country}";
      });
    } catch (e) {
      debugPrint("Error obteniendo dirección: $e");
    }
  }

  // Cerrar sesión
  Future<void> _logout(BuildContext context) async {
    await _stopTracking();
    Provider.of<AuthProvider>(context, listen: false).logout();
    if (mounted) Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final username = Provider.of<AuthProvider>(context).username;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: const Color.fromARGB(244, 255, 235, 59),
        title: const Text("App de Geolocalización"),
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(20),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                //  Saludo
                Text(
                  "Bienvenido, $username",
                  style: const TextStyle(fontSize: 20),
                ),

                const SizedBox(height: 30),

                // Estado
                Text(
                  _isTracking ? "Ubicación activa 📍" : "Ubicación detenida ❌",
                  style: TextStyle(
                    fontSize: 16,
                    color: _isTracking ? Colors.green : Colors.red,
                  ),
                ),
                const SizedBox(height: 20),

                // Coordenadas y dirección
                if (_currentPosition != null)
                  Column(
                    children: [
                      Text(
                        "Latitud: ${_currentPosition!.latitude.toStringAsFixed(5)}",
                      ),
                      Text(
                        "Longitud: ${_currentPosition!.longitude.toStringAsFixed(5)}",
                      ),
                      const SizedBox(height: 10),
                      if (_currentAddress != null)
                        Text(
                          "📍 Dirección: $_currentAddress",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black87,
                          ),
                        )
                      else
                        const Text("Obteniendo dirección..."),
                    ],
                  )
                else
                  const Text("Esperando ubicación..."),

                const SizedBox(height: 30),

                // Botones
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: _isTracking ? null : _startTracking,
                      child: const Text("Iniciar rastreo"),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: _isTracking ? _stopTracking : null,
                      child: const Text("Detener rastreo"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
