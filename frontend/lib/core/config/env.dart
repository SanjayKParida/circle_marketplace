class Env {
  Env._();

  static const String _fromDefine = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl {
    if (_fromDefine.isNotEmpty) return _fromDefine;
    return 'http://192.168.1.45:3000';
  }
}
