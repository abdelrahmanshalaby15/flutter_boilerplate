class AppConfig {
  static const bool useMockApi = bool.fromEnvironment(
    'USE_MOCK_API',
    defaultValue: true,
  );

  static const String keycloakBaseUrl = String.fromEnvironment(
    'KEYCLOAK_BASE_URL',
  );

  static const String keycloakRealm = String.fromEnvironment('KEYCLOAK_REALM');

  static const String keycloakClientId = String.fromEnvironment(
    'KEYCLOAK_CLIENT_ID',
  );

  static const String keycloakClientSecret = String.fromEnvironment(
    'KEYCLOAK_CLIENT_SECRET',
  );

  static String? get keycloakTokenEndpoint {
    final base = keycloakBaseUrl.trim();
    final realm = keycloakRealm.trim();
    if (base.isEmpty || realm.isEmpty) {
      return null;
    }
    final normalized = base.replaceAll(RegExp(r'/+$'), '');
    return '$normalized/realms/$realm/protocol/openid-connect/token';
  }
}
