import 'package:http/http.dart' as http;

import 'auth/auth_controller.dart';
import 'auth/auth_service.dart';
import 'auth/token_storage.dart';
import 'core/api_client.dart';
import 'core/config.dart';
import 'offres/offre_service.dart';
import 'profile/developer_profile_service.dart';

/// Assemble les objets partagés de l'application.
class AppDependencies {
  AppDependencies({
    required this.api,
    required this.authService,
    required this.auth,
    required this.profileService,
    required this.offreService,
  });

  factory AppDependencies.create({
    http.Client? httpClient,
    TokenStorage? storage,
    String? baseUrl,
  }) {
    final api = ApiClient(baseUrl: baseUrl ?? apiBaseUrl, httpClient: httpClient);
    final service = AuthService(api);
    final controller = AuthController(
      service: service,
      storage: storage ?? SecureTokenStorage(),
      api: api,
    );
    return AppDependencies(
      api: api,
      authService: service,
      auth: controller,
      profileService: DeveloperProfileService(api),
      offreService: OffreService(api),
    );
  }

  final ApiClient api;
  final AuthService authService;
  final AuthController auth;
  final DeveloperProfileService profileService;
  final OffreService offreService;
}
