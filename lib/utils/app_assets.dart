/// Lokasi seluruh aset gambar yang diekspor dari Figma.
abstract final class AppAssets {
  static const _img = 'assets/images';

  // Logo
  static const logoMark = '$_img/logo/logo_mark.png';
  static const logoHorizontal = '$_img/logo/logo_horizontal.png';
  static const logoInverse = '$_img/logo/logo_inverse.png';

  // Ilustrasi
  static const onboarding1 = '$_img/illustrations/onboarding_1.png';
  static const onboarding2 = '$_img/illustrations/onboarding_2.png';
  static const onboarding3 = '$_img/illustrations/onboarding_3.png';
  static const pilihPeran = '$_img/illustrations/pilih_peran.png';
  static const rolePenjual = '$_img/illustrations/role_penjual.png';
  static const rolePembeli = '$_img/illustrations/role_pembeli.png';
  static const homePenjual = '$_img/illustrations/home_penjual.png';
  static const homePembeli = '$_img/illustrations/home_pembeli.png';
  static const cekAi = '$_img/illustrations/cek_ai.png';
  static const jualPangan = '$_img/illustrations/jual_pangan.png';
  static const donasiPangan = '$_img/illustrations/donasi_pangan.png';
  static const mintaBantuan = '$_img/illustrations/minta_bantuan.png';

  // Banner pop up
  static const popupDataBenar = '$_img/popups/data_benar.png';
  static const popupBatal = '$_img/popups/batal.png';
  static const popupOtp = '$_img/popups/otp.png';
  static const popupBerhasil = '$_img/popups/berhasil.png';
  static const popupDaftarBerhasil = '$_img/popups/daftar_berhasil.png';
  static const popupSandiBerhasil = '$_img/popups/sandi_berhasil.png';
  static const popupDisalurkan = '$_img/popups/disalurkan.png';
  static const popupPenerima = '$_img/popups/penerima.png';
  static const popupDonasi = '$_img/popups/donasi.png';
  static const popupDibatalkan = '$_img/popups/dibatalkan.png';
  static const popupGantiAlamat = '$_img/popups/ganti_alamat.png';
  static const popupLogout = '$_img/popups/logout.png';
  static const popupLokasi = '$_img/popups/lokasi.png';

  // Avatar
  static const avatarUser = '$_img/avatars/avatar_user.png';
  static const avatarDriver = '$_img/avatars/avatar_driver.png';
  static const avatarToko = '$_img/avatars/avatar_toko.png';

  // Peta
  static const mapJalan = '$_img/maps/map_jalan.jpg';
  static const mapKota = '$_img/maps/map_kota.jpg';
  static const markerToko = '$_img/maps/marker_toko.png';
  static const markerMotor = '$_img/maps/marker_motor.png';
  static const pinLokasi = '$_img/maps/pin_lokasi.png';

  // Notifikasi & status
  static const notifTerjual = '$_img/misc/notif_terjual.png';
  static const notifDonasi = '$_img/misc/notif_donasi.png';
  static const notifDiterima = '$_img/misc/notif_diterima.png';
  static const notifSiap = '$_img/misc/notif_siap.png';
  static const notifBantuan = '$_img/misc/notif_bantuan.png';
  static const notifDiantar = '$_img/misc/notif_diantar.png';
  static const statusCheck = '$_img/misc/status_check.png';

  // Pengiriman & pembayaran
  static const kirimAmbil = '$_img/misc/kirim_ambil.png';
  static const kirimAntar = '$_img/misc/kirim_antar.png';
  static const kurirShopee = '$_img/misc/kurir_shopee.png';
  static const kurirGosend = '$_img/misc/kurir_gosend.png';
  static const kurirGrab = '$_img/misc/kurir_grab.png';
  static const qris = '$_img/misc/qris.png';

  // Bukti bantuan
  static const buktiYayasan = '$_img/misc/yayasan.jpg';
  static const buktiGubuk = '$_img/misc/gubuk.jpg';
  static const buktiSurat = '$_img/misc/surat.jpg';

  static String kategori(int nomor) => '$_img/misc/kategori_$nomor.png';
  static String pangan(String nama) => '$_img/foods/$nama.jpg';
}

/// Nama ikon SVG di `assets/icons`.
abstract final class AppIcons {
  static const add = 'add';
  static const ai = 'ai';
  static const bank = 'bank';
  static const bell = 'bell';
  static const bot = 'bot';
  static const call = 'call';
  static const camera = 'camera';
  static const cash = 'cash';
  static const chat = 'chat';
  static const chevron = 'chevron_right';
  static const danger = 'danger';
  static const donation = 'donation';
  static const edit = 'edit';
  static const emptyBox = 'empty_box';
  static const image = 'image';
  static const like = 'like';
  static const location = 'location';
  static const moneyBag = 'money_bag';
  static const motorcycle = 'motorcycle';
  static const mute = 'mute';
  static const navCart = 'nav_cart';
  static const navCartPenjual = 'nav_cart_penjual';
  static const navHome = 'nav_home';
  static const navHomePenjual = 'nav_home_penjual';
  static const navOrder = 'nav_order';
  static const navProfile = 'nav_profile';
  static const order = 'order';
  static const pack = 'pack';
  static const password = 'password';
  static const profile = 'profile';
  static const search = 'search';
  static const send = 'send';
  static const shop = 'shop';
  static const sound = 'sound';
}
