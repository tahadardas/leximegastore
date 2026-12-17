import '../entities/city.dart';
import '../entities/shipping_settings.dart';
import '../repositories/shipping_repository.dart';

class GetCities {
  final ShippingRepository repository;

  GetCities(this.repository);

  Future<List<City>> call() => repository.getCities();
}

class GetShippingRate {
  final ShippingRepository repository;

  GetShippingRate(this.repository);

  Future<double> call(String cityId, {double? cartSubtotal}) =>
      repository.getShippingRate(cityId, cartSubtotal: cartSubtotal);
}

class GetShippingSettings {
  final ShippingRepository repository;

  GetShippingSettings(this.repository);

  Future<ShippingSettings> call() => repository.getShippingSettings();
}
