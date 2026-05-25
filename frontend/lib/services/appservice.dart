import 'location_service.dart';
import 'weather_stomp_service.dart';

class AppServices {
  AppServices._();

  static final location = LocationService();

  // WEB: http://localhost:8081
  // Android emulator: http://10.0.2.2:8081
  static final stomp = WeatherStompService(
    gatewayBaseUrl: 'http://localhost:8081',
  );
}
