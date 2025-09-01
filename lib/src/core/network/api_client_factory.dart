// @author:     Sebastian Diaz
// Purpose:     Build a configured ApiClient (baseUrl + optional bearer).
// Comments:    Reads AppConfig; accepts an external token provider.
// Date:        30.08.2025
// -----------------------------------------------------------------------------------------


import 'package:application/src/app/app_config.dart';
import 'package:application/src/core/network/api_client.dart';

typedef TokenProvider = String? Function();

class ApiClientFactory {
  static ApiClient create({TokenProvider? tokenProvider}) {
    final api = ApiClient(baseUrl: AppConfig.i.baseUrl);

    if (!AppConfig.i.skipAuth) {
      final token = (tokenProvider?.call() ?? AppConfig.i.mockToken).trim();
      if (token.isNotEmpty) {
        api.setBearer(token);
      }
    }
    return api;
  }
}
