class AnkerTelemetry {
  final bool isAlarmRinging;
  final int soc; // Відсоток заряду (0-100)
  final bool isCharging;

  /// Чи активне зараз реальне BLE-з'єднання зі станцією. `false` означає,
  /// що решта полів — останні відомі значення (не живі дані): зв'язок
  /// розірвано, а сервіс намагається перепідключитись.
  final bool isConnected;

  AnkerTelemetry({
    required this.isAlarmRinging,
    required this.soc,
    required this.isCharging,
    this.isConnected = true,
  });

  Map<String, dynamic> toJson() => {
        'isAlarmRinging': isAlarmRinging,
        'soc': soc,
        'isCharging': isCharging,
        'isConnected': isConnected,
      };

  factory AnkerTelemetry.fromJson(Map<String, dynamic> json) {
    return AnkerTelemetry(
      isAlarmRinging: json['isAlarmRinging'] as bool? ?? false,
      soc: json['soc'] as int? ?? -1,
      isCharging: json['isCharging'] as bool? ?? false,
      isConnected: json['isConnected'] as bool? ?? true,
    );
  }
}
