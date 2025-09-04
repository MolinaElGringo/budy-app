// @author:     Sebastian Diaz
// Purpose:     Remote data source for alarm incidents (Alerts tab).
// Comments:    Ensures IncidentItemDto.id = incident.id (not alarm.id).
// Date:        04.09.2025
// -----------------------------------------------------------------------------------------

import 'package:application/src/core/network/api_client.dart';
import 'package:application/src/core/network/api_client_extensions.dart';

class IncidentRemoteDs {
  const IncidentRemoteDs(this._api);
  final ApiClient _api;

  Future<IncidentPageDto> fetchPage({required int page}) async {
    final map = await _api.getJsonPQ('/user/incident', query: {'page': page});
    return IncidentPageDto.fromJson(map);
  }

  Future<void> markSeen(int id) async {
    if (id >= 0) await _api.postJsonP('/user/incident/$id/seen', const {});
  }

  Future<void> markUnseen(int id) async {
    if (id >= 0) await _api.postJsonP('/user/incident/$id/unseen', const {});
  }

  Future<void> deleteOne(int id) async {
    if (id >= 0) await _api.deleteJsonP('/user/incident/$id');
  }

  Future<int> countAll() async {
    final m = await _api.getJsonP('/user/incident/number');
    return _readCount(m);
  }

  Future<int> countUnread() async {
    final m = await _api.getJsonP('/user/incident/unread');
    return _readCount(m);
  }

  int _readCount(Map<String, dynamic> m) {
    final v = m['number'] ?? m['count'] ?? m['total'] ?? m['value'];
    if (v is num) return v.toInt();
    return int.tryParse('${v ?? ''}') ?? 0;
  }
}

// ---------- DTOs --------------------------------------------------------------

class IncidentPageDto {
  final int page;
  final int numberPerPage;
  final int totalIncidents;
  final List<IncidentItemDto> items;

  const IncidentPageDto({
    required this.page,
    required this.numberPerPage,
    required this.totalIncidents,
    required this.items,
  });

  factory IncidentPageDto.fromJson(Map<String, dynamic> json) {
    final listAny = json['list'] ?? json['incidents'] ?? json['items'] ?? const [];
    final list = (listAny is List) ? listAny : const [];
    return IncidentPageDto(
      page: _asInt(json['page'], 1),
      numberPerPage: _asInt(json['numberPerPage'] ?? json['pageSize'], 10),
      totalIncidents:
      _asInt(json['totalIncidents'] ?? json['total'] ?? json['count'], list.length),
      items: list
          .whereType<Map>()
          .map((e) {
        final incidentMap = e['incident'] ?? e;
        return IncidentItemDto.fromJson(Map<String, dynamic>.from(incidentMap));
      })
          .toList(growable: false),
    );
  }
}

class IncidentItemDto {
  final int id;
  final DateTime? timestamp;
  final bool seen;
  final AlarmLiteDto alarm;

  const IncidentItemDto({
    required this.id,
    required this.timestamp,
    required this.seen,
    required this.alarm,
  });

  factory IncidentItemDto.fromJson(Map<String, dynamic> json) {
    final ts = json['timestamp'] ?? json['created_at'] ?? json['date'];
    DateTime? dt;
    if (ts is String) dt = DateTime.tryParse(ts);
    if (ts is num) dt = DateTime.fromMillisecondsSinceEpoch(ts.toInt());

    final alarmAny = json['alarm'] ?? const {};
    final alarmMap =
    (alarmAny is Map) ? Map<String, dynamic>.from(alarmAny) : <String, dynamic>{};

    return IncidentItemDto(
      id: _asInt(json['id'], -1),
      timestamp: dt,
      seen: (json['seen'] == true) || (json['read'] == true),
      alarm: AlarmLiteDto.fromJson(alarmMap),
    );
  }
}

class AlarmLiteDto {
  final int id;
  final String name;
  final String? severity;
  final double? value;
  final String? alarmType;
  final bool active;
  final String? plantId;
  final String? plantName;
  final MetricDto? metric;

  const AlarmLiteDto({
    required this.id,
    required this.name,
    this.severity,
    this.value,
    this.alarmType,
    required this.active,
    this.plantId,
    this.plantName,
    this.metric,
  });

  factory AlarmLiteDto.fromJson(Map<String, dynamic> json) {
    final metricAny = json['metric'];
    final metric = (metricAny is Map)
        ? MetricDto.fromJson(Map<String, dynamic>.from(metricAny))
        : null;

    return AlarmLiteDto(
      id: _asInt(json['id'], -1),
      name: (json['name'] ?? 'Alarm').toString(),
      severity: (json['severity'] ?? '').toString(),
      value: _asDouble(json['value']),
      alarmType: (json['alarmType'] ?? json['type'] ?? '').toString(),
      active: json['active'] == true,
      plantId: json['plant_id']?.toString() ?? json['plantId']?.toString(),
      plantName: json['plant_name']?.toString(),
      metric: metric,
    );
  }
}

class MetricDto {
  final int id;
  final String? unit;
  final String? metricType;

  const MetricDto({required this.id, this.unit, this.metricType});

  factory MetricDto.fromJson(Map<String, dynamic> json) {
    return MetricDto(
      id: _asInt(json['id'], -1),
      unit: (json['unit'] ?? '').toString().trim().isEmpty
          ? null
          : (json['unit'] as String),
      metricType: (json['metric_type'] ?? json['type'])?.toString(),
    );
  }
}

// ---- helpers
int _asInt(Object? v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse('${v ?? ''}') ?? fallback;
}

double? _asDouble(Object? v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}
