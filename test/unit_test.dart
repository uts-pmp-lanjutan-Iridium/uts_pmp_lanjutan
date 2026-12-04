import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventaris_warung/models/item_model.dart';
import 'package:inventaris_warung/models/product_model.dart';
import 'package:inventaris_warung/providers/item_provider.dart';
import 'package:inventaris_warung/services/platform_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(PlatformService.channelName);

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('Unit Test 1: ItemModel.toMap mengembalikan map Firestore yang sesuai', () {
    final timestamp = Timestamp.fromDate(DateTime(2026, 12, 4, 14, 0));
    final item = ItemModel(
      id: 'item-1',
      name: 'Beras Ramos 5kg',
      stock: 12,
      price: 75000,
      createdAt: timestamp,
    );

    final map = item.toMap();

    expect(map['name'], 'Beras Ramos 5kg');
    expect(map['stock'], 12);
    expect(map['price'], 75000);
    expect(map['createdAt'], timestamp);
  });

  test(
    'Unit Test 2: ProductModel.fromJson memparsing data dan menghitung priceIdr',
    () {
      final product = ProductModel.fromJson({
        'id': 7,
        'title': 'Minyak Goreng 2L',
        'description': 'Minyak goreng kemasan',
        'category': 'groceries',
        'price': 2.5,
        'stock': 30,
        'rating': 4.8,
        'thumbnail': 'https://example.com/thumb.png',
        'images': ['https://example.com/1.png'],
      });

      expect(product.id, 7);
      expect(product.title, 'Minyak Goreng 2L');
      expect(product.priceUsd, 2.5);
      expect(product.priceIdr, 40000);
      expect(product.images, hasLength(1));

      final emptyProduct = ProductModel.fromJson({});
      expect(emptyProduct.id, 0);
      expect(emptyProduct.title, '-');
      expect(emptyProduct.priceIdr, 0);
    },
  );

  test(
    'Unit Test 3: ViewState memiliki seluruh status wajib (loading, loaded, error, empty)',
    () {
      expect(
        ViewState.values,
        containsAll([
          ViewState.loading,
          ViewState.loaded,
          ViewState.error,
          ViewState.empty,
        ]),
      );
      expect(ViewState.values.length, 4);
    },
  );

  test(
    'Unit Test 4: PlatformService.checkConnection menangani status online, baterai, device, offline, dan error',
    () async {
      final service = PlatformService();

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

      final online = await service.checkConnection();
      expect(online.isConnected, isTrue);
      expect(online.connectionType, 'Wi-Fi');
      expect(online.batteryLevel, 85);
      expect(online.deviceName, 'Xiaomi 2201117PG');
      expect(online.androidVersion, 'Android 13');
      expect(online.errorMessage, isNull);

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            return {
              'connected': false,
              'type': 'Offline',
              'batteryLevel': 40,
              'deviceName': 'Xiaomi 2201117PG',
              'androidVersion': 'Android 13',
            };
          });

      final offline = await service.checkConnection();
      expect(offline.isConnected, isFalse);
      expect(offline.connectionType, 'Offline');
      expect(offline.batteryLevel, 40);

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            throw PlatformException(
              code: 'UNAVAILABLE',
              message: 'Koneksi tidak dapat dibaca',
            );
          });

      final failed = await service.checkConnection();
      expect(failed.isConnected, isFalse);
      expect(failed.connectionType, 'Error');
      expect(failed.errorMessage, 'Koneksi tidak dapat dibaca');
    },
  );
}
