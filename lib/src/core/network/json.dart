// @author:     Sebastian Diaz
// Purpose:     utility functions for JSON parsing and type conversion.
// Comments:
// Date:        28.08.2025
// -----------------------------------------------------------------------------------------

T? asT<T>(Object? v) => v is T ? v : null;

double? asDouble(Object? v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}
