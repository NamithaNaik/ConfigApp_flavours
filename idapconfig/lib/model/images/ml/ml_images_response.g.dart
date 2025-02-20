// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ml_images_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MLImagesResponse _$MLImagesResponseFromJson(Map<String, dynamic> json) =>
    MLImagesResponse(
      status: json['status'] as bool,
      message: json['message'] as String,
      data: MLImagesData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$MLImagesResponseToJson(MLImagesResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'message': instance.message,
      'data': instance.data,
    };

MLImagesData _$MLImagesDataFromJson(Map<String, dynamic> json) => MLImagesData(
      measurementLocationName: json['measurementLocationName'] as String,
      images: (json['images'] as List<dynamic>)
          .map((e) => MLImageItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$MLImagesDataToJson(MLImagesData instance) =>
    <String, dynamic>{
      'measurementLocationName': instance.measurementLocationName,
      'images': instance.images,
    };

MLImageItem _$MLImageItemFromJson(Map<String, dynamic> json) => MLImageItem(
      attachmentId: (json['attachmentId'] as num).toInt(),
      fileName: json['fileName'] as String,
      filePath: json['filePath'] as String,
      fileType: json['fileType'] as String,
      fileURL: json['fileURL'] as String,
      descriptiveFileName: json['descriptiveFileName'] as String?,
      note: json['note'] as String?,
    );

Map<String, dynamic> _$MLImageItemToJson(MLImageItem instance) =>
    <String, dynamic>{
      'attachmentId': instance.attachmentId,
      'fileName': instance.fileName,
      'filePath': instance.filePath,
      'fileType': instance.fileType,
      'fileURL': instance.fileURL,
      'descriptiveFileName': instance.descriptiveFileName,
      'note': instance.note,
    };
