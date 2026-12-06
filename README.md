
# Notas con gestos: agitar para deshacer

Actividad UT2 · Interfaces naturales · 0488 Desarrollo de interfaces · 2º DAM

App Flutter de notas en la que agitar el móvil recupera la última nota borrada. El gesto es opcional y siempre tiene una alternativa táctil.

## Cómo ejecutarla

```
flutter pub get
flutter test
flutter run
```

## Capturas

| Lista con el gesto activo | Nota borrada + Deshacer |
|---|---|
| ![Lista](docs/nota1.png) | ![Borrada](docs/nota2.png) |

| Nota recuperada al agitar | Gesto desactivado |
|---|---|
| ![Recuperada](docs/nota3.png) | ![Desactivado](docs/nota4.png) |

| Pruebas unitarias |
|---|
| ![Tests](docs/nota5.png) |

## Reflexión

### 1. Umbrales de 10, 15 y 25 m/s² caminando con el móvil en la mano

| Umbral | Resultado caminando | Resultado al agitar |
|---|---|---|
| 10 m/s² | (¿saltó sin querer? cuántas veces) | detecta siempre |
| 15 m/s² | (¿saltó?) | detecta con una sacudida normal |
| 25 m/s² | (¿saltó?) | solo con una sacudida muy fuerte |

Elijo **15 m/s²**: es lo bastante alto como para que los movimientos normales (andar, sacar el móvil del bolsillo) no activen el gesto por error, y lo bastante bajo como para que una sacudida deliberada se detecte sin esfuerzo. Con 10 hay riesgo de falsos positivos, que en esta app serían restauraciones de notas no deseadas, y con 25 hay que agitar con tanta fuerza que resulta incómodo y excluye a quien tiene menos fuerza o movilidad. Si en mi prueba 15 diera falsos positivos al caminar, subiría el valor a 18-20.

### 2. ¿Por qué `userAccelerometerEventStream` y no `accelerometerEventStream`?

`accelerometerEventStream` mide la aceleración **incluyendo la gravedad**. Con el móvil en reposo, el módulo √(x²+y²+z²) vale aproximadamente **9,8 m/s²** en cualquier orientación, así que el detector partiría ya cerca del umbral: con un umbral bajo (por ejemplo 10) casi cualquier pequeño movimiento lo superaría y con un umbral de 9 o menos se dispararía continuamente con el móvil quieto.

`userAccelerometerEventStream` **resta la gravedad** y solo mide la aceleración que produce el usuario. En reposo el módulo es casi 0, y por eso el umbral solo mide la intensidad real del gesto, independientemente de cómo esté orientado el móvil.

### 3. Condiciones de WCAG 2.5.4 (Activación mediante movimiento) que cumple la app

El criterio 2.5.4 exige que la funcionalidad que se activa con el movimiento del dispositivo también pueda hacerse con componentes de la interfaz, y que se pueda desactivar la respuesta al movimiento para evitar activaciones accidentales. La app cumple las dos:

1. **Alternativa mediante la interfaz:** recuperar una nota no depende solo de agitar. El SnackBar «Nota borrada» incluye el botón **Deshacer**, y el borrado también se puede hacer con un `IconButton` con tooltip.
2. **Se puede desactivar el movimiento:** el `SwitchListTile` «Agitar para deshacer» detiene la escucha del sensor, y un icono en la AppBar indica si el gesto está activo. Así se evitan activaciones accidentales, por ejemplo con temblores o en un transporte en marcha.




# notas_gestos

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
