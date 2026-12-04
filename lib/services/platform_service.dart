import 'package:flutter/services.dart';

/// Hasil pengecekan koneksi internet, baterai, dan info perangkat dari native Android.
class ConnectionStatus {
  final bool isConnected;
  final String connectionType;
  final int? batteryLevel;
  final String? deviceName;
  final String? androidVersion;
  final String? errorMessage;

  const ConnectionStatus({
    required this.isConnected,
    required this.connectionType,
    this.batteryLevel,
    this.deviceName,
    this.androidVersion,
    this.errorMessage,
  });
}

/// Service Platform Channel (P10) untuk mengecek koneksi, baterai, dan device via MethodChannel.
class PlatformService {
  static const String channelName = 'com.iridium.inventaris_warung/connection';

  final MethodChannel _channel;

  PlatformService({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName);

  Future<ConnectionStatus> checkConnection() async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'checkConnection',
      );
      final isConnected = result?['connected'] == true;
      final type =
          (result?['type'] ?? (isConnected ? 'Terhubung' : 'Offline'))
              .toString();

      final rawBattery = result?['batteryLevel'];
      final int? batteryLevel =
          (rawBattery is num && rawBattery.toInt() >= 0)
          ? rawBattery.toInt()
          : null;

      final rawDevice = result?['deviceName']?.toString().trim();
      final String? deviceName =
          (rawDevice != null && rawDevice.isNotEmpty) ? rawDevice : null;

      final rawVersion = result?['androidVersion']?.toString().trim();
      final String? androidVersion =
          (rawVersion != null && rawVersion.isNotEmpty) ? rawVersion : null;

      return ConnectionStatus(
        isConnected: isConnected,
        connectionType: type,
        batteryLevel: batteryLevel,
        deviceName: deviceName,
        androidVersion: androidVersion,
      );
    } on MissingPluginException {
      return const ConnectionStatus(
        isConnected: false,
        connectionType: 'Tidak Didukung',
        errorMessage: 'Platform Channel hanya tersedia di perangkat Android.',
      );
    } on PlatformException catch (e) {
      return ConnectionStatus(
        isConnected: false,
        connectionType: 'Error',
        errorMessage: e.message ?? 'Gagal memeriksa koneksi.',
      );
    }
  }
}
