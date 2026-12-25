import 'package:flutter/material.dart';

import '../../../themes/app_colors.dart';
import '../../../themes/app_text_styles.dart';
import '../../../utils/extensions.dart';
import '../../../widgets/common/app_button.dart';
import '../../../widgets/common/app_field.dart';
import '../../../widgets/common/at.dart';
import '../../../widgets/popup/app_popup.dart';
import '../../../models/pangan.dart';

/// Membuka pop up ubah harga dan mengembalikan harga baru dalam rupiah.
Future<int?> showUbahHargaPopup(BuildContext context, {required int rekomendasi}) =>
    showSempatPopup<int>(context, UbahHargaPopup(rekomendasi: rekomendasi));

class UbahHargaPopup extends StatefulWidget {
  const UbahHargaPopup({super.key, this.rekomendasi = 15000});

  final int rekomendasi;

  @override
  State<UbahHargaPopup> createState() => _UbahHargaPopupState();
}

class _UbahHargaPopupState extends State<UbahHargaPopup> {
  final _controller = TextEditingController();

  String? _salah;

  void _simpan() {
    final harga = int.tryParse(_controller.text.replaceAll(RegExp(r'\D'), ''));
    if (harga == null || harga < 500 || harga > 100000000) {
      setState(() => _salah = 'Isi harga antara Rp 500 dan Rp 100.000.000');
    } else {
      context.pop(harga);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopupCard(
        height: 337,
        children: [
          At(17, 13, child: Text('Ubah Harga Pangan', style: AppText.display(24, AppColors.black))),
          At(17, 43, child: Text('Sesuaikan harga dengan kebutuhanmu', style: AppText.book(14, AppColors.black))),
          At(17, 89, child: Text('Rekomendasi SEMPAT', style: AppText.book(14, AppColors.black))),
          Positioned(right: 17, top: 87, child: Text(rupiah(widget.rekomendasi), style: AppText.bold(16, AppColors.black))),
          At(17, 127, child: Text('Harga Kamu', style: AppText.bold(16, AppColors.black))),
          At(17, 151,
              child: AppField(
                width: 329,
                  grow: 0,
                hint: 'contoh : Rp 2000',
                controller: _controller,
                keyboardType: TextInputType.number,
                maxLength: 14,
              )),
          if (_salah != null) At(17, 215, w: 329, child: Text(_salah!, style: AppText.light(12, AppColors.danger))),
          At(35, 254,
              child: AppButton.small('Kembali', style: AppButtonStyle.secondary, onTap: () => context.pop())),
          At(184, 254, child: AppButton.small('Ubah Harga', onTap: _simpan)),
        ],
      );
}
