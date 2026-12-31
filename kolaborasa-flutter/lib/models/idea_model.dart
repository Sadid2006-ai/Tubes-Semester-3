import '../core/api_config.dart';
import 'category_model.dart';

int _parseInt(dynamic value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

bool _parseBool(dynamic value) {
  return value == true || value == 1 || value == '1';
}

class IdeaAuthor {
  final int id;
  final String name;

  const IdeaAuthor({
    required this.id,
    required this.name,
  });

  factory IdeaAuthor.fromJson(Map<String, dynamic> json) {
    return IdeaAuthor(
      id: _parseInt(json['id']),
      name: json['name']?.toString() ?? '',
    );
  }
}

class IdeaModel {
  final int id;
  final String title;
  final String location;
  final String summary;
  final String status;
  final int categoryId;
  final CategoryModel? category;
  final int userId;
  final IdeaAuthor? author;
  final String imageUrl;
  final String documentUrl;
  final int likesCount;
  final bool isLiked;
  final bool canEdit;
  final bool canDelete;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const IdeaModel({
    required this.id,
    required this.title,
    required this.location,
    required this.summary,
    required this.status,
    required this.categoryId,
    this.category,
    required this.userId,
    this.author,
    required this.imageUrl,
    required this.documentUrl,
    required this.likesCount,
    required this.isLiked,
    required this.canEdit,
    required this.canDelete,
    this.createdAt,
    this.updatedAt,
  });

  factory IdeaModel.fromJson(Map<String, dynamic> json) {
    return IdeaModel(
      id: _parseInt(json['id']),
      title: json['title']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      summary: json['summary']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Diajukan',
      categoryId: _parseInt(json['category_id']),
      category: json['category'] is Map
          ? CategoryModel.fromJson(Map<String, dynamic>.from(json['category']))
          : null,
      userId: _parseInt(json['user_id']),
      author: json['author'] is Map
          ? IdeaAuthor.fromJson(Map<String, dynamic>.from(json['author']))
          : null,
      imageUrl: ApiConfig.resolveMediaUrl(json['image_url']?.toString() ?? ''),
      documentUrl:
          ApiConfig.resolveMediaUrl(json['document_url']?.toString() ?? ''),
      likesCount: _parseInt(json['likes_count']),
      isLiked: _parseBool(json['is_liked']),
      canEdit: _parseBool(json['can_edit']),
      canDelete: _parseBool(json['can_delete']),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  IdeaModel copyWith({
    String? status,
    int? likesCount,
    bool? isLiked,
  }) {
    return IdeaModel(
      id: id,
      title: title,
      location: location,
      summary: summary,
      status: status ?? this.status,
      categoryId: categoryId,
      category: category,
      userId: userId,
      author: author,
      imageUrl: imageUrl,
      documentUrl: documentUrl,
      likesCount: likesCount ?? this.likesCount,
      isLiked: isLiked ?? this.isLiked,
      canEdit: canEdit,
      canDelete: canDelete,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

class IdeaMeta {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  const IdeaMeta({
    this.currentPage = 1,
    this.lastPage = 1,
    this.perPage = 9,
    this.total = 0,
  });

  factory IdeaMeta.fromJson(Map<String, dynamic> json) {
    return IdeaMeta(
      currentPage: _parseInt(json['current_page'], 1),
      lastPage: _parseInt(json['last_page'], 1),
      perPage: _parseInt(json['per_page'], 9),
      total: _parseInt(json['total']),
    );
  }
}

class PaginatedIdeas {
  final List<IdeaModel> data;
  final IdeaMeta meta;

  const PaginatedIdeas({
    required this.data,
    required this.meta,
  });
}

class LikeResult {
  final int ideaId;
  final int likesCount;
  final bool isLiked;

  const LikeResult({
    required this.ideaId,
    required this.likesCount,
    required this.isLiked,
  });

  factory LikeResult.fromJson(Map<String, dynamic> json) {
    return LikeResult(
      ideaId: _parseInt(json['idea_id']),
      likesCount: _parseInt(json['likes_count']),
      isLiked: _parseBool(json['is_liked']),
    );
  }
}
