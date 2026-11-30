import 'package:flutter_test/flutter_test.dart';
import 'package:notas_gestos/detector_agitado.dart';

void main() {
  final t0 = DateTime(2026, 1, 1, 12, 0, 0);

  group('DetectorAgitado', () {
    test('en reposo no detecta sacudida', () {
      final d = DetectorAgitado();
      expect(d.procesar(0.1, 0.2, 0.1, t0), isFalse);
    });

    test('una lectura por encima del umbral es sacudida', () {
      final d = DetectorAgitado();
      expect(d.procesar(20, 0, 0, t0), isTrue);
    });

    test('segunda sacudida dentro de la pausa se ignora', () {
      final d = DetectorAgitado();
      expect(d.procesar(20, 0, 0, t0), isTrue);
      expect(
        d.procesar(20, 0, 0, t0.add(const Duration(milliseconds: 500))),
        isFalse,
      );
    });

    test('sacudida pasada la pausa vuelve a detectarse', () {
      final d = DetectorAgitado();
      expect(d.procesar(20, 0, 0, t0), isTrue);
      expect(
        d.procesar(20, 0, 0, t0.add(const Duration(milliseconds: 1500))),
        isTrue,
      );
    });

    test('calcula el módulo con los tres ejes', () {
      final d = DetectorAgitado(umbral: 15);
      // sqrt(10² + 10² + 10²) ≈ 17,3 > 15
      expect(d.procesar(10, 10, 10, t0), isTrue);
    });

    test('respeta un umbral personalizado', () {
      final d = DetectorAgitado(umbral: 25);
      expect(d.procesar(20, 0, 0, t0), isFalse);
    });
  });
}
