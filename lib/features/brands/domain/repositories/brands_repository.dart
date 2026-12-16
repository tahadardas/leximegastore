import '../../domain/entities/brand_entity.dart';

abstract class BrandsRepository {
  Future<List<BrandEntity>> getBrands({bool forceRefresh = false});
  Future<int> getBrandsVersion();
}
