import 'package:flutter/material.dart';

import '../../models/notifikasi.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../widgets/common/data_view.dart';
import '../../widgets/common/notification_card.dart';
import '../../widgets/common/sempat_page.dart';

/// Halaman Notifikasi yang dikelompokkan per hari. [contoh] tampil pada mode contoh.
class NotifikasiView extends StatelessWidget {
  const NotifikasiView({super.key, required this.contoh, required this.overlay, this.bottomSpace = 120});

  final List<Notifikasi> contoh;
  final List<Widget> overlay;
  final double bottomSpace;

  Widget _halaman(Widget isi, [Future<void> Function()? segarkan]) => SempatPage(
        title: 'Notifikasi',
        bottomSpace: bottomSpace,
        overlay: overlay,
        onRefresh: segarkan,
        child: Padding(padding: const EdgeInsets.fromLTRB(20, 10, 20, 0), child: isi),
      );

  @override
  Widget build(BuildContext context) => DataView<List<Notifikasi>>(
        contoh: contoh,
        muat: (api) => api.notifikasi(),
        kerangka: _halaman,
        builder: (_, items, segarkan) => _halaman(
          items.isEmpty
              ? const SizedBox(height: 420, child: Center(child: KosongView(pesan: 'Belum ada notifikasi')))
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (i, n) in items.indexed) ...[
                      if (i == 0 || items[i - 1].kelompok != n.kelompok) ...[
                        if (i > 0) const SizedBox(height: 16),
                        Text(n.kelompok, style: AppText.bold(16, AppColors.textMuted)),
                      ] else
                        const SizedBox(height: 10),
                      NotificationCard(image: n.image, title: n.judul, highlight: n.sorotan, message: n.isi),
                    ],
                  ],
                ),
          segarkan,
        ),
      );
}
