import 'package:find_pet/models/mascota.dart';
import 'package:find_pet/screens/add_pet_screen.dart';
import 'package:find_pet/screens/messages_screen.dart';
import 'package:find_pet/screens/profile_screen.dart';
import 'package:find_pet/services/auth_service.dart';
import 'package:find_pet/services/chat_presence.dart';
import 'package:find_pet/services/chat_service.dart';
import 'package:find_pet/services/mascota_service.dart';
import 'package:find_pet/utils/theme_background.dart';
import 'package:find_pet/widgets/custom_header.dart';
import 'package:find_pet/widgets/filter_toggle.dart';
import 'package:find_pet/widgets/mascota_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  TipoMascota _selectedType = TipoMascota.perdida;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final List<Widget> pages = <Widget>[
      _MascotasSection(
        selectedType: _selectedType,
        onTypeChanged: (TipoMascota type) => setState(() => _selectedType = type),
      ),
      const AddPetScreen(),
      const MessagesScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      extendBody: true,
      backgroundColor: colors.surface,
      body: SafeArea(child: pages[_currentIndex]),
      bottomNavigationBar: _BottomNav(
        currentIndex: _currentIndex,
        onTap: (int i) {
          if (_currentIndex == 2 && i != 2) {
            ChatPresence.activeRecipient = null;
          }
          setState(() => _currentIndex = i);
        },
      ),
    );
  }
}

class _MascotasSection extends StatelessWidget {
  const _MascotasSection({
    required this.selectedType,
    required this.onTypeChanged,
  });

  final TipoMascota selectedType;
  final ValueChanged<TipoMascota> onTypeChanged;

  @override
  Widget build(BuildContext context) {
    final MascotaService mascotaService = context.watch<MascotaService>();
    final AuthService authService = context.watch<AuthService>();
    final String miFirma = authService.messagingFromId;
    final double width = MediaQuery.of(context).size.width;
    final int crossAxisCount = width > 1100 ? 4 : (width > 700 ? 3 : 2);

    return AppPageBackground(
      child: Column(
        children: <Widget>[
          const CustomHeader(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: FilterToggle(
              selected: selectedType,
              onChanged: onTypeChanged,
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Mascota>>(
            stream: mascotaService.mascotasPorTipo(selectedType),
            builder:
                (BuildContext context, AsyncSnapshot<List<Mascota>> snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'No se pudieron cargar las mascotas.\n'
                      '${snapshot.error}\n\n'
                      'Revisa reglas de Firestore y que estes conectado.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  ),
                );
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final List<Mascota> lista = snapshot.data ?? <Mascota>[];
              if (lista.isEmpty) {
                return const Center(
                  child: Text('No hay mascotas en esta categoria por ahora.'),
                );
              }

              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                switchInCurve: Curves.easeOut,
                child: GridView.builder(
                  key: ValueKey<String>(selectedType.name),
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 100),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.78,
                  ),
                  itemCount: lista.length,
                  itemBuilder: (BuildContext context, int index) {
                    final Mascota m = lista[index];
                    final bool puedoBorrar = miFirma.isNotEmpty &&
                        m.usuario.trim().toLowerCase() ==
                            miFirma.trim().toLowerCase();
                    return MascotaCard(
                      mascota: m,
                      canDelete: puedoBorrar,
                      onDelete: () async {
                        await context.read<MascotaService>().eliminar(m.id);
                      },
                    );
                  },
                ),
              );
            },
          ),
        ),
        ],
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: dark ? 0.94 : 0.88),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.30)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.28 : 0.10),
            blurRadius: 18,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: Builder(
          builder: (BuildContext context) {
            final String me = context.watch<AuthService>().messagingFromId;
            final ChatService chatService = context.watch<ChatService>();

            return StreamBuilder<List<ConversationPreview>>(
              stream: me.isEmpty ? null : chatService.streamConversationsFor(me),
              builder: (BuildContext context, AsyncSnapshot<List<ConversationPreview>> snapshot) {
                final int unreadCount = snapshot.data == null
                    ? 0
                    : snapshot.data!.fold<int>(
                        0,
                        (int total, ConversationPreview item) => total + item.unreadCount,
                      );

                return NavigationBar(
                  selectedIndex: currentIndex,
                  onDestinationSelected: onTap,
                  backgroundColor: Colors.transparent,
                  indicatorColor: colors.primaryContainer.withValues(alpha: dark ? 0.52 : 0.88),
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  destinations: <NavigationDestination>[
                    const NavigationDestination(
                        icon: Icon(Icons.home_outlined), label: 'Inicio'),
                    const NavigationDestination(
                      icon: Icon(Icons.add_circle_outline),
                      label: 'Reportar',
                    ),
                    NavigationDestination(
                      icon: _badgeIcon(context, Icons.chat_bubble_outline, unreadCount),
                      label: 'Mensajes',
                    ),
                    const NavigationDestination(
                        icon: Icon(Icons.person_outline), label: 'Perfil'),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _badgeIcon(BuildContext context, IconData icon, int count) {
    if (count <= 0) {
      return Icon(icon);
    }

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Icon(icon),
        Positioned(
          right: -8,
          top: -6,
          child: Container(
            constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: const BoxDecoration(
              color: Colors.redAccent,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              count > 9 ? '9+' : '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
