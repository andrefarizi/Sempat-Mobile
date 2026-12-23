import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import 'sempat_icon.dart';
import '../../utils/extensions.dart';

/// Kotak isian abu-abu 60px. Teks petunjuk memakai Light 12.
class AppField extends StatelessWidget {
  const AppField({
    super.key,
    required this.hint,
    this.controller,
    this.height = 60,
    this.width = double.infinity,
    this.obscure = false,
    this.keyboardType,
    this.multiline = false,
    this.onChanged,
    this.prefix,
    this.grow = 1,
    this.maxLength,
    this.autofillHints,
  });

  final String hint;
  final TextEditingController? controller;
  final double height;
  final double width;
  final bool obscure;
  final bool multiline;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  /// Teks tetap di depan isian, misalnya kode negara "+62".
  final String? prefix;

  /// Isi 0 bila isian berada di wadah yang lebarnya tetap, misalnya pop up.
  final double grow;
  final int? maxLength;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) => Container(
        width: context.fluid(width, grow),
        height: height,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(color: AppColors.field, borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            if (prefix != null)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(prefix!, style: AppText.light(12, AppColors.textMuted)),
              ),
            Expanded(
              child: TextField(
                controller: controller,
                obscureText: obscure,
                obscuringCharacter: '*',
                keyboardType: multiline ? TextInputType.multiline : keyboardType,
                minLines: 1,
                maxLines: multiline ? (height / 20).floor() : 1,
                onChanged: onChanged,
                autofillHints: autofillHints,
                inputFormatters: maxLength == null ? null : [LengthLimitingTextInputFormatter(maxLength)],
                style: AppText.light(12, AppColors.text),
                decoration: InputDecoration.collapsed(
                  hintText: hint,
                  hintStyle: AppText.light(12, AppColors.textMuted),
                ),
              ),
            ),
          ],
        ),
      );
}

/// Label Bold 16 + [AppField]. Total tinggi 84.
class LabeledField extends StatelessWidget {
  const LabeledField({super.key, required this.label, required this.field});

  final String label;
  final Widget field;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(label, style: AppText.bold(16, AppColors.black)), field],
      );
}

/// Kotak pencarian 362x57 dengan garis tepi teal tua.
class SearchBox extends StatelessWidget {
  const SearchBox({super.key, required this.hint, this.fill = AppColors.searchField, this.shadow, this.onChanged, this.onSubmitted, this.controller, this.iconRight = 10});

  final String hint;
  final Color fill;
  final List<BoxShadow>? shadow;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextEditingController? controller;
  final double iconRight;

  @override
  Widget build(BuildContext context) => Container(
        width: context.fluid(362),
        height: 57,
        padding: EdgeInsets.only(left: 10, right: iconRight - 2),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primaryDark, width: 2),
          boxShadow: shadow,
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                onSubmitted: onSubmitted,
                textInputAction: TextInputAction.search,
                style: AppText.light(12),
                decoration: InputDecoration.collapsed(
                  hintText: hint,
                  hintStyle: AppText.light(12, AppColors.textMuted),
                ),
              ),
            ),
            const SempatIcon(AppIcons.search, color: AppColors.primary),
          ],
        ),
      );
}
