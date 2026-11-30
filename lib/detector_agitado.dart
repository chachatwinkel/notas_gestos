import 'dart:math';

/// Detecta sacudidas a partir de lecturas del acelerómetro.
///
/// Recibe el instante como parámetro (en vez de usar DateTime.now())
/// para poder probar la pausa sin esperar.
class DetectorAgitado {
  DetectorAgitado({
    this.umbral = 15,
    this.pausa = const Duration(seconds: 1),
  });

  /// Módulo de aceleración (m/s²) a partir del cual hay sacudida.
  final double umbral;

  /// Tiempo durante el que se ignoran lecturas tras una sacudida.
  final Duration pausa;

  DateTime? _ultimaSacudida;

  /// Devuelve true si la lectura supera el umbral y no estamos en pausa.
  bool procesar(double x, double y, double z, DateTime instante) {
    final ultima = _ultimaSacudida;
    if (ultima != null && instante.difference(ultima) < pausa) {
      return false;
    }
    final modulo = sqrt(x * x + y * y + z * z);
    if (modulo > umbral) {
      _ultimaSacudida = instante;
      return true;
    }
    return false;
  }
}
