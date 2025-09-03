// @author:     Sebastian Diaz
// Purpose:     DTOs for GET /community/posts (paged list).
// Comments:    Matches Swagger exactly; tolerant to "placeholder" images.
// Date:        01.09.2025
// -----------------------------------------------------------------------------------------

class PostListDto {
  final int page;
  final int pageSize;
  final int totalNumberPosts;
  final List<PostItemDto> posts;

  PostListDto({
    required this.page,
    required this.pageSize,
    required this.totalNumberPosts,
    required this.posts,
  });

  factory PostListDto.fromJson(Map<String, dynamic> json) {
    return PostListDto(
      page: (json['page'] ?? 1) as int,
      pageSize: (json['pagesize'] ?? json['pageSize'] ?? 10) as int,
      totalNumberPosts: (json['total_number_posts'] ?? json['totalNumberPosts'] ?? 0) as int,
      posts: (json['posts'] as List? ?? const [])
          .map((e) => PostItemDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class PostItemDto {
  final int id;
  final _UserListDto user;
  final String content;
  final String? image;
  final int? plantId;
  final DateTime? timestamp;

  PostItemDto({
    required this.id,
    required this.user,
    required this.content,
    this.image,
    this.plantId,
    this.timestamp,
  });

  factory PostItemDto.fromJson(Map<String, dynamic> json) {
    return PostItemDto(
      id: (json['id'] as num).toInt(),
      user: _UserListDto.fromJson(json['user'] as Map<String, dynamic>),
      content: (json['content'] ?? json['caption'] ?? '').toString(),
      image: (json['image'] as String?)?.trim(),
      plantId: (json['plant_id'] ?? json['plantId']) as int?,
      timestamp: json['timestamp'] != null ? DateTime.tryParse(json['timestamp'].toString()) : null,
    );
  }
}

class _UserListDto {
  final int id;
  final String name;              // list uses "name"
  final String? profilePicture;   // list uses "profile_picture"

  _UserListDto({
    required this.id,
    required this.name,
    this.profilePicture,
  });

  factory _UserListDto.fromJson(Map<String, dynamic> json) {
    return _UserListDto(
      id: (json['id'] as num).toInt(),
      name: (json['name'] ?? json['username'] ?? '').toString(),
      profilePicture: (json['profile_picture'] ?? json['picture']) as String?,
    );
  }
}
