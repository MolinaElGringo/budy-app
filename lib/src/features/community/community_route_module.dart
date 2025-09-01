// @author:     Sebastian Diaz
// Purpose:     Defines routes for the Community feature.
// Comments:    -
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import '../../app/navigation/route_module.dart';
import '../../app/navigation/routes.dart';
import 'presentation/community_page.dart';
import '../../core/shell/presentation/shell_scaffold.dart';

class CommunityRoutes implements RouteModule {
  @override
  RouteBuilderMap get routes => {
    AppRoutes.community: (_) => const ShellScaffold(
      child: CommunityPage(),
    ),
  };
}
