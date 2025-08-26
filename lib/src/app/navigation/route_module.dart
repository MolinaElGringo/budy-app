import 'package:flutter/material.dart';

typedef RouteBuilderMap = Map<String, WidgetBuilder>;

/// Contrat : each feature expose his routes.
abstract class RouteModule {
  RouteBuilderMap get routes;
}
