// @author:     Sebastian Diaz
// Purpose:     Remote data source for Community feature.
// Comments:    Adds updateComment() and deleteComment() for CRUD on comments.
// Date:        03.09.2025
// -----------------------------------------------------------------------------------------

import 'dart:convert';
import 'dart:typed_data';

import 'package:application/src/core/network/api_client.dart';
import 'package:application/src/core/network/api_client_extensions.dart';

import 'dto/post_dto.dart';
import 'dto/post_detail_dto.dart';
import 'dto/comment_dto.dart';

class PostRemoteDs {
  final ApiClient _client;
  const PostRemoteDs(this._client);

  // ---------- FEED + POSTS ----------

  /// GET /community/posts?page=1
  Future<FeedPageDto> fetchPage({required int page}) async {
    final map = await _client.getJsonPQ('/community/posts', query: {'page': page});

    final postsRaw = map['posts'] ?? map['items'] ?? const <dynamic>[];
    final postsJson = (postsRaw is List) ? postsRaw : const <dynamic>[];

    final items = postsJson
        .map((e) => PostDto.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(growable: false);

    final pageSize =
        ((map['pagesize'] ?? map['pageSize'] ?? map['page_size']) as num?)?.toInt() ?? 10;

    final total =
        ((map['total_number_posts'] ?? map['totalPosts'] ?? map['total']) as num?)?.toInt() ??
            items.length;

    final pageValue = (map['page'] is num) ? (map['page'] as num).toInt() : page;

    return FeedPageDto(
      page: pageValue,
      pageSize: pageSize,
      totalPosts: total,
      items: items,
    );
  }

  /// GET /community/posts/{postId}
  Future<PostDetailDto> fetchDetail({required String postId}) async {
    final map = await _client.getJsonP('/community/posts/$postId');
    return PostDetailDto.fromJson(Map<String, dynamic>.from(map));
  }

  /// GET comments (fallbacks supported)
  Future<List<CommentDto>> fetchCommentsForPost({required String postId}) async {
    List<CommentDto> _parse(dynamic res) {
      if (res is List) {
        return res
            .map((e) => CommentDto.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(growable: false);
      }
      if (res is Map) {
        final map = Map<String, dynamic>.from(res);
        final raw = map['comments'] ?? map['Comments'] ?? map['items'];
        if (raw is List) {
          return raw
              .map((e) => CommentDto.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList(growable: false);
        }
      }
      return const <CommentDto>[];
    }

    try {
      final r1 = await _client.getJsonP('/community/posts/$postId/comments');
      final parsed = _parse(r1);
      if (parsed.isNotEmpty) return parsed;
    } catch (_) {}

    try {
      final r2 = await _client.getJsonPQ('/community/comments', query: {'postId': postId});
      final parsed = _parse(r2);
      if (parsed.isNotEmpty) return parsed;
    } catch (_) {}

    return const <CommentDto>[];
  }

  // ---------- COMMENTS CRUD ----------

  /// POST /community/posts/{postId}/comments
  Future<CommentDto> createComment({
    required String postId,
    required String text,
    String? responseId,
  }) async {
    final body = <String, dynamic>{
      'text': text,
      if (responseId != null && responseId.isNotEmpty) 'response_id': int.tryParse(responseId),
    };

    if (body['response_id'] == null) {
      body.remove('response_id');
    }

    final map = await _client.postJsonP('/community/posts/$postId/comments', body);
    return CommentDto.fromJson(Map<String, dynamic>.from(map));
  }

  /// POST /community/posts/{postId}/comments/{commentId}
  /// Updates one of *my* comments.
  Future<CommentDto> updateComment({
    required String postId,
    required String commentId,
    required String text,
  }) async {
    final body = <String, dynamic>{'text': text};
    final map = await _client.postJsonP('/community/posts/$postId/comments/$commentId', body);
    return CommentDto.fromJson(Map<String, dynamic>.from(map));
  }

  /// DELETE /community/posts/{postId}/comments/{commentId}
  Future<void> deleteComment({
    required String postId,
    required String commentId,
  }) async {
    await _client.deleteJsonP('/community/posts/$postId/comments/$commentId');
  }

  // ---------- CREATE POST ----------

  Future<PostDetailDto> createPost({
    String? title,
    required String content,
    Uint8List? imageBytes,
    String? imageMimeType,
    String? imageDataUrl,
    int? plantId,
  }) async {
    String? img = imageDataUrl?.trim();
    if ((img == null || img.isEmpty) && imageBytes != null && imageBytes.isNotEmpty) {
      final mime = (imageMimeType == null || imageMimeType.isEmpty) ? 'image/jpeg' : imageMimeType;
      img = 'data:$mime;base64,${base64Encode(imageBytes)}';
    }

    final body = <String, dynamic>{
      if (title != null && title.trim().isNotEmpty) 'title': title.trim(),
      'content': content,
      if (img != null && img.isNotEmpty) 'image': img,
      if (plantId != null) 'plant_id': plantId,
    };

    final map = await _client.postJsonP('/community/posts', body);
    return PostDetailDto.fromJson(Map<String, dynamic>.from(map));
  }

  // ---------- MY PLANTS ----------

  Future<List<PlantRefDto>> fetchMyPlantsLight() async {
    final res = await _client.getJsonListP('/plants/lightList');
    return res
        .whereType<Map>()
        .map((e) => PlantRefDto.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
  }
}

// ---------- Page envelope for feed ----------

class FeedPageDto {
  final int page;
  final int pageSize;
  final int totalPosts;
  final List<PostDto> items;

  const FeedPageDto({
    required this.page,
    required this.pageSize,
    required this.totalPosts,
    required this.items,
  });

  int get totalPages {
    if (pageSize <= 0) return 1;
    final t = (totalPosts / pageSize).ceil();
    return t < 1 ? 1 : t;
  }

  bool get hasNext => page < totalPages;
}

class PlantRefDto {
  final int id;
  final String name;
  const PlantRefDto({required this.id, required this.name});

  factory PlantRefDto.fromJson(Map<String, dynamic> json) {
    return PlantRefDto(
      id: (json['id'] as num).toInt(),
      name: (json['name'] ?? '').toString(),
    );
  }
}
