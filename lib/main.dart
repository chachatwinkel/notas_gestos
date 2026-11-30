import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'detector_agitado.dart';

void main() => runApp(const NotasGestosApp());

class NotasGestosApp extends StatelessWidget {
  const NotasGestosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notas con gestos',
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const PantallaNotas(),
    );
  }
}

class Nota {
  Nota(this.id, this.texto);
  final int id;
  final String texto;
}

class PantallaNotas extends StatefulWidget {
  const PantallaNotas({super.key});

  @override
  State<PantallaNotas> createState() => _PantallaNotasState();
}

class _PantallaNotasState extends State<PantallaNotas> {
  final TextEditingController _controlador = TextEditingController();
  final DetectorAgitado _detector = DetectorAgitado();

  final List<Nota> _notas = [];
  // Pila de notas borradas con la posición que ocupaban.
  final List<({int indice, Nota nota})> _papelera = [];
  int _siguienteId = 0;

  bool _agitarActivo = true;
  StreamSubscription<UserAccelerometerEvent>? _suscripcion;

  @override
  void initState() {
    super.initState();
    _escucharSensor();
  }

  // ---------- Sensor ----------

  void _escucharSensor() {
    _suscripcion?.cancel();
    _suscripcion = userAccelerometerEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).listen(
      _alLeerSensor,
      onError: (_) => _sinSensor(),
      cancelOnError: true,
    );
  }

  void _alLeerSensor(UserAccelerometerEvent e) {
    final sacudida = _detector.procesar(e.x, e.y, e.z, DateTime.now());
    if (sacudida && _papelera.isNotEmpty) {
      _restaurarUltima();
      _mostrarMensaje('Nota recuperada al agitar');
    }
  }

  void _sinSensor() {
    _suscripcion?.cancel();
    _suscripcion = null;
    if (!mounted) return;
    setState(() => _agitarActivo = false);
    _mostrarMensaje('Este dispositivo no tiene acelerómetro');
  }

  void _cambiarGesto(bool activo) {
    setState(() => _agitarActivo = activo);
    if (activo) {
      _escucharSensor();
    } else {
      _suscripcion?.cancel();
      _suscripcion = null;
    }
  }

  // ---------- Notas ----------

  void _anadir(String texto) {
    final t = texto.trim();
    if (t.isEmpty) return;
    setState(() => _notas.add(Nota(_siguienteId++, t)));
    _controlador.clear();
  }

  void _borrar(int indice) {
    final nota = _notas[indice];
    setState(() {
      _notas.removeAt(indice);
      _papelera.add((indice: indice, nota: nota));
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Nota borrada'),
          action: SnackBarAction(
            label: 'Deshacer',
            onPressed: _restaurarUltima,
          ),
        ),
      );
  }

  void _restaurarUltima() {
    if (_papelera.isEmpty) return;
    final borrada = _papelera.removeLast();
    final pos = borrada.indice.clamp(0, _notas.length);
    setState(() => _notas.insert(pos, borrada.nota));
  }

  void _mostrarMensaje(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  void dispose() {
    _suscripcion?.cancel();
    _controlador.dispose();
    super.dispose();
  }

}