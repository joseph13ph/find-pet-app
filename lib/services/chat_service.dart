import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:find_pet/models/chat_message.dart';

class ConversationPreview {
  ConversationPreview({
    required this.otherUser,
    required this.lastMessage,
    required this.unreadCount,
  });

  final String otherUser;
  final ChatMessage lastMessage;
  final int unreadCount;
}

class ChatService {
  ChatService(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _messages =>
      _firestore.collection("messages");

  Stream<List<ConversationPreview>> streamConversationsFor(String me) {
    return _messages
        .where("participants", arrayContains: me)
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> snapshot) {
      final Map<String, ChatMessage> latestByOther = <String, ChatMessage>{};
      final Map<String, int> unreadByOther = <String, int>{};

      for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
          in snapshot.docs) {
        final ChatMessage msg = ChatMessage.fromMap(doc.data());
        final String other = msg.from == me ? msg.to : msg.from;
        if (msg.to == me && !msg.isReadBy(me)) {
          unreadByOther[other] = (unreadByOther[other] ?? 0) + 1;
        }
        final ChatMessage? previous = latestByOther[other];
        if (previous == null || msg.createdAt.isAfter(previous.createdAt)) {
          latestByOther[other] = msg;
        }
      }

      final List<ConversationPreview> previews = latestByOther.entries
          .map(
            (MapEntry<String, ChatMessage> e) => ConversationPreview(
              otherUser: e.key,
              lastMessage: e.value,
              unreadCount: unreadByOther[e.key] ?? 0,
            ),
          )
          .toList();

      previews.sort(
        (ConversationPreview a, ConversationPreview b) =>
            b.lastMessage.createdAt.compareTo(a.lastMessage.createdAt),
      );
      return previews;
    });
  }

  Stream<List<ChatMessage>> streamConversation({
    required String userA,
    required String userB,
  }) {
    final List<String> participants = <String>[userA, userB]..sort();
    return _messages
        .where("participants", isEqualTo: participants)
        .snapshots()
        .map(
      (QuerySnapshot<Map<String, dynamic>> snapshot) {
        final List<ChatMessage> list = snapshot.docs
            .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
          return ChatMessage.fromMap(doc.data());
        }).toList();
        
        // Ordenamos localmente para evitar el error de índice compuesto de Firestore
        list.sort((ChatMessage a, ChatMessage b) => a.createdAt.compareTo(b.createdAt));
        return list;
      },
    );
  }

  Future<void> markConversationAsRead({
    required String me,
    required String otherUser,
  }) async {
    final List<String> participants = <String>[me, otherUser]..sort();
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _messages
        .where("participants", isEqualTo: participants)
        .get();

    final WriteBatch batch = _firestore.batch();
    bool hasChanges = false;

    for (final QueryDocumentSnapshot<Map<String, dynamic>> doc in snapshot.docs) {
      final ChatMessage message = ChatMessage.fromMap(doc.data());
      if (message.to == me && !message.isReadBy(me)) {
        batch.update(doc.reference, <String, dynamic>{
          'readBy': FieldValue.arrayUnion(<String>[me]),
        });
        hasChanges = true;
      }
    }

    if (hasChanges) {
      await batch.commit();
    }
  }

  Future<void> sendMessage({
    required String from,
    required String to,
    String? text,
    String? imageUrl,
  }) async {
    final String safeText = (text ?? '').trim();
    final String safeImageUrl = (imageUrl ?? '').trim();
    if (safeText.isEmpty && safeImageUrl.isEmpty) {
      return;
    }

    final String id = DateTime.now().microsecondsSinceEpoch.toString();
    final ChatMessage msg = ChatMessage(
      id: id,
      from: from,
      to: to,
      text: safeText,
      imageUrl: safeImageUrl,
      readBy: <String>[from],
      createdAt: DateTime.now(),
    );
    await _messages.doc(id).set(msg.toMap());
  }

  Future<void> updateMessage({
    required String messageId,
    required String newText,
  }) async {
    await _messages.doc(messageId).update(<String, dynamic>{
      'text': newText.trim(),
      'editedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  Future<void> deleteMessage({required String messageId}) async {
    await _messages.doc(messageId).delete();
  }
}
