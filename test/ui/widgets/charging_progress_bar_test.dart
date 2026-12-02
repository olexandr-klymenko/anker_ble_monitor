import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:anker_ble_monitor/ui/widgets/charging_progress_bar.dart';

Color _fillColor(WidgetTester tester) {
  final containers = tester.widgetList<AnimatedContainer>(
      find.byType(AnimatedContainer));
  final decoration = containers.first.decoration as BoxDecoration;
  return decoration.color!;
}

void main() {
  testWidgets('isConnected=false -> смуга оранжева, попри isCharging=true',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: ChargingProgressBar(
          soc: 50,
          isCharging: true,
          lowThreshold: 15,
          fullThreshold: 100,
          isConnected: false,
        ),
      ),
    ));

    expect(_fillColor(tester), Colors.orange);
  });

  testWidgets('isConnected=true, isCharging=true -> amber (звичайна логіка '
      'не зламана)', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: ChargingProgressBar(
          soc: 50,
          isCharging: true,
          lowThreshold: 15,
          fullThreshold: 100,
        ),
      ),
    ));

    expect(_fillColor(tester), Colors.amber);
    expect(find.byKey(const Key('charging_wave')), findsOneWidget);
  });

  testWidgets(
      'isConnected=false зупиняє анімацію "хвилі" навіть якщо isCharging=true',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: ChargingProgressBar(
          soc: 50,
          isCharging: true,
          lowThreshold: 15,
          fullThreshold: 100,
          isConnected: false,
        ),
      ),
    ));
    await tester.pump();

    // Шар з анімованою хвилею не повинен будуватись взагалі.
    expect(find.byKey(const Key('charging_wave')), findsNothing);
  });
}
