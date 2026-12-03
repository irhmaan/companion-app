import 'dart:async';

import 'package:blue_connect/core/errors/app_exceptions.dart';
import 'package:blue_connect/features/bluetooth/data/datasources/ble_datasource.dart';
import 'package:blue_connect/features/bluetooth/domain/repo/ble_scanner_repository.dart';

import '../../../../core/errors/failure.dart';

import '../../domain/entities/ble_device.dart';

class BleScannerRepositoryImpl implements BleScannerRepository {
  final BleDataSource dataSource;

  const BleScannerRepositoryImpl(this.dataSource);

  @override
  Stream<List<BleDevice>> get scanResults {
    return dataSource.scanResults
        .map((models) => models.map((model) => model.toEntity()).toList())
        .transform(
          StreamTransformer.fromHandlers(
            handleError: (error, stackTrace, sink) {
              sink.addError(
                BleFailure('Unable to receive scan results: $error'),
                stackTrace,
              );
            },
          ),
        );
  }

  @override
  Stream<bool> get isScanning => dataSource.isScanning;

  @override
  Future<void> startScan({
    required Duration timeout,
    List<String> withServices = const [],
  }) async {
    try {
      await dataSource.startScan(timeout: timeout, withServices: withServices);
    } on AppException catch (e) {
      throw BleFailure(e.message);
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }

  @override
  Future<void> stopScan() async {
    try {
      await dataSource.stopScan();
    } on AppException catch (e) {
      throw BleFailure(e.message);
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }
}
