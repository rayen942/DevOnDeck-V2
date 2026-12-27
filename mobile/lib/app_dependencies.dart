import 'package:http/http.dart' as http;

import 'applications/application_service.dart';
import 'applications/organisation_application_service.dart';
import 'auth/auth_controller.dart';
import 'auth/auth_service.dart';
import 'auth/token_storage.dart';
import 'core/api_client.dart';
import 'core/config.dart';
import 'dashboard/dashboard_service.dart';
import 'developers/developer_directory_service.dart';
import 'messages/message_service.dart';
import 'notifications/notification_service.dart';
import 'notifications/push_service.dart';
import 'organisation/organisation_profile_service.dart';
import 'offres/developer_offer_service.dart';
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
    required this.developerDirectoryService,
    required this.messageService,
    required this.notificationService,
    required this.dashboardService,
    required this.applicationService,
    required this.organisationApplicationService,
    required this.organisationProfileService,
    required this.developerOfferService,
    required this.pushService,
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
      developerDirectoryService: DeveloperDirectoryService(api),
      messageService: MessageService(api),
      notificationService: NotificationService(api),
      dashboardService: DashboardService(api),
      applicationService: ApplicationService(api),
      organisationApplicationService: OrganisationApplicationService(api),
      organisationProfileService: OrganisationProfileService(api),
      developerOfferService: DeveloperOfferService(api),
      pushService: PushService(api),
    );
  }

  final ApiClient api;
  final AuthService authService;
  final AuthController auth;
  final DeveloperProfileService profileService;
  final OffreService offreService;
  final DeveloperDirectoryService developerDirectoryService;
  final MessageService messageService;
  final NotificationService notificationService;
  final DashboardService dashboardService;
  final ApplicationService applicationService;
  final OrganisationApplicationService organisationApplicationService;
  final OrganisationProfileService organisationProfileService;
  final DeveloperOfferService developerOfferService;
  final PushService pushService;
}
