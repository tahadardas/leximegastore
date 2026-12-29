import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_exception_mapper.dart';
import '../../domain/entities/brand_entity.dart';
import '../../domain/repositories/brands_repository.dart';
import '../datasources/brands_remote_datasource.dart';

final brandsRepositoryProvider = Provider<BrandsRepository>((ref) {
  return BrandsRepositoryImpl(
    datasource: ref.watch(brandsRemoteDataSourceProvider),
  );
});

class BrandsRepositoryImpl implements BrandsRepository {
  final BrandsRemoteDataSource _datasource;

  BrandsRepositoryImpl({required BrandsRemoteDataSource datasource})
    : _datasource = datasource;

  @override
  Future<List<BrandEntity>> getBrands({bool forceRefresh = false}) async {
    try {
      return await _datasource.getBrands(forceRefresh: forceRefresh);
    } on DioException catch (e) {
      throw DioExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<int> getBrandsVersion() async {
    try {
      return await _datasource.getBrandsVersion();
    } on DioException catch (e) {
      throw DioExceptionMapper.fromDioException(e);
    }
  }
}
