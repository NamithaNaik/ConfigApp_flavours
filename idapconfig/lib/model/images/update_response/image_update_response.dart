import 'package:json_annotation/json_annotation.dart';

part 'image_update_response.g.dart';

@JsonSerializable()
class ImageUpdateResponse {
  final String filename;
  final String filepath;
  final int size;
  final String created;
  final String fileurl;
  final int id;
  final String type;
  final String? updated;

  ImageUpdateResponse({
    required this.filename,
    required this.filepath,
    required this.size,
    required this.created,
    required this.fileurl,
    required this.id,
    required this.type,
    this.updated,
  });

  // Factory constructor to create an instance from JSON
  factory ImageUpdateResponse.fromJson(Map<String, dynamic> json) => _$ImageUpdateResponseFromJson(json);

  // Method to convert an instance to JSON
  Map<String, dynamic> toJson() => _$ImageUpdateResponseToJson(this);
}
