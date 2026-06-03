import 'package:find_pet/screens/messages_screen.dart';
import 'package:find_pet/services/auth_service.dart';
import 'package:find_pet/services/chat_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CustomHeader extends StatelessWidget {
  const CustomHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final String me = context.watch<AuthService>().messagingFromId;
    final ChatService chatService = context.watch<ChatService>();

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: dark
              ? <Color>[
                  colors.primary.withValues(alpha: 0.92),
                  colors.secondary.withValues(alpha: 0.88),
                ]
              : <Color>[
                  colors.primary,
                  Color.alphaBlend(colors.secondary.withValues(alpha: 0.85), colors.primary),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colors.primary.withValues(alpha: dark ? 0.22 : 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.onPrimary.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.pets_rounded,
              color: colors.tertiaryContainer,
              size: 22,
            ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  'FIND',
                  style: TextStyle(
                    color: colors.onPrimary,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                    fontSize: 18,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Transform.rotate(
                        angle: -0.35,
                        child: Icon(
                          Icons.pets_rounded,
                          size: 14,
                          color: colors.tertiary.withValues(alpha: 0.95),
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(-4, 4),
                        child: Transform.rotate(
                          angle: 0.25,
                          child: Icon(
                            Icons.pets_rounded,
                            size: 12,
                            color: colors.secondaryContainer.withValues(alpha: 0.98),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'PET',
                  style: TextStyle(
                    color: colors.onPrimary,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
          StreamBuilder<List<ConversationPreview>>(
            stream: me.isEmpty ? null : chatService.streamConversationsFor(me),
            builder: (BuildContext context, AsyncSnapshot<List<ConversationPreview>> snapshot) {
              final int unreadCount = snapshot.data == null
                  ? 0
                  : snapshot.data!.fold<int>(
                      0,
                      (int total, ConversationPreview item) => total + item.unreadCount,
                    );

              return IconButton(
                tooltip: 'Notificaciones',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const MessagesScreen(),
                    ),
                  );
                },
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    Icon(Icons.notifications_none_rounded, color: colors.onPrimary),
                    if (unreadCount > 0)
                      Positioned(
                        right: -4,
                        top: -4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                          decoration: const BoxDecoration(
                            color: Colors.redAccent,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            unreadCount > 9 ? '9+' : '$unreadCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
