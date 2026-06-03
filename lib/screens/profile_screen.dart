import 'dart:typed_data';

import 'package:find_pet/screens/supabase_debug_screen.dart';
import 'package:find_pet/services/auth_service.dart';
import 'package:find_pet/services/storage_service.dart';
import 'package:find_pet/services/theme_provider.dart';
import 'package:find_pet/utils/app_theme.dart';
import 'package:find_pet/utils/theme_background.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _uploadingPhoto = false;

  @override
  Widget build(BuildContext context) {
    final AuthService auth = context.watch<AuthService>();
    final ThemeProvider themeProvider = context.watch<ThemeProvider>();
    final String displayName = auth.displayAccountLabel.isEmpty
        ? 'Sin usuario'
        : auth.displayAccountLabel;

    return AppPageBackground(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
        const Text(
          'Perfil',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    _profileAvatar(auth.profilePhotoUrl, displayName),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            displayName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            auth.currentUser?.email ?? 'Tu cuenta en Find Pet',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton.tonalIcon(
                  onPressed: _uploadingPhoto ? null : () => _changeProfilePhoto(context),
                  icon: _uploadingPhoto
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.photo_camera_outlined),
                  label: Text(_uploadingPhoto ? 'Subiendo foto...' : 'Cambiar foto de perfil'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: SwitchListTile(
            value: themeProvider.isDark,
            onChanged: (_) {
              themeProvider.toggleTheme();
            },
            title: const Text('Modo oscuro'),
            subtitle: const Text('Cambia entre tema claro y oscuro'),
            secondary: const Icon(Icons.dark_mode_outlined),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Colores de la app',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: AppThemeVariant.values.map((AppThemeVariant variant) {
                    final bool selected = themeProvider.themeVariant == variant;
                    final Color accent = AppTheme.seedFor(variant);
                    return ChoiceChip(
                      avatar: CircleAvatar(
                        backgroundColor: accent,
                        radius: 10,
                      ),
                      label: Text(_variantLabel(variant)),
                      selected: selected,
                      onSelected: (_) => themeProvider.setThemeVariant(variant),
                      selectedColor: Theme.of(context).colorScheme.primaryContainer,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
                Text(
                  'El fondo, la barra superior y las huellitas siguen el color elegido.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: auth.logout,
          icon: const Icon(Icons.logout),
          label: const Text('Cerrar sesion'),
        ),
        const SizedBox(height: 12),
        if (kDebugMode) ...<Widget>[
          FilledButton.icon(
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const SupabaseDebugScreen(),
              ));
            },
            icon: const Icon(Icons.bug_report_outlined),
            label: const Text('Debug Supabase'),
          ),
        ],
        ],
      ),
    );
  }

  Widget _profileAvatar(String? photoUrl, String displayName) {
    final String initials = _initials(displayName);
    final bool hasPhoto = photoUrl != null && photoUrl.trim().isNotEmpty;

    return CircleAvatar(
      radius: 34,
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      backgroundImage: hasPhoto ? NetworkImage(photoUrl!) : null,
      child: hasPhoto
          ? null
          : Text(
              initials,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
    );
  }

  String _initials(String label) {
    final List<String> parts = label.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) {
      return '?';
    }
    if (parts.length == 1) {
      final String value = parts.first.trim();
      return value.length >= 2
          ? value.substring(0, 2).toUpperCase()
          : value.toUpperCase();
    }
    final String first = parts.first.isNotEmpty ? parts.first[0] : '?';
    final String second = parts[1].isNotEmpty ? parts[1][0] : '';
    return (first + second).toUpperCase();
  }

  Future<void> _changeProfilePhoto(BuildContext context) async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1600,
    );
    if (picked == null) {
      return;
    }

    setState(() {
      _uploadingPhoto = true;
    });

    try {
      final Uint8List bytes = await picked.readAsBytes();
      final AuthService auth = context.read<AuthService>();
      final StorageService storage = context.read<StorageService>();
      final String safeName = auth.messagingFromId
          .replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')
          .toLowerCase();
      final String fileName = 'profile_${safeName}_${const Uuid().v4()}.jpg';
      final String photoUrl = await storage.uploadProfileImage(
        fileName: fileName,
        bytes: bytes,
      );
      await auth.updateProfilePhoto(photoUrl);

      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Foto de perfil actualizada')),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo actualizar la foto: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _uploadingPhoto = false;
        });
      }
    }
  }

  String _variantLabel(AppThemeVariant variant) {
    switch (variant) {
      case AppThemeVariant.teal:
        return 'Turquesa';
      case AppThemeVariant.ocean:
        return 'Océano';
      case AppThemeVariant.sunset:
        return 'Atardecer';
      case AppThemeVariant.forest:
        return 'Bosque';
    }
  }
}
