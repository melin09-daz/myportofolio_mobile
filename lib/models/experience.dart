import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

/// Portfolio experience entry synchronized with the Django REST Framework API.
@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  const Experience({
    required this.title,
    required this.description,
    required this.category,
    this.startMonth,
    this.startYear,
    this.endMonth,
    this.endYear,
    this.isOngoing = false,
    this.logo = '',
    this.id,
    this.periodDisplay = '',
    this.starCount = 0,
    this.isStarred = false,
    this.starredByNames = '',
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;

  @JsonKey(defaultValue: '')
  final String title;

  @JsonKey(defaultValue: '')
  final String description;

  @JsonKey(defaultValue: '')
  final String category;

  final int? startMonth;
  final int? startYear;
  final int? endMonth;
  final int? endYear;

  @JsonKey(defaultValue: false)
  final bool isOngoing;

  @JsonKey(defaultValue: '')
  final String logo;

  @JsonKey(includeToJson: false, defaultValue: '')
  final String periodDisplay;

  @JsonKey(includeToJson: false, defaultValue: 0)
  final int starCount;

  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isStarred;

  @JsonKey(includeToJson: false, defaultValue: '')
  final String starredByNames;

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}
