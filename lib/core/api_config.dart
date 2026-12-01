import 'package:flutter/foundation.dart';

class ApiConfig {
  ApiConfig._();
  static String get baseUrl =>
      kIsWeb ? 'http://localhost:8000/api' : 'http://10.0.2.2:8000/api';
}