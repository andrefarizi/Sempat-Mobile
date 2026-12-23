import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import 'at.dart';
import 'sempat_icon.dart';

/// Dropdown 362x60 yang membuka daftar pilihan setinggi 60 per baris.
class AppDropdown extends StatefulWidget {
  const AppDropdown({super.key, required this.options, required this.value, required this.onChanged});

  final List<String> options;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  State<AppDropdown> createState() => _AppDropdownState();
}

class _AppDropdownState extends State<AppDropdown> {
  bool _open = false;

  void _pick(String value) {
    setState(() => _open = false);
    widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    final others = widget.options.where((o) => o != widget.value).toList();
    return AnimatedSize(
      duration: const Duration(milliseconds: 180),
      alignment: Alignment.topCenter,
      child: Column(
        children: [
          GestureDetector(
            onTap: () => setState(() => _open = !_open),
            child: Container(
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary, width: 2),
              ),
              child: Stack(
                children: [
                  At(10, 16, child: Text(widget.value, style: AppText.bold(16))),
                  Positioned(
                    right: 16,
                    top: 13,
                    child: RotatedBox(
                      quarterTurns: _open ? 3 : 1,
                      child: const SempatIcon(AppIcons.chevron, size: 30, color: AppColors.primaryDark),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_open)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Column(
                children: [
                  _option(widget.value, selected: true),
                  for (final o in others) _option(o, last: o == others.last),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _option(String label, {bool selected = false, bool last = false}) => GestureDetector(
        onTap: () => _pick(label),
        child: Container(
          height: 60,
          alignment: Alignment.centerLeft,
          padding: EdgeInsets.only(left: selected ? 14 : 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.primaryLight,
            border: Border.all(color: AppColors.primary, width: 2),
            borderRadius: last ? const BorderRadius.vertical(bottom: Radius.circular(12)) : null,
          ),
          child: Text(label, style: AppText.bold(16, selected ? AppColors.background : AppColors.text)),
        ),
      );
}
