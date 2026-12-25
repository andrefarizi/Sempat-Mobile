import 'package:flutter/material.dart';

import '../../../models/dummy_data.dart';
import '../../../utils/extensions.dart';
import '../../../widgets/common/app_button.dart';
import '../../../widgets/common/at.dart';
import '../../../widgets/common/select_box.dart';
import '../../../widgets/common/sempat_page.dart';
import '../../../widgets/order/location_card.dart';
import '../../../widgets/popup/app_popup.dart';
import '../../shared/pilih_alamat_screen.dart';
import '../pembeli_popups.dart';
import '../../../models/pengguna.dart';
import '../../../services/session_service.dart';
import '../../../widgets/common/data_view.dart';

/// Daftar lokasi tersimpan milik pembeli dan tombol Tambah Lokasi.
class PilihLokasiScreen extends StatefulWidget {
  const PilihLokasiScreen({super.key});

  @override
  State<PilihLokasiScreen> createState() => _PilihLokasiScreenState();
}

class _PilihLokasiScreenState extends State<PilihLokasiScreen> {
  static const _contoh = [
    Alamat(alamat: DummyData.alamatPembeli, lat: 0, lng: 0),
    Alamat(alamat: DummyData.alamatKedua, lat: 0, lng: 0),
  ];

  int? _selected;

  Future<void> _add(Future<void> Function() segarkan) async {
    final baru = await context.push<Alamat>(const PilihAlamatScreen(mode: PilihAlamatMode.lokasi));
    if (baru == null || !mounted) return;
    final berhasil = await kirimAksi(
      context,
      loading: const LoadingPopup(title: 'Menyimpan Lokasi...'),
      wait: Duration.zero,
      aksi: simpanAlamat(baru),
    );
    if (!berhasil || !mounted) return;
    await segarkan();
    if (mounted) await confirmPopup(context, PembeliPopups.lokasiDitambah);
  }

  Future<void> _pilih(int i, Alamat alamat, Future<void> Function() segarkan) async {
    if (alamat.id == 0) return setState(() => _selected = i);
    if (alamat.utama) return;
    final berhasil = await kirimAksi(
      context,
      loading: const LoadingPopup(title: 'Mengganti Lokasi...'),
      aksi: (api) async =>
          SessionService.perbarui(SessionService.pengguna!.denganAlamat(await api.pilihAlamat(alamat.id))),
    );
    if (berhasil) await segarkan();
  }

  @override
  Widget build(BuildContext context) => DataView<List<Alamat>>(
        contoh: _contoh,
        muat: (api) => api.daftarAlamat(),
        kerangka: (isi) => SempatPage(title: 'Pilih Lokasi', child: isi),
        builder: (context, lokasi, segarkan) => _halaman(lokasi, segarkan),
      );

  Widget _halaman(List<Alamat> lokasi, Future<void> Function() segarkan) => SempatPage(
        title: 'Pilih Lokasi',
        bottomSpace: 130,
        overlay: [
          Positioned(
            left: 20,
            right: 20,
            bottom: 60 + context.bottomExtra,
            child: AppButton('Tambah Lokasi', onTap: () => _add(segarkan)),
          ),
        ],
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 13, 0, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, alamat) in lokasi.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: LocationCard(
                    pinOffset: const Offset(62, 25),
                    textTop: i == 0 ? 30 : 22,
                    address: alamat.lengkap,
                    leading: At(23, 36, child: SelectBox(selected: alamat.utama || _selected == i)),
                    onTap: () => _pilih(i, alamat, segarkan),
                  ),
                ),
            ],
          ),
        ),
      );
}
