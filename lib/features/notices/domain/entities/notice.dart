class Notice {
  final String id;
  final String category;
  final String titleEn;
  final String titleBn;
  final String bodyEn;
  final String bodyBn;
  final DateTime publishedAt;
  final bool isRead;
  final String? attachmentUrl;

  const Notice({
    required this.id,
    required this.category,
    required this.titleEn,
    required this.titleBn,
    required this.bodyEn,
    required this.bodyBn,
    required this.publishedAt,
    required this.isRead,
    this.attachmentUrl,
  });

  Notice copyWith({
    String? id,
    String? category,
    String? titleEn,
    String? titleBn,
    String? bodyEn,
    String? bodyBn,
    DateTime? publishedAt,
    bool? isRead,
    String? attachmentUrl,
  }) {
    return Notice(
      id: id ?? this.id,
      category: category ?? this.category,
      titleEn: titleEn ?? this.titleEn,
      titleBn: titleBn ?? this.titleBn,
      bodyEn: bodyEn ?? this.bodyEn,
      bodyBn: bodyBn ?? this.bodyBn,
      publishedAt: publishedAt ?? this.publishedAt,
      isRead: isRead ?? this.isRead,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
    );
  }

  String localizedTitle(String langCode) {
    switch (langCode) {
      case 'bn':
        return titleBn;
      default:
        return titleEn;
    }
  }

  String localizedBody(String langCode) {
    switch (langCode) {
      case 'bn':
        return bodyBn;
      default:
        return bodyEn;
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Notice &&
        other.id == id &&
        other.category == category &&
        other.titleEn == titleEn &&
        other.titleBn == titleBn &&
        other.bodyEn == bodyEn &&
        other.bodyBn == bodyBn &&
        other.publishedAt == publishedAt &&
        other.isRead == isRead &&
        other.attachmentUrl == attachmentUrl;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      category,
      titleEn,
      titleBn,
      bodyEn,
      bodyBn,
      publishedAt,
      isRead,
      attachmentUrl,
    );
  }

  @override
  String toString() {
    return 'Notice(id: $id, category: $category, titleEn: $titleEn, isRead: $isRead)';
  }
}
