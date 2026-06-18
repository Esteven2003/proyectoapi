class DigestModel {
  final String id;
  final String title;
  final String originalContent;
  final String summary;
  final List<String> keyPoints;
  final String category;
  final DateTime createdAt;
  final bool isPendingSync;

  DigestModel({
    required this.id,
    required this.title,
    required this.originalContent,
    required this.summary,
    required this.keyPoints,
    required this.category,
    required this.createdAt,
    this.isPendingSync = false,
  });

  // Convert model to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'originalContent': originalContent,
      'summary': summary,
      'keyPoints': keyPoints,
      'category': category,
      'createdAt': createdAt.toIso8601String(),
      'isPendingSync': isPendingSync,
    };
  }

  // Create model from JSON
  factory DigestModel.fromJson(Map<String, dynamic> json) {
    return DigestModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      originalContent: json['originalContent'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      keyPoints: json['keyPoints'] != null
          ? List<String>.from(json['keyPoints'] as Iterable)
          : [],
      category: json['category'] as String? ?? 'General',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      isPendingSync: json['isPendingSync'] as bool? ?? false,
    );
  }

  // Factory constructor for mock/initial data
  factory DigestModel.empty() {
    return DigestModel(
      id: '',
      title: '',
      originalContent: '',
      summary: '',
      keyPoints: [],
      category: 'General',
      createdAt: DateTime.now(),
      isPendingSync: false,
    );
  }

  // Copy with updates
  DigestModel copyWith({
    String? id,
    String? title,
    String? originalContent,
    String? summary,
    List<String>? keyPoints,
    String? category,
    DateTime? createdAt,
    bool? isPendingSync,
  }) {
    return DigestModel(
      id: id ?? this.id,
      title: title ?? this.title,
      originalContent: originalContent ?? this.originalContent,
      summary: summary ?? this.summary,
      keyPoints: keyPoints ?? this.keyPoints,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      isPendingSync: isPendingSync ?? this.isPendingSync,
    );
  }
}
