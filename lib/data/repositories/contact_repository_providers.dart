import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_providers.dart';
import '../datasources/contact_local_data_source.dart';
import '../datasources/contact_remote_data_source.dart';
import '../datasources/contact_sync_service.dart';
import '../../domain/repositories/contact_repository.dart';
import 'contact_repository_impl.dart';

final dioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
});

final remoteDataSourceProvider = Provider<ContactRemoteDataSource>((ref) {
  return ContactRemoteDataSource(ref.watch(dioProvider));
});

final localDataSourceProvider = Provider<ContactLocalDataSource>((ref) {
  return ContactLocalDataSource(ref.watch(contactsDaoProvider));
});

final contactRepositoryProvider = Provider<ContactRepository>((ref) {
  return ContactRepositoryImpl(
    remoteDataSource: ref.watch(remoteDataSourceProvider),
    localDataSource: ref.watch(localDataSourceProvider),
  );
});

final contactSyncServiceProvider = Provider<ContactSyncService>((ref) {
  return ContactSyncService(
    dao: ref.watch(contactsDaoProvider),
    remoteDataSource: ref.watch(remoteDataSourceProvider),
  );
});
