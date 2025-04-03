import 'package:json_annotation/json_annotation.dart';

part 'asset_images_response.g.dart';

@JsonSerializable()
class AssetImagesResponse {
  final bool status;
  final String message;
  final AssetImagesData data;

  AssetImagesResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory AssetImagesResponse.fromJson(Map<String, dynamic> json) => _$AssetImagesResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AssetImagesResponseToJson(this);
}

@JsonSerializable()
class AssetImagesData {
  final String assetName;
  final List<ImageItem> images;

  AssetImagesData({
    required this.assetName,
    required this.images,
  });

  factory AssetImagesData.fromJson(Map<String, dynamic> json) => _$AssetImagesDataFromJson(json);

  Map<String, dynamic> toJson() => _$AssetImagesDataToJson(this);
}

@JsonSerializable()
class ImageItem {
  final int attachmentId;
  final String fileName;
  final String filePath;
  final String fileType;
  final String fileURL;
  final int equipmentId;
  final String assetName;
  final String equipmentFileName;
  final String? note; // Nullable since it can be null or empty

  ImageItem({
    required this.attachmentId,
    required this.fileName,
    required this.filePath,
    required this.fileType,
    required this.fileURL,
    required this.equipmentId,
    required this.assetName,
    required this.equipmentFileName,
    this.note, // Nullable field
  });

  factory ImageItem.fromJson(Map<String, dynamic> json) => _$ImageItemFromJson(json);

  Map<String, dynamic> toJson() => _$ImageItemToJson(this);
}