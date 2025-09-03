// @author:     Sebastian Diaz
// Purpose:     Repository contract + VM for Messages (comment notifications).
// Comments:   Includes markSeen/markUnseen.
// Date:       04.09.2025
// -----------------------------------------------------------------------------------------

import 'package:application/src/core/domain/entities/page_result.dart';

/// VM for one "message" notification (a comment on a post).
class MessageNotifVm {
  final int id;
  final bool seen;
  final int postId;
  final String? postTitle;
  final UserVm? postUser;
  final String commenterName;
  final String? commenterPicture;
  final String commentText;
  final DateTime? timestamp;

  const MessageNotifVm({
    required this.id,
    required this.seen,
    required this.postId,
    required this.postTitle,
    required this.postUser,
    required this.commenterName,
    required this.commenterPicture,
    required this.commentText,
    required this.timestamp,
  });
}

abstract class NotificationRepository {
  Future<PageResult<MessageNotifVm>> fetchPage({required int page});
  Future<void> markSeen(int notificationId);
  Future<void> markUnseen(int notificationId);
  Future<void> deleteOne(int notificationId);
  Future<int> countAll();
  Future<int> countUnread();
}

class UserVm {
  final int id;
  final String username;
  final String? picture;

  const UserVm({required this.id, required this.username, this.picture});
}
