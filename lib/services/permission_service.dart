import 'dart:io';
import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  /// Запит усіх необхідних дозволів для BLE, фонового сервісу та сповіщень
  static Future<bool> requestAllPermissions() async {
    if (!Platform.isAndroid) return true;

    // 1. Запит дозволів на Bluetooth та сповіщення
    Map<Permission, PermissionStatus> statuses = await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.notification,
    ].request();

    // Перевірка чи надані основні дозволи
    bool bluetoothGranted =
        (statuses[Permission.bluetoothScan]?.isGranted ?? false) &&
        (statuses[Permission.bluetoothConnect]?.isGranted ?? false);

    if (!bluetoothGranted) {
      return false;
    }

    // 2. Запит на вимкнення оптимізації батареї (щоб Android не присипляв сервіс у фоні)
    if (await Permission.ignoreBatteryOptimizations.isDenied) {
      await Permission.ignoreBatteryOptimizations.request();
    }

    return true;
  }
}