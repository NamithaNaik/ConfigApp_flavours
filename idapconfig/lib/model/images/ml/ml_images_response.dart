import 'package:json_annotation/json_annotation.dart';

part 'ml_images_response.g.dart';

@JsonSerializable()
class MLImagesResponse {
  final bool status;
  final String message;
  final MLImagesData data;

  MLImagesResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory MLImagesResponse.fromJson(Map<String, dynamic> json) => _$MLImagesResponseFromJson(json);

  Map<String, dynamic> toJson() => _$MLImagesResponseToJson(this);
}

@JsonSerializable()
class MLImagesData {
  final String measurementLocationName;
  final List<MLImageItem> images;

  MLImagesData({
    required this.measurementLocationName,
    required this.images,
  });

  factory MLImagesData.fromJson(Map<String, dynamic> json) => _$MLImagesDataFromJson(json);

  Map<String, dynamic> toJson() => _$MLImagesDataToJson(this);
}

@JsonSerializable()
class MLImageItem {
  final int attachmentId;
  final String fileName;
  final String filePath;
  final String fileType;
  final String fileURL;
  final String? descriptiveFileName;
  final String? note; // Nullable since it can be null or empty

  MLImageItem({
    required this.attachmentId,
    required this.fileName,
    required this.filePath,
    required this.fileType,
    required this.fileURL,
    this.descriptiveFileName,
    this.note, // Nullable field
  });

  factory MLImageItem.fromJson(Map<String, dynamic> json) => _$MLImageItemFromJson(json);

  Map<String, dynamic> toJson() => _$MLImageItemToJson(this);
}