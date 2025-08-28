// Small helpers to keep parsing tidy and null-safe.

T? asT<T>(Object? v) => v is T ? v : null;

double? asDouble(Object? v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}
