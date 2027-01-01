class ApiConstants {
  // Warehouse Bank is a module of the Vistar CRM API, mounted at
  // `/api/v1/warehouse-bank`. Every path below matches the module's own
  // routes, so pointing the base URL here is the whole migration from the
  // old standalone backend.
  static const String _prodBase =
      'https://api.vistarlogitek.com/api/v1/warehouse-bank';

  // Build-time override, e.g. to point at a locally running CRM:
  //   flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:4099/api/v1/warehouse-bank
  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl =>
      (_override.isNotEmpty ? _override : _prodBase).replaceAll(RegExp(r'/+$'), '');

  // Accounts come from the Client Entry Portal, beside this module on the same
  // API: .../api/v1/cep/auth/login.
  static String get signIn => Uri.parse(baseUrl).resolve('cep/auth/login').toString();

  static String get warehouses => '$baseUrl/warehouses';
  static String get dashboardStats => '$baseUrl/dashboard/stats';
  static String get uploadPhotos => '$baseUrl/upload/photos';
  static String get geoMetadata => '$baseUrl/geo/metadata';
  static String get health => '$baseUrl/health';
}
