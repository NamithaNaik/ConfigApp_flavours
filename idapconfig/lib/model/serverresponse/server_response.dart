import 'package:json_annotation/json_annotation.dart';

part 'server_response.g.dart';

@JsonSerializable()
class ServerResponse {
  @JsonKey(name: 'responseMessage')
  final ResponseMessage responseMessage;

  @JsonKey(name: 'successful')
  final bool successful;

  ServerResponse({
    required this.responseMessage,
    required this.successful,
  });

  factory ServerResponse.fromJson(Map<String, dynamic> json) => _$ServerResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ServerResponseToJson(this);
}

@JsonSerializable()
class ResponseMessage {
  @JsonKey(name: 'message')
  final List<Message> message;

  ResponseMessage({
    required this.message,
  });

  factory ResponseMessage.fromJson(Map<String, dynamic> json) => _$ResponseMessageFromJson(json);

  Map<String, dynamic> toJson() => _$ResponseMessageToJson(this);
}

@JsonSerializable()
class Message {
  @JsonKey(name: 'message')
  final String message;

  @JsonKey(name: 'messageCode')
  final String messageCode;

  Message({
    required this.message,
    required this.messageCode,
  });

  factory Message.fromJson(Map<String, dynamic> json) => _$MessageFromJson(json);

  Map<String, dynamic> toJson() => _$MessageToJson(this);
}