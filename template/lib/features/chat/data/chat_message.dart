import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat_message.freezed.dart';
part 'chat_message.g.dart';

enum MessageStatus { sending, sent, delivered, read, failed }

enum MessageType { text, image, file, system }

@freezed
abstract class ChatMessage with _$ChatMessage {
  const factory ChatMessage({
    required String id,
    required String roomId,
    required String senderId,
    required String content,
    required DateTime sentAt,
    @Default(MessageStatus.sent) MessageStatus status,
    @Default(MessageType.text) MessageType type,
  }) = _ChatMessage;

  factory ChatMessage.fromJson(Map<String, dynamic> json) =>
      _$ChatMessageFromJson(json);
}
