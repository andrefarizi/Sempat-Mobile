import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/extensions.dart';
import '../common/app_button.dart';
import '../common/app_field.dart';
import '../common/at.dart';
import 'app_popup.dart';

/// Satu isian pada [FormPopup].
typedef IsianPopup = ({String label, String hint, String awal, bool rahasia});

/// Pop up isian singkat. Mengembalikan nilai tiap isian bila disimpan.
class FormPopup extends StatefulWidget {
  const FormPopup({super.key, required this.judul, required this.isian, required this.periksa});

  final String judul;
  final List<IsianPopup> isian;

  /// Mengembalikan pesan kesalahan, atau null bila boleh disimpan.
  final String? Function(List<String> nilai) periksa;

  @override
  State<FormPopup> createState() => _FormPopupState();
}

class _FormPopupState extends State<FormPopup> {
  late final _controller = [for (final i in widget.isian) TextEditingController(text: i.awal)];
  String? _salah;

  @override
  void dispose() {
    for (final c in _controller) {
      c.dispose();
    }
    super.dispose();
  }

  void _simpan() {
    final nilai = [for (final c in _controller) c.text];
    final salah = widget.periksa(nilai);
    if (salah == null) return context.pop(nilai);
    setState(() => _salah = salah);
  }

  @override
  Widget build(BuildContext context) {
    final bawah = 62.0 + 94 * widget.isian.length;
    return PopupCard(
      height: bawah + 98,
      children: [
        At(17, 13, child: Text(widget.judul, style: AppText.display(24, AppColors.black))),
        for (final (i, isian) in widget.isian.indexed) ...[
          At(17, 60.0 + 94 * i, child: Text(isian.label, style: AppText.bold(16, AppColors.black))),
          At(17, 84.0 + 94 * i,
              child: AppField(
                width: 329,
                grow: 0,
                hint: isian.hint,
                controller: _controller[i],
                obscure: isian.rahasia,
                maxLength: 72,
              )),
        ],
        if (_salah != null)
          At(17, bawah, w: 329, child: Text(_salah!, maxLines: 1, style: AppText.light(12, AppColors.danger))),
        At(35, bawah + 28, child: AppButton.small('Kembali', style: AppButtonStyle.secondary, onTap: () => context.pop())),
        At(184, bawah + 28, child: AppButton.small('Simpan', onTap: _simpan)),
      ],
    );
  }
}
