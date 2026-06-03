import 'package:find_pet/models/mascota.dart';
import 'package:flutter/material.dart';

class FilterToggle extends StatelessWidget {
  const FilterToggle({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final TipoMascota selected;
  final ValueChanged<TipoMascota> onChanged;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool dark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: dark ? 0.55 : 0.75),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.35)),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _toggleButton(
              context,
              label: 'Perdidas',
              active: selected == TipoMascota.perdida,
              onTap: () => onChanged(TipoMascota.perdida),
            ),
          ),
          Expanded(
            child: _toggleButton(
              context,
              label: 'Encontradas',
              active: selected == TipoMascota.encontrada,
              onTap: () => onChanged(TipoMascota.encontrada),
            ),
          ),
        ],
      ),
    );
  }

  Widget _toggleButton(
    BuildContext context, {
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      child: Material(
        color: active ? colors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        elevation: active ? 2 : 0,
        shadowColor: colors.primary.withValues(alpha: 0.35),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: active ? colors.onPrimary : colors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
