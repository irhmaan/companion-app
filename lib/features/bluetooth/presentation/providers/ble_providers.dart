import 'package:blue_connect/features/bluetooth/data/datasources/ble_connection_data_source.dart';
import 'package:blue_connect/features/bluetooth/data/datasources/ble_datasource.dart';
import 'package:blue_connect/features/bluetooth/data/datasources/ble_gatt_data_source.dart';
import 'package:blue_connect/features/bluetooth/data/datasources/flutter_blue_connection_data_source.dart';
import 'package:blue_connect/features/bluetooth/data/datasources/flutter_blue_data_source.dart';
import 'package:blue_connect/features/bluetooth/data/datasources/flutter_blue_gatt_data_source.dart';
import 'package:blue_connect/features/bluetooth/domain/entities/ble_enums.dart';
import 'package:blue_connect/features/bluetooth/domain/repo/ble_adapter_repo.dart';
import 'package:blue_connect/features/bluetooth/domain/repo/ble_adapter_repo_impl.dart';
import 'package:blue_connect/features/bluetooth/domain/repo/ble_connection_repository.dart';
import 'package:blue_connect/features/bluetooth/domain/repo/ble_connection_repository_impl.dart';
import 'package:blue_connect/features/bluetooth/domain/repo/ble_gatt_repository.dart';
import 'package:blue_connect/features/bluetooth/domain/repo/ble_gatt_repository_impl.dart';
import 'package:blue_connect/features/bluetooth/domain/repo/ble_scanner_repository.dart';
import 'package:blue_connect/features/bluetooth/domain/repo/ble_scanner_repository_impl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/permission_handler_service.dart';
import '../../../../core/services/permission_service.dart';

import 'package:blue_connect/features/bluetooth/data/datasources/ble_bond_data_source.dart';
import 'package:blue_connect/features/bluetooth/data/datasources/flutter_blue_bond_data_source.dart';
import 'package:blue_connect/features/bluetooth/domain/repo/ble_bond_repository.dart';
import 'package:blue_connect/features/bluetooth/domain/repo/ble_bond_repository_impl.dart';

import '../../data/datasources/android_ble_system_data_source.dart';

// ------------------------------------------
// Data source
// ------------------------------------------

final bleDataSourceProvider = Provider<BleDataSource>((ref) {
  return FlutterBlueDataSource();
});

// ------------------------------------------
// Adapter repository
// ------------------------------------------

final bleAdapterRepositoryProvider = Provider<BleAdapterRepository>((ref) {
  return BleAdapterRepositoryImpl(ref.watch(bleDataSourceProvider));
});

// ------------------------------------------
// Scanner repository
// ------------------------------------------

final bleScannerRepositoryProvider = Provider<BleScannerRepository>((ref) {
  return BleScannerRepositoryImpl(ref.watch(bleDataSourceProvider));
});

// ------------------------------------------
// Permission service
// ------------------------------------------

final permissionServiceProvider = Provider<PermissionService>((ref) {
  return PermissionHandlerService();
});

// ------------------------------------------
// Adapter state
// ------------------------------------------

final bleAdapterStateProvider = StreamProvider.autoDispose<BleAdapterState>((
  ref,
) {
  return ref.watch(bleAdapterRepositoryProvider).adapterState;
});

final bleConnectionDataSourceProvider = Provider<BleConnectionDataSource>((
  ref,
) {
  return FlutterBlueConnectionDataSource();
});

final bleConnectionRepositoryProvider = Provider<BleConnectionRepository>((
  ref,
) {
  return BleConnectionRepositoryImpl(
    ref.watch(bleConnectionDataSourceProvider),
  );
});
final bleGattDataSourceProvider = Provider<BleGattDataSource>((ref) {
  return FlutterBlueGattDataSource();
});

final bleGattRepositoryProvider = Provider<BleGattRepository>((ref) {
  return BleGattRepositoryImpl(ref.watch(bleGattDataSourceProvider));
});
// ------------------------------------------
// Bond data source
// ------------------------------------------

final bleBondDataSourceProvider = Provider<BleBondDataSource>((ref) {
  return FlutterBlueBondDataSource();
});

// ------------------------------------------
// Bond repository
// ------------------------------------------

final bleBondRepositoryProvider = Provider<BleBondRepository>((ref) {
  return BleBondRepositoryImpl(ref.watch(bleBondDataSourceProvider));
});

final androidBleSystemDataSourceProvider =
Provider<AndroidBleSystemDataSource>((ref) {
  return AndroidBleSystemDataSource();
});