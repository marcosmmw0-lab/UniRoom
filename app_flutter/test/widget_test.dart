import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Importa el paquete principal de tu proyecto
import 'package:universidad_ti/main.dart';

void main() {
  testWidgets('La pantalla de bienvenida muestra los elementos de UniRoom', (
    WidgetTester tester,
  ) async {
    // Inicializa la aplicación
    await tester.pumpWidget(const MyApp());

    // Verifica el nombre y el eslogan
    expect(find.text('UniRoom'), findsOneWidget);
    expect(
      find.text('Encuentra tu lugar ideal para estudiar y vivir.'),
      findsOneWidget,
    );

    // Verifica que aparezcan los tres botones
    expect(find.text('Crear cuenta'), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.text('Saltar por ahora'), findsOneWidget);
  });

  testWidgets('Al tocar "Crear cuenta" se abre la pantalla de registro', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Crear cuenta'));
    await tester.pumpAndSettle();

    expect(find.text('Crea tu cuenta'), findsOneWidget);
  });

  testWidgets('Al tocar "Iniciar sesión" se abre la pantalla de inicio de sesión', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();

    expect(find.text('Bienvenido de nuevo'), findsOneWidget);
  });

  testWidgets('"Saltar por ahora" entra a Explorar como invitado', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Saltar por ahora'));
    await tester.pumpAndSettle();

    expect(find.text('Recomendados para ti'), findsOneWidget);
    expect(find.text('Inicio'), findsOneWidget); // barra inferior
  });
}
