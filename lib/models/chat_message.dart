import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  ChatMessage({
    required this.id,
    required this.from,
    required this.to,
    this.text,
    this.imageUrl,
    this.readBy = const <String>[],
    required this.createdAt,
  });

  final String id;
  final String from;
  final String to;
  final String? text;
  final String? imageUrl;
  final List<String> readBy;
  final DateTime createdAt;

  bool get hasImage => imageUrl != null && imageUrl!.trim().isNotEmpty;

  bool isReadBy(String userId) => readBy.contains(userId);

  Map<String, dynamic> toMap() {
    final String safeText = (text ?? '').trim();
    final String safeImageUrl = (imageUrl ?? '').trim();
    return <String, dynamic>{
      "id": id,
      "from": from,
      "to": to,
      "text": safeText,
      "imageUrl": safeImageUrl,
      "createdAt": Timestamp.fromDate(createdAt),
      "participants": <String>[from, to]..sort(),
      "readBy": readBy.isEmpty ? <String>[from] : List<String>.from(readBy),
    };
  }

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    final dynamic ts = map["createdAt"];
    final String from = (map["from"] ?? "").toString();
    final List<dynamic> rawReadBy = (map["readBy"] as List<dynamic>?) ?? <dynamic>[];
    final List<String> readBy = rawReadBy
        .map((dynamic value) => value.toString())
        .where((String value) => value.trim().isNotEmpty)
        .toList();
    return ChatMessage(
      id: (map["id"] ?? "").toString(),
      from: from,
      to: (map["to"] ?? "").toString(),
      text: map["text"]?.toString(),
      imageUrl: map["imageUrl"]?.toString(),
      readBy: readBy.isEmpty ? <String>[from] : readBy,
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }
}
