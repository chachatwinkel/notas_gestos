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

  // ---------- Interfaz ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notas'),
        actions: [
          Tooltip(
            message: _agitarActivo
                ? 'Agitar para deshacer: activado'
                : 'Agitar para deshacer: desactivado',
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Icon(_agitarActivo ? Icons.vibration : Icons.mobile_off),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SwitchListTile(
            title: const Text('Agitar para deshacer'),
            subtitle: const Text('Agita el móvil para recuperar la última nota'),
            value: _agitarActivo,
            onChanged: _cambiarGesto,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controlador,
                    decoration: const InputDecoration(
                      labelText: 'Nueva nota',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: _anadir,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'Añadir nota',
                  onPressed: () => _anadir(_controlador.text),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _notas.isEmpty
                ? const Center(child: Text('No hay notas'))
                : ListView.builder(
                    itemCount: _notas.length,
                    itemBuilder: (_, i) {
                      final nota = _notas[i];
                      return Dismissible(
                        key: ValueKey(nota.id),
                        background: Container(
                          color: Colors.red.shade100,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(left: 16),
                          child: const Icon(Icons.delete),
                        ),
                        secondaryBackground: Container(
                          color: Colors.red.shade100,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 16),
                          child: const Icon(Icons.delete),
                        ),
                        onDismissed: (_) => _borrar(i),
                        child: ListTile(
                          title: Text(nota.texto),
                          trailing: IconButton(
                            tooltip: 'Borrar nota',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _borrar(i),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
