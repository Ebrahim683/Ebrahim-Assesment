import 'package:ebrahim_assesmnent/features/notices/domain/entities/notice.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice_model.freezed.dart';
part 'notice_model.g.dart';

/// Data model for a notice, decoded from the mock API JSON.
///
/// All fields are nullable so the model can tolerate partial payloads.
/// Convertible to/from the pure domain [Notice] entity.
@freezed
sealed class NoticeModel with _$NoticeModel {
  const factory NoticeModel({
    String? id,
    String? category,
    @JsonKey(name: 'title_en') String? titleEn,
    @JsonKey(name: 'title_bn') String? titleBn,
    @JsonKey(name: 'body_en') String? bodyEn,
    @JsonKey(name: 'body_bn') String? bodyBn,
    @JsonKey(name: 'published_at') DateTime? publishedAt,
    @JsonKey(name: 'is_read') bool? isRead,
    @JsonKey(name: 'attachment_url') String? attachmentUrl,
    @JsonKey(name: 'attachment_label_en') String? attachmentLabelEn,
    @JsonKey(name: 'attachment_label_bn') String? attachmentLabelBn,
  }) = _NoticeModel;

  factory NoticeModel.fromJson(Map<String, dynamic> json) =>
      _$NoticeModelFromJson(json);

  /// Creates a [NoticeModel] from a pure domain [Notice] entity.
  static NoticeModel fromEntity(Notice entity) {
    return NoticeModel(
      id: entity.id,
      category: entity.category,
      titleEn: entity.titleEn,
      titleBn: entity.titleBn,
      bodyEn: entity.bodyEn,
      bodyBn: entity.bodyBn,
      publishedAt: entity.publishedAt,
      isRead: entity.isRead,
      attachmentUrl: entity.attachmentUrl,
      attachmentLabelEn: entity.attachmentLabelEn,
      attachmentLabelBn: entity.attachmentLabelBn,
    );
  }
}

/// Converts a [NoticeModel] to a pure domain [Notice] entity.
///
/// Null model fields fall back to sensible defaults so the domain entity
/// always receives non-null values.
extension NoticeModelToEntity on NoticeModel {
  Notice toEntity() {
    return Notice(
      id: id ?? '',
      category: category ?? '',
      titleEn: titleEn ?? '',
      titleBn: titleBn ?? '',
      bodyEn: bodyEn ?? '',
      bodyBn: bodyBn ?? '',
      publishedAt: publishedAt ?? DateTime(1970),
      isRead: isRead ?? false,
      attachmentUrl: attachmentUrl,
      attachmentLabelEn: attachmentLabelEn,
      attachmentLabelBn: attachmentLabelBn,
    );
  }
}
