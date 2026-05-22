import 'features/quick_offers/quick_offer_error_mapper_test.dart'
    as quick_offer_error_mapper_test;
import 'helpers/extract_list_suite.dart' show extractListTests;
import 'helpers/extract_map_suite.dart' show extractMapTests;
import 'helpers/extract_data_suite.dart' show extractDataTests;
import 'helpers/sanitizer_suite.dart' show sanitizerTests;
import 'helpers/environment_suite.dart' show environmentTests;
import 'helpers/endpoint_suite.dart' show endpointTests;

void main() {
  extractListTests();
  extractMapTests();
  extractDataTests();
  sanitizerTests();
  environmentTests();
  endpointTests();
  quick_offer_error_mapper_test.main();
}
