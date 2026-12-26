import 'package:flutter/widgets.dart';
import 'package:sempat/models/dummy_data.dart';
import 'package:sempat/models/user_role.dart';
import 'package:sempat/screens/onboarding/onboarding_screen.dart';
import 'package:sempat/screens/pembeli/daftar_pangan_pesan/detail_pangan_screen.dart';
import 'package:sempat/screens/pembeli/daftar_pangan_pesan/detail_pesanan_popup.dart';
import 'package:sempat/screens/pembeli/daftar_pangan_pesan/detail_transaksi_screen.dart';
import 'package:sempat/screens/pembeli/donasi_saya/detail_bantuan_screen.dart';
import 'package:sempat/screens/pembeli/homepage_chatbot/chatbot_screen.dart';
import 'package:sempat/screens/pembeli/homepage_chatbot/notifikasi_pembeli_screen.dart';
import 'package:sempat/screens/pembeli/homepage_chatbot/pilih_lokasi_screen.dart';
import 'package:sempat/screens/pembeli/minta_bantuan/minta_bantuan_screen.dart';
import 'package:sempat/screens/pembeli/pembeli_contacts.dart';
import 'package:sempat/screens/pembeli/pembeli_main_screen.dart';
import 'package:sempat/screens/pembeli/pembeli_popups.dart';
import 'package:sempat/screens/pembeli/pembelian_saya/detail_pembelian_screen.dart';
import 'package:sempat/screens/pembeli/pesanan_detail_view.dart';
import 'package:sempat/screens/penjual/donasi_pangan/hasil_verifikasi_donasi_screen.dart';
import 'package:sempat/screens/penjual/donasi_pangan/pilih_penerima_screen.dart';
import 'package:sempat/screens/penjual/form_pangan_screen.dart';
import 'package:sempat/screens/penjual/homepage/notifikasi_penjual_screen.dart';
import 'package:sempat/screens/penjual/jual_pangan/hasil_verifikasi_jual_screen.dart';
import 'package:sempat/screens/penjual/jual_pangan/ubah_harga_popup.dart';
import 'package:sempat/screens/penjual/pangan_saya_donasi/detail_donasi_screen.dart';
import 'package:sempat/screens/penjual/pangan_saya_penjualan/detail_penjualan_screen.dart';
import 'package:sempat/screens/penjual/penjual_contacts.dart';
import 'package:sempat/screens/penjual/penjual_main_screen.dart';
import 'package:sempat/screens/penjual/penjual_popups.dart';
import 'package:sempat/screens/penjual/verifikasi_loading_screen.dart';
import 'package:sempat/screens/register_login/auth_popups.dart';
import 'package:sempat/screens/register_login/daftar_akun_screen.dart';
import 'package:sempat/screens/register_login/daftar_pembeli_screen.dart';
import 'package:sempat/screens/register_login/daftar_penjual_screen.dart';
import 'package:sempat/screens/register_login/kata_sandi_baru_screen.dart';
import 'package:sempat/screens/register_login/lupa_kata_sandi_screen.dart';
import 'package:sempat/screens/register_login/masuk_screen.dart';
import 'package:sempat/screens/register_login/otp_masuk_screen.dart';
import 'package:sempat/screens/register_login/pilih_peran_screen.dart';
import 'package:sempat/screens/shared/call_screen.dart';
import 'package:sempat/screens/shared/camera_screen.dart';
import 'package:sempat/screens/shared/chat_screen.dart';
import 'package:sempat/screens/shared/gallery_sheet.dart';
import 'package:sempat/screens/shared/photo_preview_screen.dart';
import 'package:sempat/screens/shared/pilih_alamat_screen.dart';
import 'package:sempat/screens/shared/tracking_screen.dart';
import 'package:sempat/screens/splash/splash_screen.dart';
import 'package:sempat/services/session_service.dart';
import 'package:sempat/utils/app_assets.dart';
import 'package:sempat/widgets/popup/account_popups.dart';
import 'package:sempat/widgets/popup/app_popup.dart';

/// Satu frame Figma dan widget yang mengimplementasikannya.
class FrameEntry {
  const FrameEntry(this.id, this.build, {this.width = 402, this.height = 874, this.popup = false});

  /// ID node di file Figma GEMASTIK-SEMPAT.
  final String id;
  final Widget Function() build;
  final double width;
  final double height;
  final bool popup;
}

final _roti = AppAssets.pangan('roti_enak');
void _noop() {}

Widget _bantuan(StatusBantuan status) {
  SessionService.bantuan = status;
  return const PembeliMainScreen(initialIndex: 2, bantuanTab: true);
}

