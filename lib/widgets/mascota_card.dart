import 'package:cached_network_image/cached_network_image.dart';
import 'package:find_pet/models/mascota.dart';
import 'package:find_pet/screens/pet_detail_screen.dart';
import 'package:find_pet/utils/app_colors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class MascotaCard extends StatefulWidget {
  const MascotaCard({
    super.key,
    required this.mascota,
    required this.canDelete,
    this.onDelete,
  });

  final Mascota mascota;
  final bool canDelete;
  final VoidCallback? onDelete;

  @override
  State<MascotaCard> createState() => _MascotaCardState();
}

class _MascotaCardState extends State<MascotaCard> {
  double _scale = 1;

  @override
  Widget build(BuildContext context) {
    final String formattedDate =
        DateFormat('dd/MM/yyyy').format(widget.mascota.fecha);
    final String ubi = widget.mascota.ubicacion?.isNotEmpty == true
        ? widget.mascota.ubicacion!
        : 'Sin ubicacion';

    return MouseRegion(
      onEnter: (_) {
        if (kIsWeb) {
          setState(() => _scale = 1.02);
        }
      },
      onExit: (_) {
        if (kIsWeb) {
          setState(() => _scale = 1);
        }
      },
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 160),
        child: GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<dynamic>(
                builder: (_) => PetDetailScreen(mascota: widget.mascota),
              ),
            );
          },
          child: Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(18),
                      topRight: Radius.circular(18),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        CachedNetworkImage(
                          imageUrl: widget.mascota.imagenUrl,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(
                            color: Colors.grey.shade200,
                            child: const Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                          errorWidget: (_, __, ___) => Container(
                            color: Colors.grey.shade300,
                            child: const Icon(Icons.pets, size: 40),
                          ),
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: <Color>[
                                Colors.transparent,
                                Color(0xB3000000),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Row(
                            children: <Widget>[
                              _circleIcon(
                                icon: Icons.location_on,
                                color: AppColors.secondaryBlue,
                                tooltip: ubi,
                                onTap: () => _openLocationInMaps(ubi),
                              ),
                              const SizedBox(width: 6),
                              if (widget.canDelete)
                                _circleIcon(
                                  icon: Icons.delete_outline_rounded,
                                  color: Colors.redAccent,
                                  tooltip: 'Eliminar',
                                  onTap: () {
                                    widget.onDelete?.call();
                                  },
                                ),
                            ],
                          ),
                        ),
                        Positioned(
                          left: 10,
                          right: 10,
                          bottom: 10,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                widget.mascota.nombre,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.mascota.descripcion,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFFE4E8EB),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                  child: Text(
                    '$ubi · $formattedDate',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _circleIcon({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback? onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(icon, color: color, size: 16),
          ),
        ),
      ),
    );
  }

  Future<void> _openLocationInMaps(String location) async {
    final String safeLocation = location.trim();
    if (safeLocation.isEmpty || safeLocation == 'Sin ubicacion') {
      return;
    }

    final Uri uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(safeLocation)}',
    );

    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
