import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:find_pet/models/chat_message.dart';
import 'package:find_pet/services/auth_service.dart';
import 'package:find_pet/services/chat_presence.dart';
import 'package:find_pet/services/notification_service.dart';
import 'package:find_pet/services/push_token_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Escucha mensajes entrantes y muestra notificaciones en el celular.
class MessageNotificationBridge extends StatefulWidget {
  const MessageNotificationBridge({super.key, required this.child});

  final Widget child;

  @override
  State<MessageNotificationBridge> createState() => _MessageNotificationBridgeState();
}

class _MessageNotificationBridgeState extends State<MessageNotificationBridge>
    with WidgetsBindingObserver {
  final Set<String> _seenMessageIds = <String>{};
  bool _ready = false;
  AppLifecycleState _lifecycle = AppLifecycleState.resumed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycle = state;
  }

  @override
  Widget build(BuildContext context) {
    final String me = context.watch<AuthService>().messagingFromId;

    if (me.isEmpty) {
      return widget.child;
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('messages')
          .where('participants', arrayContains: me)
          .snapshots(),
      builder: (
        BuildContext context,
        AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot,
      ) {
        if (snapshot.hasData) {
          _handleSnapshot(me, snapshot.data!);
        }
        return widget.child;
      },
    );
  }

  void _handleSnapshot(String me, QuerySnapshot<Map<String, dynamic>> snapshot) {
    if (!_ready) {
      for (final QueryDocumentSnapshot<Map<String, dynamic>> doc in snapshot.docs) {
        _seenMessageIds.add(doc.id);
      }
      _ready = true;
      _syncPushToken(me);
      return;
    }

    for (final QueryDocumentSnapshot<Map<String, dynamic>> doc in snapshot.docs) {
      if (_seenMessageIds.contains(doc.id)) {
        continue;
      }
      _seenMessageIds.add(doc.id);

      final ChatMessage message = ChatMessage.fromMap(doc.data());
      if (message.to.trim() != me.trim() || message.from.trim() == me.trim()) {
        continue;
      }
      if (message.isReadBy(me)) {
        continue;
      }

      final String openChat = ChatPresence.activeRecipient?.trim() ?? '';
      final bool viewingThisChat =
          openChat.isNotEmpty && openChat.toLowerCase() == message.from.trim().toLowerCase();
      final bool appInForeground = _lifecycle == AppLifecycleState.resumed;

      if (appInForeground && viewingThisChat) {
        continue;
      }

      final String preview = _preview(message);
      NotificationService.instance.showIncomingMessage(
        messageId: message.id,
        sender: message.from,
        title: 'Nuevo mensaje',
        body: preview,
      );
    }
  }

  Future<void> _syncPushToken(String me) async {
    final String? uid = context.read<AuthService>().currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      return;
    }
    await PushTokenService(FirebaseFirestore.instance).syncTokenForUser(
      email: me,
      uid: uid,
    );
    await NotificationService.instance.requestPermissionsIfNeeded();
  }

  String _preview(ChatMessage message) {
    final String text = (message.text ?? '').trim();
    if (text.isNotEmpty) {
      return '${message.from}: $text';
    }
    if (message.hasImage) {
      return '${message.from} te envió una imagen';
    }
    return '${message.from} te escribió';
  }
}
