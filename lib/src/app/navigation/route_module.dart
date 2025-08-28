// @author:     Sebastian Diaz
// Purpose:     Defines the contract for modular route definition.
// Comments:    Each feature exposes its own route map via RouteModule.
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';

/// Map alias for named routes to widgets builders.
typedef RouteBuilderMap = Map<String, WidgetBuilder>;

/// Contract for route modules (e.g. auth, settings, etc.).
/// Each module should expose a map of routes it handles.
///
/// Shell-related pages (garden, community, etc.) should NOT be included here.
abstract class RouteModule {
  RouteBuilderMap get routes;
}
