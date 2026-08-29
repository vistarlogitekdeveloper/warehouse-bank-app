import 'package:flutter/foundation.dart';

class ApiConstants {
  // Base URL with platform awareness
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:5000/api';
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000/api';
    } else {
      return 'http://localhost:5000/api';
    }
  }

  static String get warehouses => '$baseUrl/warehouses';
  static String get dashboardStats => '$baseUrl/dashboard/stats';
  static String get uploadPhotos => '$baseUrl/upload/photos';
  static String get geoMetadata => '$baseUrl/geo/metadata';
}
