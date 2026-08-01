import 'dart:io';

import 'package:flutter/foundation.dart';

class Env {
  Env._();

  static const String _fromDefine = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl {
    if (_fromDefine.isNotEmpty) return _fromDefine;
    if (!kIsWeb && Platform.isAndroid) {
      return 'http://192.168.1.45:3000';
    }
    return 'http://192.168.1.45:3000';
  }
}
