import 'package:cached_network_image/cached_network_image.dart';
import 'package:find_pet/models/chat_message.dart';
import 'package:find_pet/services/auth_service.dart';
import 'package:find_pet/services/chat_presence.dart';
import 'package:find_pet/services/chat_service.dart';
import 'package:find_pet/services/storage_service.dart';
import 'package:find_pet/utils/theme_background.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key, this.initialRecipient});

  final String? initialRecipient;

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final TextEditingController _toController = TextEditingController();
  final TextEditingController _msgController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  String _selectedUser = '';
  bool _showMobileChat = false;
  bool _sending = false;
  bool _initialRecipientApplied = false;
  Uint8List? _pickedImageBytes;

  @override
  void dispose() {
    if (ChatPresence.activeRecipient == _selectedUser.trim()) {
      ChatPresence.activeRecipient = null;
    }
    _toController.dispose();
    _msgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AuthService auth = context.watch<AuthService>();
    final String me = auth.messagingFromId;
    final ChatService chatService = context.watch<ChatService>();
    final ColorScheme colors = Theme.of(context).colorScheme;

    _applyInitialRecipientIfNeeded(me, chatService);

    if (me.isEmpty) {
      return const Center(child: Text('Inicia sesión para usar mensajes'));
    }

    final bool isNarrow = MediaQuery.of(context).size.width < 820;

    return AppPageBackground(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _MessagesHeroHeader(colors: colors),
            const SizedBox(height: 12),
            Expanded(
              child: isNarrow
                  ? _mobileLayout(me, chatService)
                  : Row(
                      children: <Widget>[
                        SizedBox(
                          width: 360,
                          child: _conversationList(me, chatService),
                        ),
                        const SizedBox(width: 14),
                        Expanded(child: _chatPanel(me, chatService, canGoBack: false)),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mobileLayout(String me, ChatService chatService) {
    if (_showMobileChat && _selectedUser.trim().isNotEmpty) {
      return _chatPanel(me, chatService, canGoBack: true);
    }
    return _conversationList(me, chatService);
  }

  Widget _MessagesHeroHeader({required ColorScheme colors}) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[
            colors.primary,
            Color.alphaBlend(colors.secondary.withValues(alpha: 0.9), colors.primary),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colors.primary.withValues(alpha: dark ? 0.18 : 0.28),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: colors.onPrimary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.forum_rounded, color: colors.onPrimary, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Mensajes',
                  style: TextStyle(
                    color: colors.onPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Conversaciones claras con avisos en tu celular.',
                  style: TextStyle(
                    color: colors.onPrimary.withValues(alpha: 0.88),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _conversationList(String me, ChatService chatService) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: colors.surface.withValues(alpha: isDark ? 0.92 : 0.96),
      elevation: 0,
      shadowColor: colors.shadow.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(26),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.35)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: <Widget>[
              TextField(
                controller: _toController,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _openManualConversation(),
                decoration: InputDecoration(
                  hintText: 'Correo del destinatario',
                  prefixIcon: Icon(Icons.alternate_email, color: colors.primary),
                  suffixIcon: FilledButton.tonal(
                    onPressed: _openManualConversation,
                    child: const Icon(Icons.arrow_forward_rounded, size: 20),
                  ),
                  filled: true,
                  fillColor: colors.surfaceContainerHighest.withValues(alpha: isDark ? 0.5 : 0.7),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: StreamBuilder<List<ConversationPreview>>(
                  stream: chatService.streamConversationsFor(me),
                  builder: (
                    BuildContext context,
                    AsyncSnapshot<List<ConversationPreview>> snapshot,
                  ) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final List<ConversationPreview> data =
                        snapshot.data ?? <ConversationPreview>[];

                    if (data.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(Icons.chat_bubble_outline_rounded,
                                  size: 48, color: colors.primary.withValues(alpha: 0.5)),
                              const SizedBox(height: 12),
                              Text(
                                'Sin conversaciones aún',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: colors.onSurface,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Escribe un correo arriba para iniciar un chat.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: colors.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
                      itemCount: data.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, int i) {
                        final ConversationPreview item = data[i];
                        final bool isSelected =
                            item.otherUser.trim() == _selectedUser.trim();
                        return _ConversationTile(
                          preview: item,
                          selected: isSelected,
                          onTap: () => _openConversation(me, chatService, item.otherUser),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chatPanel(String me, ChatService chatService, {required bool canGoBack}) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    if (_selectedUser.trim().isEmpty) {
      return Material(
        color: colors.surface.withValues(alpha: isDark ? 0.9 : 0.95),
        borderRadius: BorderRadius.circular(26),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(Icons.mark_chat_unread_outlined,
                    size: 56, color: colors.primary.withValues(alpha: 0.55)),
                const SizedBox(height: 14),
                Text(
                  'Elige una conversación',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Toca un chat de la lista para ver los mensajes.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Material(
      color: colors.surface.withValues(alpha: isDark ? 0.92 : 0.96),
      borderRadius: BorderRadius.circular(26),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.35)),
          borderRadius: BorderRadius.circular(26),
        ),
        child: Column(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[
                    colors.primaryContainer.withValues(alpha: isDark ? 0.45 : 0.75),
                    colors.surface,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: ListTile(
                leading: canGoBack
                    ? IconButton(
                        onPressed: () {
                          ChatPresence.activeRecipient = null;
                          setState(() => _showMobileChat = false);
                        },
                        icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      )
                    : _ChatAvatar(label: _selectedUser, size: 44),
                title: Text(
                  _displayName(_selectedUser),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w800, color: colors.onSurface),
                ),
                subtitle: Text(
                  _selectedUser,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
                ),
                trailing: Icon(Icons.verified_user_outlined, color: colors.primary, size: 20),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Color.alphaBlend(
                    colors.primary.withValues(alpha: isDark ? 0.04 : 0.03),
                    colors.surfaceContainerLowest.withValues(alpha: isDark ? 0.35 : 0.5),
                  ),
                ),
                child: StreamBuilder<List<ChatMessage>>(
                  stream: chatService.streamConversation(userA: me, userB: _selectedUser),
                  builder: (BuildContext context, AsyncSnapshot<List<ChatMessage>> s) {
                    if (s.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final List<ChatMessage> messages = s.data ?? <ChatMessage>[];
                    if (messages.isEmpty) {
                      return Center(
                        child: Text(
                          'Empieza la conversación con un saludo 🐾',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
                      itemCount: messages.length,
                      itemBuilder: (_, int i) {
                        final ChatMessage m = messages[i];
                        final bool mine = m.from == me;
                        final bool showDate = i == 0 ||
                            !_sameDay(messages[i - 1].createdAt, m.createdAt);
                        return Column(
                          children: <Widget>[
                            if (showDate) _DateChip(date: m.createdAt),
                            const SizedBox(height: 6),
                            Align(
                              alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                              child: _MessageBubble(message: m, mine: mine, me: me),
                            ),
                            const SizedBox(height: 4),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ),
            if (_pickedImageBytes != null) _imageDraftPreview(),
            _ComposerBar(
              controller: _msgController,
              sending: _sending,
              onPickImage: _pickChatImage,
              onSend: () => _send(me),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showMessageActions(ChatMessage message, String me) async {
    if (message.from != me) {
      return;
    }

    final String? action = await showModalBottomSheet<String>(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Editar mensaje'),
                onTap: () => Navigator.of(context).pop('edit'),
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                title: const Text('Borrar mensaje'),
                onTap: () => Navigator.of(context).pop('delete'),
              ),
            ],
          ),
        );
      },
    );

    if (!mounted || action == null) {
      return;
    }

    if (action == 'edit') {
      await _showEditMessageDialog(message);
      return;
    }

    if (action == 'delete') {
      await _confirmDeleteMessage(message.id);
    }
  }

  Future<void> _showEditMessageDialog(ChatMessage message) async {
    final TextEditingController controller =
        TextEditingController(text: (message.text ?? '').trim());

    final bool? save = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Editar mensaje'),
          content: TextField(
            controller: controller,
            minLines: 1,
            maxLines: 5,
            decoration: const InputDecoration(hintText: 'Escribe el nuevo texto'),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );

    if (save != true || !mounted) {
      return;
    }

    final String updatedText = controller.text.trim();
    if (updatedText.isEmpty && !message.hasImage) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El mensaje no puede quedar vacío')),
      );
      return;
    }

    await context.read<ChatService>().updateMessage(
          messageId: message.id,
          newText: updatedText,
        );
  }

  Future<void> _confirmDeleteMessage(String messageId) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Borrar mensaje'),
          content: const Text('Esta acción no se puede deshacer.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('Borrar'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) {
      return;
    }

    await context.read<ChatService>().deleteMessage(messageId: messageId);
  }

  Widget _imageDraftPreview() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Stack(
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 90,
              width: 90,
              child: Image.memory(_pickedImageBytes!, fit: BoxFit.cover),
            ),
          ),
          Positioned(
            right: -2,
            top: -2,
            child: IconButton(
              icon: const Icon(Icons.cancel_rounded, color: Colors.redAccent),
              onPressed: () => setState(() => _pickedImageBytes = null),
            ),
          ),
        ],
      ),
    );
  }

  void _openManualConversation() {
    final String to = _toController.text.trim();
    if (to.isEmpty) {
      return;
    }
    final String me = context.read<AuthService>().messagingFromId;
    final ChatService chatService = context.read<ChatService>();
    _openConversation(me, chatService, to);
  }

  Future<void> _openConversation(String me, ChatService chatService, String user) async {
    final String target = user.trim();
    if (target.isEmpty) {
      return;
    }

    setState(() {
      _selectedUser = target;
      _toController.text = target;
      _showMobileChat = true;
      ChatPresence.activeRecipient = target;
    });

    if (me.trim().isEmpty || target == me.trim()) {
      return;
    }

    try {
      await chatService.markConversationAsRead(me: me, otherUser: target);
    } catch (_) {}
  }

  void _applyInitialRecipientIfNeeded(String me, ChatService chatService) {
    final String initialRecipient = widget.initialRecipient?.trim() ?? '';
    if (_initialRecipientApplied || initialRecipient.isEmpty || me.trim().isEmpty) {
      return;
    }

    _initialRecipientApplied = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _openConversation(me, chatService, initialRecipient);
    });
  }

  Future<void> _pickChatImage() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1800,
    );
    if (picked == null) {
      return;
    }

    final Uint8List bytes = await picked.readAsBytes();
    setState(() => _pickedImageBytes = bytes);
  }

  Future<void> _send(String me) async {
    final String to = _selectedUser.trim();
    final String text = _msgController.text.trim();
    final bool hasImage = _pickedImageBytes != null;
    final ChatService chatService = context.read<ChatService>();
    final StorageService storageService = context.read<StorageService>();

    if (to.isEmpty || (text.isEmpty && !hasImage)) {
      return;
    }

    setState(() => _sending = true);

    try {
      String? imageUrl;
      if (hasImage) {
        final String fileName = '${const Uuid().v4()}.jpg';
        imageUrl = await storageService.uploadChatImagen(
          fileName: fileName,
          bytes: _pickedImageBytes,
        );
      }

      await chatService.sendMessage(
        from: me,
        to: to,
        text: text,
        imageUrl: imageUrl,
      );

      setState(() {
        _pickedImageBytes = null;
        _msgController.clear();
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo enviar el mensaje: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  String _displayName(String email) {
    final String local = email.split('@').first;
    if (local.isEmpty) {
      return email;
    }
    return local.replaceAll('.', ' ').replaceAll('_', ' ');
  }

  bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({
    required this.preview,
    required this.selected,
    required this.onTap,
  });

  final ConversationPreview preview;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final bool unread = preview.unreadCount > 0;

    return Material(
      color: selected
          ? colors.primaryContainer.withValues(alpha: dark ? 0.38 : 0.62)
          : colors.surfaceContainerHighest.withValues(alpha: dark ? 0.22 : 0.45),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: <Widget>[
              _ChatAvatar(label: preview.otherUser, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            preview.otherUser,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: unread ? FontWeight.w800 : FontWeight.w600,
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                        Text(
                          DateFormat('HH:mm').format(preview.lastMessage.createdAt),
                          style: TextStyle(
                            fontSize: 11,
                            color: colors.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            _previewText(preview.lastMessage),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: unread ? colors.onSurface : colors.onSurfaceVariant,
                              fontWeight: unread ? FontWeight.w600 : FontWeight.w400,
                            ),
                          ),
                        ),
                        if (unread)
                          Container(
                            margin: const EdgeInsets.only(left: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: colors.primary,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              preview.unreadCount > 9 ? '9+' : '${preview.unreadCount}',
                              style: TextStyle(
                                color: colors.onPrimary,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _previewText(ChatMessage message) {
    final String text = (message.text ?? '').trim();
    if (text.isNotEmpty) {
      return text;
    }
    if (message.hasImage) {
      return '📷 Imagen';
    }
    return 'Mensaje';
  }
}

class _ChatAvatar extends StatelessWidget {
  const _ChatAvatar({required this.label, required this.size});

  final String label;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String initial = label.trim().isNotEmpty ? label.trim()[0].toUpperCase() : '?';

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: <Color>[colors.primary, colors.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          color: colors.onPrimary,
          fontWeight: FontWeight.w900,
          fontSize: size * 0.42,
        ),
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final DateTime now = DateTime.now();
    final String label;
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      label = 'Hoy';
    } else {
      label = DateFormat('d MMM yyyy').format(date);
    }

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHigh.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.mine,
    required this.me,
  });

  final ChatMessage message;
  final bool mine;
  final String me;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final BorderRadius radius = BorderRadius.only(
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
      bottomLeft: Radius.circular(mine ? 18 : 4),
      bottomRight: Radius.circular(mine ? 4 : 18),
    );

    return GestureDetector(
      onLongPress: mine
          ? () {
              final _MessagesScreenState? state =
                  context.findAncestorStateOfType<_MessagesScreenState>();
              state?._showMessageActions(message, me);
            }
          : null,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: mine
              ? LinearGradient(
                  colors: <Color>[colors.primary, colors.secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: mine ? null : colors.surface,
          borderRadius: radius,
          border: mine
              ? null
              : Border.all(color: colors.outlineVariant.withValues(alpha: 0.45)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: dark ? 0.22 : 0.06),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if ((message.text ?? '').trim().isNotEmpty)
              Text(
                message.text!.trim(),
                style: TextStyle(
                  color: mine ? colors.onPrimary : colors.onSurface,
                  height: 1.35,
                ),
              ),
            if (message.hasImage) ...<Widget>[
              if ((message.text ?? '').trim().isNotEmpty) const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CachedNetworkImage(
                  imageUrl: message.imageUrl!,
                  width: 240,
                  height: 170,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(
                    width: 240,
                    height: 170,
                    color: colors.surfaceContainerHighest,
                    alignment: Alignment.center,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  ),
                  errorWidget: (_, __, ___) => Container(
                    width: 240,
                    height: 170,
                    alignment: Alignment.center,
                    child: Icon(Icons.broken_image_outlined, color: colors.onSurfaceVariant),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 5),
            Text(
              DateFormat('HH:mm').format(message.createdAt),
              style: TextStyle(
                fontSize: 10,
                color: mine
                    ? colors.onPrimary.withValues(alpha: 0.82)
                    : colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComposerBar extends StatelessWidget {
  const _ComposerBar({
    required this.controller,
    required this.sending,
    required this.onPickImage,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool sending;
  final VoidCallback onPickImage;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
        child: Row(
          children: <Widget>[
            IconButton.filledTonal(
              onPressed: sending ? null : onPickImage,
              icon: const Icon(Icons.add_photo_alternate_outlined),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Escribe un mensaje...',
                  filled: true,
                  fillColor: colors.surfaceContainerHighest,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: sending ? null : onSend,
              style: FilledButton.styleFrom(
                shape: const CircleBorder(),
                padding: const EdgeInsets.all(16),
              ),
              child: sending
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.onPrimary,
                      ),
                    )
                  : Icon(Icons.send_rounded, color: colors.onPrimary),
            ),
          ],
        ),
      ),
    );
  }
}
