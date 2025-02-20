// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset_images_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AssetImagesResponse _$AssetImagesResponseFromJson(Map<String, dynamic> json) =>
    AssetImagesResponse(
      status: json['status'] as bool,
      message: json['message'] as String,
      data: AssetImagesData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AssetImagesResponseToJson(
        AssetImagesResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'message': instance.message,
      'data': instance.data,
    };

AssetImagesData _$AssetImagesDataFromJson(Map<String, dynamic> json) =>
    AssetImagesData(
      assetName: json['assetName'] as String,
      images: (json['images'] as List<dynamic>)
          .map((e) => ImageItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$AssetImagesDataToJson(AssetImagesData instance) =>
    <String, dynamic>{
      'assetName': instance.assetName,
      'images': instance.images,
    };

ImageItem _$ImageItemFromJson(Map<String, dynamic> json) => ImageItem(
      attachmentId: (json['attachmentId'] as num).toInt(),
      fileName: json['fileName'] as String,
      filePath: json['filePath'] as String,
      fileType: json['fileType'] as String,
      fileURL: json['fileURL'] as String,
      equipmentId: (json['equipmentId'] as num).toInt(),
      assetName: json['assetName'] as String,
      equipmentFileName: json['equipmentFileName'] as String,
      note: json['note'] as String?,
    );

Map<String, dynamic> _$ImageItemToJson(ImageItem instance) => <String, dynamic>{
      'attachmentId': instance.attachmentId,
      'fileName': instance.fileName,
      'filePath': instance.filePath,
      'fileType': instance.fileType,
      'fileURL': instance.fileURL,
      'equipmentId': instance.equipmentId,
      'assetName': instance.assetName,
      'equipmentFileName': instance.equipmentFileName,
      'note': instance.note,
    };
