// @author:     Sebastian Diaz
// Purpose:     Remote data source for comment notifications (Messages tab).
// Comments:    Ensures NotificationItemDto.id = notification.id (not comment.id).
// Date:        04.09.2025
// -----------------------------------------------------------------------------------------

import 'package:application/src/core/network/api_client.dart';
import 'package:application/src/core/network/api_client_extensions.dart';

class NotificationRemoteDs {
  const NotificationRemoteDs(this._api);
  final ApiClient _api;

  Future<NotificationPageDto> fetchPage({required int page}) async {
    final map = await _api.getJsonPQ('/user/notif', query: {'page': page});
    return NotificationPageDto.fromJson(map);
  }

  Future<void> markSeen(int id) async {
    if (id >= 0) await _api.postJsonP('/user/notif/$id', const {});
  }

  Future<void> markUnseen(int id) async {
    if (id >= 0) await _api.postJsonP('/user/notif/$id/unseen', const {});
  }

  Future<void> deleteOne(int id) async {
    if (id >= 0) await _api.deleteJsonP('/user/notif/$id');
  }

  Future<int> countAll() async {
    final m = await _api.getJsonP('/user/notif/number');
    return _readCount(m);
  }

  Future<int> countUnread() async {
    final m = await _api.getJsonP('/user/notif/unread');
    return _readCount(m);
  }

  int _readCount(Map<String, dynamic> m) {
    final v = m['number'] ?? m['count'] ?? m['total'] ?? m['value'];
    if (v is num) return v.toInt();
    return int.tryParse('${v ?? ''}') ?? 0;
  }
}

// ---------- DTOs --------------------------------------------------------------

class NotificationPageDto {
  final int page;
  final int numberPerPage;
  final int totalNotifications;
  final List<NotificationItemDto> items;

  const NotificationPageDto({
    required this.page,
    required this.numberPerPage,
    required this.totalNotifications,
    required this.items,
  });

  factory NotificationPageDto.fromJson(Map<String, dynamic> json) {
    final listAny = json['notifications'] ?? json['items'] ?? const [];
    final list = (listAny is List) ? listAny : const [];
    return NotificationPageDto(
      page: _asInt(json['page'], 1),
      numberPerPage: _asInt(json['numberPerPage'] ?? json['pageSize'], 10),
      totalNotifications:
      _asInt(json['totalNotifications'] ?? json['total'], list.length),
      items: list
          .whereType<Map>()
          .map((e) =>
          NotificationItemDto.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
    );
  }
}

class NotificationItemDto {
  final int id;
  final bool seen;
  final NotifUserDto commentingUser;
  final NotifPostDto post;
  final NotifCommentDto comment;

  const NotificationItemDto({
    required this.id,
    required this.seen,
    required this.commentingUser,
    required this.post,
    required this.comment,
  });

  factory NotificationItemDto.fromJson(Map<String, dynamic> json) {
    final cu = Map<String, dynamic>.from(
        (json['commentingUser'] ?? json['user'] ?? const {}) as Map);
    final p = Map<String, dynamic>.from((json['post'] ?? const {}) as Map);
    final c = Map<String, dynamic>.from((json['comment'] ?? const {}) as Map);

    return NotificationItemDto(
      id: _asInt(json['id'], -1),
      seen: (json['seen'] == true) || (json['read'] == true),
      commentingUser: NotifUserDto.fromJson(cu),
      post: NotifPostDto.fromJson(p),
      comment: NotifCommentDto.fromJson(c),
    );
  }
}

class NotifUserDto {
  final int id;
  final String username;
  final String? picture;

  const NotifUserDto({required this.id, required this.username, this.picture});

  factory NotifUserDto.fromJson(Map<String, dynamic> json) {
    final rawPic =
    (json['profile_picture'] ?? json['picture'] ?? json['avatar'] ?? '')
        .toString();
    final pic = rawPic.isEmpty || rawPic == 'placeholder' ? null : rawPic;
    final name = (json['username'] ?? json['name'] ?? '').toString();
    return NotifUserDto(
      id: _asInt(json['id'], -1),
      username: name,
      picture: pic,
    );
  }
}

class NotifPostDto {
  final int id;
  final String? title;
  final NotifUserDto? postUser;

  const NotifPostDto({required this.id, this.title, this.postUser});

  factory NotifPostDto.fromJson(Map<String, dynamic> json) {
    final t = json['title']?.toString().trim();
    final title = (t == null || t.isEmpty) ? null : t;
    final puAny = json['postUser'];
    final pu = (puAny is Map)
        ? NotifUserDto.fromJson(Map<String, dynamic>.from(puAny))
        : null;
    return NotifPostDto(
      id: _asInt(json['id'], -1),
      title: title,
      postUser: pu,
    );
  }
}

class NotifCommentDto {
  final int id;
  final String text;
  final DateTime? timestamp;

  const NotifCommentDto(
      {required this.id, required this.text, this.timestamp});

  factory NotifCommentDto.fromJson(Map<String, dynamic> json) {
    final ts = json['timestamp'] ?? json['created_at'] ?? json['date'];
    DateTime? dt;
    if (ts is String) dt = DateTime.tryParse(ts);
    if (ts is num) dt = DateTime.fromMillisecondsSinceEpoch(ts.toInt());
    final content =
    (json['text'] ?? json['content'] ?? json['message'] ?? '').toString();
    return NotifCommentDto(
      id: _asInt(json['id'], -1),
      text: content,
      timestamp: dt,
    );
  }
}

// ---- helpers
int _asInt(Object? v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse('${v ?? ''}') ?? fallback;
}