Widget _chat(String name, String avatar, List<ChatMessage> messages,
        {bool ended = false, bool call = true, bool keepInput = false, double dividerGap = 18}) =>
    ChatScreen(
        name: name,
        avatar: avatar,
        messages: messages,
        ended: ended,
        keepInput: keepInput,
        dividerGap: dividerGap,
        onCall: call ? _noop : null);

FrameEntry _popup(String id, Widget popup, [double height = 337]) =>
    FrameEntry(id, () => popup, width: 362, height: height, popup: true);

const _toko = AppAssets.avatarToko;
const _driver = AppAssets.avatarDriver;
const _user = AppAssets.avatarUser;

/// Seluruh frame HighFidelity pada desain.
final frameCatalog = <FrameEntry>[
  // Splash & onboarding
  FrameEntry('789-2853', () => const SplashScreen(previewProgress: 1)),
  FrameEntry('12-58', () => const OnboardingScreen()),
  FrameEntry('19-53', () => const OnboardingScreen(initialPage: 1)),
  FrameEntry('19-1914', () => const OnboardingScreen(initialPage: 2)),

  // Daftar & masuk
  FrameEntry('53-59', () => const PilihPeranScreen()),
  FrameEntry('444-12932', () => const PilihPeranScreen(initialRole: UserRole.penjual)),
  FrameEntry('444-13377', () => const PilihPeranScreen(initialRole: UserRole.pembeli)),
  FrameEntry('117-554', () => const MasukScreen()),
  FrameEntry('117-1035', () => const OtpMasukScreen()),
  FrameEntry('120-3486', () => const LupaKataSandiScreen()),
  FrameEntry('120-3522', () => const KataSandiBaruScreen()),
  FrameEntry('59-6817', () => const DaftarAkunScreen(role: UserRole.penjual)),
  FrameEntry('116-234', () => const DaftarAkunScreen(role: UserRole.pembeli)),
  FrameEntry('75-7309', () => const DaftarPenjualScreen()),
  FrameEntry('116-280', () => const DaftarPembeliScreen()),
  FrameEntry('117-396', () => const PilihAlamatScreen()),
  FrameEntry('117-522', () => const PilihAlamatScreen()),
  _popup('77-557', AuthPopups.dataBenar),
  _popup('117-3140', AuthPopups.batalDaftar),
  _popup('120-3407', AuthPopups.batalMasuk),
  _popup('117-1182', AuthPopups.otpTerkirim),
  _popup('117-1637', AuthPopups.masukBerhasil),
  _popup('120-4839', AuthPopups.daftarBerhasil),
  _popup('120-3575', AuthPopups.sandiBerhasil),

  // Penjual: beranda
  FrameEntry('160-431', () => const PenjualMainScreen()),
  FrameEntry('173-360', () => const NotifikasiPenjualScreen()),

  // Penjual: jual pangan
  FrameEntry('173-2331', () => const FormPanganScreen(donasi: false), height: 984),
  FrameEntry('183-2643', () => FormPanganScreen(donasi: false, initialPhoto: _roti), height: 984),
  FrameEntry('179-2479', () => CameraScreen(scene: _roti)),
  FrameEntry('183-2801', () => VerifikasiLoadingScreen(donasi: false, photo: _roti)),
  FrameEntry('183-2709', () => PhotoPreviewScreen(photo: _roti)),
  FrameEntry('207-2941', () => HasilVerifikasiJualScreen(photo: _roti)),
  FrameEntry('207-3837', () => VerifikasiLoadingScreen(donasi: true, photo: _roti)),
  FrameEntry('183-2598', () => const GallerySheet(), width: 417, height: 463),
  _popup('120-3328', PenjualPopups.batalPenjualan),
  _popup('207-3244', PenjualPopups.berhasilDisalurkan),
  _popup('207-3059', const UbahHargaPopup()),

  // Penjual: donasi pangan
  FrameEntry('207-3785', () => const FormPanganScreen(donasi: true), height: 951),
  FrameEntry('207-3811', () => FormPanganScreen(donasi: true, initialPhoto: _roti), height: 993),
  FrameEntry('207-3841', () => HasilVerifikasiDonasiScreen(photo: _roti)),
  FrameEntry('572-5299', () => const PilihPenerimaScreen(), height: 1033),
  _popup('207-3599', PenjualPopups.batalDonasiForm),
  _popup('207-3675', PenjualPopups.berhasilDidonasikan),
  _popup('258-5354', PenjualPopups.keluarPenerima),
  _popup('401-8758', PenjualPopups.donasiDisalurkan),

  // Penjual: pangan saya
  FrameEntry('258-5987', () => const PenjualMainScreen(initialIndex: 1)),
  FrameEntry('258-6181', () => const PenjualMainScreen(initialIndex: 1, filter: 1), height: 877),
  FrameEntry('258-6267', () => const PenjualMainScreen(initialIndex: 1, filter: 2), height: 879),
  FrameEntry('401-7965', () => const PenjualMainScreen(initialIndex: 1, donasiTab: true), height: 888),
  FrameEntry('401-9055', () => const PenjualMainScreen(initialIndex: 1, donasiTab: true, filter: 1), height: 889),
  FrameEntry('434-9464', () => const PenjualMainScreen(initialIndex: 1, donasiTab: true, filter: 2), height: 890),
  FrameEntry('258-6341', () => const DetailPenjualanScreen(stage: PenjualanStage.aktif), height: 984),
  FrameEntry('258-6519', () => const DetailPenjualanScreen(stage: PenjualanStage.disiapkan), height: 1799),
  FrameEntry('371-6896', () => const DetailPenjualanScreen(stage: PenjualanStage.siapDiambil), height: 1799),
  FrameEntry('371-7011', () => const DetailPenjualanScreen(stage: PenjualanStage.terjual), height: 1367),
  FrameEntry('401-8102', () => const DetailDonasiScreen(stage: DonasiStage.menunggu), height: 984),
  FrameEntry('401-8145', () => const DetailDonasiScreen(stage: DonasiStage.proses), height: 1967),
  FrameEntry('401-9299', () => const DetailDonasiScreen(stage: DonasiStage.diantar), height: 1848),
  FrameEntry('434-9544', () => const DetailDonasiScreen(stage: DonasiStage.selesai), height: 1967),
  FrameEntry('371-7130', () => _chat(PenjualContacts.pembeli, _user, PenjualContacts.pesanPembeli)),
  FrameEntry('371-7242',
      () => _chat(PenjualContacts.disembunyikan, _user, PenjualContacts.pesanPembeli,
          ended: true, call: false, dividerGap: 27)),
  FrameEntry('401-8413', () => _chat(PenjualContacts.panti, _user, PenjualContacts.pesanPanti)),
  FrameEntry('434-9674',
      () => _chat(PenjualContacts.pantiDisembunyikan, _user, PenjualContacts.pesanPanti,
          ended: true, call: false, keepInput: true, dividerGap: 27)),
  FrameEntry('371-7300', () => const CallScreen(role: 'Penerima', name: PenjualContacts.pembeli, avatar: _user)),
  FrameEntry('401-8451', () => const CallScreen(role: 'Penerima', name: PenjualContacts.panti, avatar: _user)),
  FrameEntry('401-9247', () => const CallScreen(role: 'Driver', name: PenjualContacts.driver, avatar: _driver)),
  FrameEntry(
      '371-7406',
      () => const TrackingScreen(
          view: TrackingView.menujuToko, name: PenjualContacts.pembeli, avatar: _user, onChat: _noop, onCall: _noop)),
  FrameEntry(
      '401-8497',
      () => const TrackingScreen(
          view: TrackingView.menujuToko, name: PenjualContacts.driver, avatar: _driver, onCall: _noop)),
  _popup('258-6575', const LoadingPopup(title: 'Memperbarui Status Pembeli'), 188),
  _popup('371-6852', const StatusPopup(title: 'Status Pesanan Diperbarui!'), 259),
  _popup('444-10599', PenjualPopups.batalPesanan),
  _popup('444-10759', PenjualPopups.pesananDibatalkan),
  _popup('444-11715', PenjualPopups.batalDonasi),
  _popup('444-11429', PenjualPopups.donasiDibatalkan),

  // Penjual: profil
  FrameEntry('434-9757', () => const PenjualMainScreen(initialIndex: 2)),
  FrameEntry('444-9895', () => const PilihAlamatScreen(mode: PilihAlamatMode.usaha)),
  _popup('444-9930', PenjualPopups.gantiAlamat),
  _popup('444-11795', AccountPopups.keluarAkun),

  // Pembeli: beranda, notifikasi, chatbot, lokasi
  FrameEntry('501-1624', () => const PembeliMainScreen()),
  FrameEntry('521-1596', () => const NotifikasiPembeliScreen()),
  FrameEntry('709-6842', () => const PilihLokasiScreen()),
  FrameEntry('709-6898', () => const PilihAlamatScreen(mode: PilihAlamatMode.lokasi)),
  FrameEntry('709-8836', () => const ChatbotScreen()),
  FrameEntry('709-8926', () => const ChatbotScreen(initialQuestion: ChatbotScreen.apaItuSempat)),
  _popup('709-6919', PembeliPopups.lokasiDitambah),

  // Pembeli: daftar pangan & pesan
  FrameEntry('521-1702', () => const PembeliMainScreen(initialIndex: 1)),
  FrameEntry('521-2825', () => const DetailPanganScreen(pangan: DummyData.rotiEnak), height: 984),
  FrameEntry('560-1663', () => const DetailTransaksiScreen(pangan: DummyData.rotiEnak)),
  _popup('572-4331', const DetailPesananPopup(pangan: DummyData.rotiEnak, kurir: 'SPX Express', ongkir: 9000), 371),
  _popup('572-4624', PembeliPopups.pesananDibuat),

  // Pembeli: minta bantuan
  FrameEntry('621-1745', () => const MintaBantuanScreen(), height: 1280),
  FrameEntry('630-2407', () => const MintaBantuanScreen(initialPhoto: AppAssets.buktiYayasan)),
  FrameEntry('621-2310', () => const CameraScreen(scene: AppAssets.buktiYayasan)),
  FrameEntry('621-2385', () => const PhotoPreviewScreen(photo: AppAssets.buktiYayasan)),
  _popup('621-2134', PembeliPopups.batalPengajuan),
  _popup('621-2213', PembeliPopups.pengajuanDikirim),

  // Pembeli: pembelian saya
  FrameEntry('630-2773', () => const PembeliMainScreen(initialIndex: 2)),
  FrameEntry('679-2783', () => const PembeliMainScreen(initialIndex: 2, selesai: true)),
  FrameEntry('646-2970', () => const DetailPembelianScreen(stage: PesananStage.disiapkan), height: 1719),
  FrameEntry('646-3421', () => const DetailPembelianScreen(stage: PesananStage.perjalanan), height: 1719),
  FrameEntry('679-1915', () => const DetailPembelianScreen(stage: PesananStage.sampai), height: 1850),
  FrameEntry('679-2096', () => const DetailPembelianScreen(stage: PesananStage.selesai), height: 1850),
  FrameEntry(
      '679-2261',
      () => const TrackingScreen(
          view: TrackingView.menujuPembeli, name: PembeliContacts.driver, avatar: _driver, onChat: _noop, onCall: _noop)),
  FrameEntry(
      '679-2309',
      () => const TrackingScreen(
          view: TrackingView.disiapkan, name: PembeliContacts.driver, avatar: _driver, onChat: _noop, onCall: _noop)),
  FrameEntry('679-2937', () => _chat(PembeliContacts.toko, _toko, PembeliContacts.pesanToko(bantuan: false))),
  FrameEntry(
      '679-3301', () => _chat(PembeliContacts.toko, _toko, PembeliContacts.pesanToko(bantuan: false), ended: true)),
  FrameEntry('679-3084', () => _chat(PembeliContacts.driver, _driver, PembeliContacts.pesanDriver(ended: false))),
  FrameEntry(
      '679-3360', () => _chat(PembeliContacts.driver, _driver, PembeliContacts.pesanDriver(ended: true), ended: true)),
  FrameEntry('679-3037', () => const CallScreen(role: 'Penjual', name: PembeliContacts.toko, avatar: _toko)),
  FrameEntry('679-3270', () => const CallScreen(role: 'Driver', name: PembeliContacts.driver, avatar: _driver)),
  _popup('679-2378', PembeliPopups.pesananDiterima),
  _popup('679-2457', PembeliPopups.pesananSelesai),

  // Pembeli: bantuan saya
  FrameEntry('709-5901', () => _bantuan(StatusBantuan.belumAda)),
  FrameEntry('709-5778', () => _bantuan(StatusBantuan.diajukan)),
  FrameEntry('698-3761', () => _bantuan(StatusBantuan.ditemukan)),
  FrameEntry('698-3819', () => const PembeliMainScreen(initialIndex: 2, bantuanTab: true, selesai: true)),
  FrameEntry('698-4021', () => const DetailBantuanScreen(stage: PesananStage.disiapkan), height: 1566),
  FrameEntry('698-4174', () => const DetailBantuanScreen(stage: PesananStage.perjalanan), height: 1566),
  FrameEntry('698-4329', () => const DetailBantuanScreen(stage: PesananStage.sampai), height: 1624),
  FrameEntry('698-4481', () => const DetailBantuanScreen(stage: PesananStage.selesai), height: 1624),
  FrameEntry('698-4630', () => _chat(PembeliContacts.toko, _toko, PembeliContacts.pesanToko(bantuan: true))),
  FrameEntry('698-3859', () => const CallScreen(role: 'Pemberi Bantuan', name: PembeliContacts.toko, avatar: _toko)),
  _popup(
      '709-5875',
      const SearchingPopup(title: 'Memperbarui Status Bantuan', message: 'Mencari bantuan yang sesuai untuk kamu'),
      259),
  _popup('709-5890', const StatusPopup(title: 'Bantuan ditemukan!'), 259),
  _popup('698-3874', const StatusPopup(title: 'Status Bantuan Diperbarui!'), 259),
  _popup('698-3945', PembeliPopups.bantuanDiterima),
  _popup('698-3437', PembeliPopups.bantuanSelesai),
  _popup('709-6113', AccountPopups.keluarAkun),
];
