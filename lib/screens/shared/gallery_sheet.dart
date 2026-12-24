import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../utils/app_assets.dart';
import '../../utils/extensions.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/select_box.dart';

/// Lembar galeri 3x3. Mengembalikan aset foto yang dipilih.
Future<String?> showGallerySheet(BuildContext context) => showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const GallerySheet(),
    );

class GallerySheet extends StatefulWidget {
  const GallerySheet({super.key});

  static const photos = [
    'bread_stack', 'sayur', 'roti_reagan', //
    'sourdough', 'kastengel', 'cokelat', //
    'nastar', 'kue_selai', 'choco_chip',
  ];

  @override
  State<GallerySheet> createState() => _GallerySheetState();
}

class _GallerySheetState extends State<GallerySheet> {
  int? _selected;

  @override
  Widget build(BuildContext context) => Container(
        height: 463 + context.bottomExtra,
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        foregroundDecoration: BoxDecoration(
          border: Border.all(),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              top: 42,
              child: GridView.builder(
                padding: EdgeInsets.zero,
                physics: const ClampingScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 3,
                  mainAxisSpacing: 2,
                  mainAxisExtent: 160,
                ),
                itemCount: GallerySheet.photos.length,
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () => setState(() => _selected = i),
                  child: Stack(
                    children: [
                      Positioned(
                        left: i == 5 ? -14 : 0,
                        top: i == 5 ? -7 : -8,
                        width: context.fluid(i == 5 ? 150 : 147, 1 / 3),
                        height: i == 5 ? 188 : 184,
                        child: Image.asset(
                          AppAssets.pangan(GallerySheet.photos[i]),
                          fit: BoxFit.cover,
                          alignment: i == 0 ? Alignment.bottomCenter : Alignment.center,
                        ),
                      ),
                      Positioned(right: 4, top: 12, child: SelectBox(selected: _selected == i)),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 13,
              child: Center(
                child: Container(
                  width: 167,
                  height: 13,
                  decoration:
                      BoxDecoration(color: const Color(0xFF0F776B), borderRadius: BorderRadius.circular(48)),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 11 + context.bottomExtra,
              child: Center(
                child: AppButton(
                  'Pilih Foto',
                  width: 179,
                  style: AppButtonStyle.secondary,
                  onTap: () => context.pop(AppAssets.pangan(GallerySheet.photos[_selected ?? 0])),
                ),
              ),
            ),
          ],
        ),
      );
}
