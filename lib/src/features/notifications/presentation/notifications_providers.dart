// @author:     Sebastian Diaz
// Purpose:     Riverpod providers for Notifications (Messages & Alerts).
// Comments:    Repos are built over the shared ApiClient; pages + counts exposed.
// Date:        03.09.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:application/src/app/app_providers.dart'; // apiClientProvider
import 'package:application/src/core/network/api_client.dart';
import 'package:application/src/core/domain/entities/page_result.dart';

import 'package:application/src/features/notifications/data/remote/notification_remote_ds.dart';
import 'package:application/src/features/notifications/data/remote/incident_remote_ds.dart';
import 'package:application/src/features/notifications/data/notification_repository_impl.dart';
import 'package:application/src/features/notifications/data/incident_repository_impl.dart';
import 'package:application/src/features/notifications/domain/repositories/notification_repository.dart';
import 'package:application/src/features/notifications/domain/repositories/incident_repository.dart';

// ---- Remote DS ---------------------------------------------------------------

final _apiProvider = Provider<ApiClient>((ref) => ref.watch(apiClientProvider));

final notificationRemoteDsProvider = Provider<NotificationRemoteDs>(
      (ref) => NotificationRemoteDs(ref.watch(_apiProvider)),
);

final incidentRemoteDsProvider = Provider<IncidentRemoteDs>(
      (ref) => IncidentRemoteDs(ref.watch(_apiProvider)),
);

// ---- Repositories ------------------------------------------------------------

final notificationRepositoryProvider = Provider<NotificationRepository>(
      (ref) => NotificationRepositoryImpl(ref.watch(notificationRemoteDsProvider)),
);

final incidentRepositoryProvider = Provider<IncidentRepository>(
      (ref) => IncidentRepositoryImpl(ref.watch(incidentRemoteDsProvider)),
);

// ---- Page data (1-based pages) ----------------------------------------------

final messagesPageProvider =
FutureProvider.family<PageResult<MessageNotifVm>, int>(
      (ref, page) => ref.watch(notificationRepositoryProvider).fetchPage(page: page),
);

final alertsPageProvider =
FutureProvider.family<PageResult<AlertIncidentVm>, int>(
      (ref, page) => ref.watch(incidentRepositoryProvider).fetchPage(page: page),
);

// ---- Counts for badges -------------------------------------------------------

final unreadMessagesCountProvider = FutureProvider<int>(
      (ref) => ref.watch(notificationRepositoryProvider).countUnread(),
);

final unreadAlertsCountProvider = FutureProvider<int>(
      (ref) => ref.watch(incidentRepositoryProvider).countUnread(),
);
