import '../entities/city.dart';
import '../entities/shipping_settings.dart';

abstract class ShippingRepository {
  Future<List<City>> getCities();
  Future<ShippingSettings> getShippingSettings();
  Future<double> getShippingRate(String cityId, {double? cartSubtotal});
}
