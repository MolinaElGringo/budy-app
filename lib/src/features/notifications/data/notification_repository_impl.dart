// @author:     Sebastian Diaz
// Purpose:     Maps NotificationRemoteDs DTOs -> MessageNotifVm page result.
// Comments:   Exposes markSeen / markUnseen instead of markRead.
// Date:       04.09.2025
// -----------------------------------------------------------------------------------------

import 'package:application/src/core/domain/entities/page_result.dart';
import 'package:application/src/features/notifications/data/remote/notification_remote_ds.dart';
import 'package:application/src/features/notifications/domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationRemoteDs _remote;
  const NotificationRepositoryImpl(this._remote);

  @override
  Future<PageResult<MessageNotifVm>> fetchPage({required int page}) async {
    final dto = await _remote.fetchPage(page: page);
    final items = dto.items.map((e) {
      return MessageNotifVm(
        id: e.id,
        seen: e.seen,
        postId: e.post.id,
        postTitle: e.post.title,
        postUser: e.post.postUser != null
            ? UserVm(
          id: e.post.postUser!.id,
          username: e.post.postUser!.username,
          picture: e.post.postUser!.picture,
        )
            : null,
        commenterName: e.commentingUser.username,
        commenterPicture: e.commentingUser.picture,
        commentText: e.comment.text,
        timestamp: e.comment.timestamp,
      );
    }).toList(growable: false);

    return PageResult<MessageNotifVm>(
      items: items,
      page: dto.page,
      pageSize: dto.numberPerPage,
      total: dto.totalNotifications,
    );
  }

  @override
  Future<void> markSeen(int notificationId) =>
      _remote.markSeen(notificationId);

  @override
  Future<void> markUnseen(int notificationId) =>
      _remote.markUnseen(notificationId);

  @override
  Future<void> deleteOne(int notificationId) =>
      _remote.deleteOne(notificationId);

  @override
  Future<int> countAll() => _remote.countAll();

  @override
  Future<int> countUnread() => _remote.countUnread();
}
