import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventaris_warung/screens/splash_screen.dart';
import 'package:inventaris_warung/services/platform_service.dart';
import 'package:inventaris_warung/theme/app_theme.dart';

void main() {
  const channel = MethodChannel(PlatformService.channelName);

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  testWidgets(
    'Widget Test 1: SplashScreen menampilkan status koneksi, baterai, device lalu pindah ke halaman berikutnya',
    (WidgetTester tester) async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            if (call.method == 'checkConnection') {
              return {
                'connected': true,
                'type': 'Wi-Fi',
                'batteryLevel': 85,
                'deviceName': 'Xiaomi 2201117PG',
                'androidVersion': 'Android 13',
              };
            }
            return null;
          });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: SplashScreen(
            transitionDelay: const Duration(milliseconds: 200),
            nextScreen: const Scaffold(body: Center(child: Text('Halaman Utama'))),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Inventaris Warung'), findsOneWidget);
      expect(find.text('Terhubung (Wi-Fi)'), findsOneWidget);
      expect(find.text('Baterai: 85%'), findsOneWidget);
      expect(find.text('Xiaomi 2201117PG (Android 13)'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Halaman Utama'), findsOneWidget);
    },
  );

  testWidgets(
    'Widget Test 2: SplashScreen menampilkan tombol Coba Lagi saat offline dan lanjut saat online',
    (WidgetTester tester) async {
      bool isOnline = false;

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            if (call.method == 'checkConnection') {
              return {
                'connected': isOnline,
                'type': isOnline ? 'Seluler' : 'Offline',
                'batteryLevel': 63,
                'deviceName': 'Xiaomi 2201117PG',
                'androidVersion': 'Android 13',
              };
            }
            return null;
          });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: SplashScreen(
            transitionDelay: const Duration(milliseconds: 200),
            nextScreen: const Scaffold(body: Center(child: Text('Halaman Utama'))),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Tidak ada koneksi internet'), findsOneWidget);
      expect(find.text('Baterai: 63%'), findsOneWidget);
      expect(find.text('Coba Lagi'), findsOneWidget);

      isOnline = true;
      await tester.tap(find.text('Coba Lagi'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Terhubung (Seluler)'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Halaman Utama'), findsOneWidget);
    },
  );
}
