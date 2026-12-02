import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:anker_ble_monitor/models/anker_telemetry.dart';
import 'package:anker_ble_monitor/ui/widgets/telemetry_card.dart';

Color _borderColor(WidgetTester tester) {
  // Картка — найзовнішній AnimatedContainer; якщо телеметрія передана,
  // усередині ChargingProgressBar є ще один (прогрес-бар), тому беремо
  // саме перший у порядку обходу дерева (найзовнішній).
  final container = tester
      .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
      .first;
  final decoration = container.decoration as BoxDecoration;
  return (decoration.border as Border).top.color;
}

Color _textColor(WidgetTester tester, String text) {
  final widget = tester.widget<Text>(find.text(text));
  return widget.style!.color!;
}

void main() {
  testWidgets('сервіс зупинено -> сірий індикатор і "СЕРВІС ЗУПИНЕНО"',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: TelemetryCard(
        isServiceRunning: false,
        telemetry: null,
        lowThreshold: 15,
        fullThreshold: 100,
      ),
    ));

    expect(find.text('СЕРВІС ЗУПИНЕНО'), findsOneWidget);
    expect(_textColor(tester, 'СЕРВІС ЗУПИНЕНО'), Colors.redAccent);
    expect(_borderColor(tester), Colors.grey.shade700);
    expect(find.byIcon(Icons.bluetooth_disabled), findsOneWidget);
  });

  testWidgets('живий зв\'язок -> зелений "МОНІТОРИНГ АКТИВНИЙ"',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: TelemetryCard(
        isServiceRunning: true,
        telemetry: AnkerTelemetry(
          isAlarmRinging: false,
          soc: 50,
          isCharging: false,
          isConnected: true,
        ),
        lowThreshold: 15,
        fullThreshold: 100,
      ),
    ));

    expect(find.text('МОНІТОРИНГ АКТИВНИЙ'), findsOneWidget);
    expect(_textColor(tester, 'МОНІТОРИНГ АКТИВНИЙ'), Colors.greenAccent);
    expect(_borderColor(tester), Colors.greenAccent);
    expect(find.byIcon(Icons.bluetooth_connected), findsOneWidget);
  });

  testWidgets(
      'втрачений зв\'язок -> "ПЕРЕПІДКЛЮЧЕННЯ..." оранжевим і перекреслена '
      'іконка Bluetooth', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: TelemetryCard(
        isServiceRunning: true,
        telemetry: AnkerTelemetry(
          isAlarmRinging: false,
          soc: 50,
          isCharging: false,
          isConnected: false,
        ),
        lowThreshold: 15,
        fullThreshold: 100,
      ),
    ));

    expect(find.text('ПЕРЕПІДКЛЮЧЕННЯ...'), findsOneWidget);
    expect(find.text('МОНІТОРИНГ АКТИВНИЙ'), findsNothing);
    expect(_textColor(tester, 'ПЕРЕПІДКЛЮЧЕННЯ...'), Colors.orange);
    expect(_borderColor(tester), Colors.orange);
    expect(find.byIcon(Icons.bluetooth_disabled), findsOneWidget);
    expect(find.byIcon(Icons.bluetooth_connected), findsNothing);
  });

  testWidgets(
      'сервіс працює, телеметрії ще не було (null) -> зелений, НЕ оранжевий '
      '(це не те саме, що "зв\'язок розірвано")', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: TelemetryCard(
        isServiceRunning: true,
        telemetry: null,
        lowThreshold: 15,
        fullThreshold: 100,
      ),
    ));

    expect(_textColor(tester, 'МОНІТОРИНГ АКТИВНИЙ'), Colors.greenAccent);
    expect(find.byIcon(Icons.bluetooth_connected), findsOneWidget);
  });
}
