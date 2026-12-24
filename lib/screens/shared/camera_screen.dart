import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_shadows.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import '../../utils/extensions.dart';
import '../../widgets/common/at.dart';
import '../../widgets/common/back_pill.dart';
import '../../widgets/common/sempat_icon.dart';
import '../../widgets/common/sempat_page.dart';
import 'gallery_sheet.dart';
import 'photo_preview_screen.dart';
import '../../services/session_service.dart';
import '../../widgets/common/data_view.dart';
import '../../widgets/common/foto.dart';
import '../../widgets/popup/loading_ring.dart';

/// Membuka kamera dan mengembalikan lokasi berkas foto yang dipilih, atau null.
Future<String?> ambilFoto(BuildContext context, {required String scene}) =>
    context.push<String>(CameraScreen(scene: scene));

/// Layar kamera. Tanpa server, [scene] ditampilkan sebagai gambar yang sedang dibidik.
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key, required this.scene});

  final String scene;

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> with WidgetsBindingObserver {
  CameraController? _kamera;
  String? _gagal;
  bool _memotret = false;

  String get scene => widget.scene;
  bool get _langsung => SessionService.api != null;
  bool get _bukti => scene == AppAssets.buktiYayasan;

  @override
  void initState() {
    super.initState();
    if (!_langsung) return;
    WidgetsBinding.instance.addObserver(this);
    _nyalakan();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _kamera?.dispose();
    super.dispose();
  }

  /// Kamera dilepas saat aplikasi ditinggal supaya bisa dipakai aplikasi lain.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive && _kamera != null) {
      final lama = _kamera;
      setState(() => _kamera = null);
      lama?.dispose();
    } else if (state == AppLifecycleState.resumed && _kamera == null) {
      _nyalakan();
    }
  }

  bool _menyalakan = false;

  Future<void> _nyalakan() async {
    // Dialog izin kamera juga memicu perubahan lifecycle.
    if (_menyalakan) return;
    _menyalakan = true;
    CameraController? baru;
    try {
      final daftar = await availableCameras();
      if (daftar.isEmpty) throw CameraException('kosong', null);
      final belakang = daftar.where((k) => k.lensDirection == CameraLensDirection.back);
      baru = CameraController(belakang.isEmpty ? daftar.first : belakang.first, ResolutionPreset.high, enableAudio: false);
      await baru.initialize();
      if (!mounted) return unawaited(baru.dispose());
      setState(() {
        _kamera = baru;
        _gagal = null;
      });
    } on CameraException catch (e) {
      await baru?.dispose();
      if (!mounted) return;
      setState(() => _gagal = e.code.startsWith('CameraAccess')
          ? 'Izin kamera belum diberikan. Aktifkan di pengaturan ponsel, atau pilih foto dari galeri.'
          : 'Kamera tidak bisa dibuka. Pilih foto dari galeri.');
    } finally {
      _menyalakan = false;
    }
  }

  Future<void> _potret(BuildContext context) async {
    if (!_langsung) return _preview(context, scene);
    final kamera = _kamera;
    if (kamera == null || _memotret) return;
    _memotret = true;
    try {
      final foto = await kamera.takePicture();
      if (context.mounted) await _preview(context, foto.path);
    } on CameraException {
      if (context.mounted) beriPesan(context, 'Foto gagal diambil. Coba lagi.');
    } finally {
      _memotret = false;
    }
  }

  Widget _bidikan() {
    if (!_langsung) {
      return Transform.scale(
        scale: _bukti ? 1 : 1.032,
        alignment: const Alignment(-.9, -.26),
        child: PhotoScene(photo: scene),
      );
    }
    final kamera = _kamera;
    if (kamera == null || !kamera.value.isInitialized) {
      return ColoredBox(
        color: AppColors.background,
        child: Center(child: _gagal == null ? const LoadingRing(size: 64) : KosongView(pesan: _gagal!)),
      );
    }
    // Ukuran pratinjau selalu mendatar, sedangkan aplikasi dikunci tegak.
    final ukuran = kamera.value.previewSize!;
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(width: ukuran.height, height: ukuran.width, child: CameraPreview(kamera)),
    );
  }

  Future<void> _preview(BuildContext context, String photo) async {
    final accepted = await context.push<bool>(PhotoPreviewScreen(photo: photo));
    if ((accepted ?? false) && context.mounted) context.pop(photo);
  }

  Future<void> _openGallery(BuildContext context) async {
    final photo = _langsung ? await _dariGaleri(context) : await showGallerySheet(context);
    if (photo != null && context.mounted) await _preview(context, photo);
  }

  Future<String?> _dariGaleri(BuildContext context) async {
    try {
      final foto = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600, maxHeight: 1600, imageQuality: 85);
      return foto?.path;
    } on PlatformException {
      if (context.mounted) beriPesan(context, 'Galeri tidak bisa dibuka.');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final shift = context.topShift;
    final frameHeight = 500 + context.heightDelta + shift;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: ClipRect(child: _bidikan()),
          ),
          At(32, 131, w: 337, h: frameHeight, grow: 1, child: ColoredBox(color: AppColors.line.withValues(alpha: .2))),
          At(32, 131, w: 337, h: frameHeight, grow: 1, child: const CustomPaint(painter: _CornerPainter())),
          At(52, 144,
              w: 299,
              grow: 1,
              h: 6,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  boxShadow: [BoxShadow(offset: Offset(0, 6), blurRadius: 8, color: Color(0x429FFDF2))],
                ),
              )),
          At(20, 60 + shift, child: const BackPill()),
          At(99, 62 + shift,
              child: Text(
                'Ambil Foto',
                style: AppText.display(24, _bukti ? AppColors.background : AppColors.text).copyWith(
                  shadows: _bukti ? const [Shadow(blurRadius: 4, color: Colors.black87)] : null,
                ),
              )),
          Positioned(
            left: context.fluid(90, .5),
            bottom: 182 + context.bottomExtra,
            child: GestureDetector(
              onTap: () => _openGallery(context),
              child: Container(
                width: 222,
                height: 35,
                decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(24)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SempatIcon(AppIcons.image, color: AppColors.background),
                    const SizedBox(width: 5),
                    Text('Pilih dari Galeri', style: AppText.bold(18, Colors.white)),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 20,
            bottom: 129 + context.bottomExtra,
            child: PhotoHint(
              text: 'Pastikan foto yang kamu ambil terlihat jelas agar\n'
                  'SEMPAT dapat ${_bukti ? 'mendeteksi' : 'medeteksi'} dengan baik',
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: BottomPanel(
              height: 114,
              radius: 36,
              child: Stack(
                children: [
                  At(160, 21,
                      pin: .5,
                      child: Semantics(
                        button: true,
                        label: 'Ambil foto',
                        child: GestureDetector(
                          onTap: () => _potret(context),
                          child: Container(
                            width: 81,
                            height: 76,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: const SempatIcon(AppIcons.camera, size: 35, color: AppColors.background),
                          ),
                        ),
                      )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Foto memenuhi layar dengan crop seperti desain.
class PhotoScene extends StatelessWidget {
  const PhotoScene({super.key, required this.photo});

  final String photo;

  @override
  Widget build(BuildContext context) {
    if (photo != AppAssets.pangan('roti_enak')) return Foto(photo);
    const alignment = Alignment(.196, 1);
    return ClipRect(
      child: Transform.scale(
        scale: 1.0465,
        alignment: alignment,
        child: Image.asset(photo, fit: BoxFit.cover, alignment: alignment),
      ),
    );
  }
}

/// Banner peringatan 362x39 berikon oranye.
class PhotoHint extends StatelessWidget {
  const PhotoHint({super.key, required this.text, this.center = false});

  final String text;
  final bool center;

  @override
  Widget build(BuildContext context) => Container(
        width: context.fluid(center ? 360 : 362),
        height: 39,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(6),
          boxShadow: center ? null : AppShadows.hint,
        ),
        padding: EdgeInsets.only(left: center ? 0 : 13),
        child: Row(
          mainAxisAlignment: center ? MainAxisAlignment.center : MainAxisAlignment.start,
          children: [
            const SempatIcon(AppIcons.danger, color: AppColors.secondary),
            const SizedBox(width: 10),
            Text(text, style: AppText.light(12)),
          ],
        ),
      );
}

class _CornerPainter extends CustomPainter {
  const _CornerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const dx = 77.0, dy = 93.0;
    final w = size.width, h = size.height;
    final path = Path()
      ..moveTo(0, dy)
      ..lineTo(0, 0)
      ..lineTo(dx, 0)
      ..moveTo(w - dx, 0)
      ..lineTo(w, 0)
      ..lineTo(w, dy)
      ..moveTo(w, h - dy)
      ..lineTo(w, h)
      ..lineTo(w - dx, h)
      ..moveTo(dx, h)
      ..lineTo(0, h)
      ..lineTo(0, h - dy);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..color = AppColors.primaryDark,
    );
  }

  @override
  bool shouldRepaint(_CornerPainter oldDelegate) => false;
}
