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
  final String? attachmentLabelEn;
  final String? attachmentLabelBn;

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
    this.attachmentLabelEn,
    this.attachmentLabelBn,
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
    String? attachmentLabelEn,
    String? attachmentLabelBn,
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
      attachmentLabelEn: attachmentLabelEn ?? this.attachmentLabelEn,
      attachmentLabelBn: attachmentLabelBn ?? this.attachmentLabelBn,
    );
  }

  bool get hasAttachment => attachmentUrl != null && attachmentUrl!.isNotEmpty;

  /// Localized attachment label, or `null` when the notice has no label. The
  /// UI supplies the fallback text, because it owns localization.
  String? localizedAttachmentLabel(String langCode) {
    switch (langCode) {
      case 'bn':
        return attachmentLabelBn ?? attachmentLabelEn;
      default:
        return attachmentLabelEn ?? attachmentLabelBn;
    }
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
        other.attachmentUrl == attachmentUrl &&
        other.attachmentLabelEn == attachmentLabelEn &&
        other.attachmentLabelBn == attachmentLabelBn;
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
      attachmentLabelEn,
      attachmentLabelBn,
    );
  }

  @override
  String toString() {
    return 'Notice(id: $id, category: $category, titleEn: $titleEn, isRead: $isRead)';
  }
}
