// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'image_upload_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ImageUploadResponse _$ImageUploadResponseFromJson(Map<String, dynamic> json) =>
    ImageUploadResponse(
      filename: json['filename'] as String,
      filepath: json['filepath'] as String,
      size: (json['size'] as num).toInt(),
      created: json['created'] as String,
      fileurl: json['fileurl'] as String,
      id: (json['id'] as num).toInt(),
      type: json['type'] as String,
      updated: json['updated'] as String?,
    );

Map<String, dynamic> _$ImageUploadResponseToJson(
        ImageUploadResponse instance) =>
    <String, dynamic>{
      'filename': instance.filename,
      'filepath': instance.filepath,
      'size': instance.size,
      'created': instance.created,
      'fileurl': instance.fileurl,
      'id': instance.id,
      'type': instance.type,
      'updated': instance.updated,
    };
