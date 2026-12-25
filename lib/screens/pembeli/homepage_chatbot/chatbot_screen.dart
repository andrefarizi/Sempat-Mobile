import 'package:flutter/material.dart';

import '../../../themes/app_colors.dart';
import '../../../themes/app_shadows.dart';
import '../../../themes/app_text_styles.dart';
import '../../../utils/app_assets.dart';
import '../../../utils/extensions.dart';
import '../../../widgets/common/at.dart';
import '../../../widgets/common/back_pill.dart';
import '../../../widgets/common/sempat_icon.dart';
import '../../../widgets/common/sempat_page.dart';
import '../../shared/chat_screen.dart';

/// Chatbot "Asisten SemPat" dengan pertanyaan siap pakai.
class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key, this.initialQuestion});

  /// Pertanyaan yang langsung diajukan saat dibuka.
  final String? initialQuestion;

  static const apaItuSempat = 'Apa itu SEMPAT?';

  static const answers = {
    apaItuSempat: 'SEMPAT adalah platform yang membantu menghubungkan pangan berlebih dengan orang yang membutuhkan.\n\n'
        'Melalui SEMPAT, pangan yang masih layak konsumsi dapat dijual dengan harga terjangkau atau didonasikan, '
        'sehingga pangan tidak terbuang dan bisa memberikan manfaat bagi lebih banyak orang.\n\n'
        'Kamu bisa menggunakan SEMPAT untuk membeli pangan, mendapatkan bantuan pangan, menjual pangan, atau mendonasikan pangan.',
    'Bagaimana cara membeli pangan?':
        'Buka menu Pangan, pilih pangan yang kamu mau, lalu tekan Beli Pangan. Tentukan pengiriman dan metode pembayaran, kemudian tekan Pesan Pangan.',
    'Bagaimana cara mendapatkan bantuan pangan?':
        'Tekan Minta Bantuan di Beranda atau menu Pangan, isi alasan dan unggah bukti kebutuhan. Pengajuanmu akan ditinjau terlebih dahulu.',
    'Bagaimana cara menjual pangan?':
        'Masuk sebagai Penjual, pilih Jual Pangan, foto panganmu, lalu lengkapi datanya. AI akan memeriksa kondisi dan memberi rekomendasi harga.',
    'Bagaimana cara kerja pengantaran?':
        'Kamu bisa mengambil pangan sendiri atau memilih Diantarkan. Posisi driver dapat dilihat di halaman Pesanan.',
    'Bagaimana SEMPAT memverifikasi pangan?':
        'AI menganalisis foto pangan untuk memperkirakan kondisi dan kelayakannya. Hasilnya tetap perlu dipastikan kembali oleh penjual.',
  };
  static const _fallback =
      'Maaf, aku belum bisa menjawab pertanyaan itu. Coba pilih salah satu pertanyaan di atas.';

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  late final _asked = <String>[?widget.initialQuestion];
  final _input = TextEditingController();
  final _scroll = ScrollController();

  void _ask(String question) {
    final text = question.trim();
    if (text.isEmpty) return;
    setState(() => _asked.add(text));
    _input.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.chatBackground,
        body: Column(
          children: [
            SizedBox(
              height: 114 + context.topShift,
              child: DecoratedBox(
                decoration: BoxDecoration(color: AppColors.background, boxShadow: AppShadows.soft),
                child: Stack(
                  children: [
                    const Positioned(left: 0, right: 0, top: 0, child: StatusStrip()),
                    At(20, 64 + context.topShift, child: const BackPill()),
                    At(95, 64 + context.topShift, child: const _BotAvatar(size: 40, iconSize: 29)),
                    At(148, 69 + context.topShift,
                        child: Text('Asisten SemPat', style: AppText.bold(20, AppColors.black))),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(16, 23, 9, 13),
                children: [
                  _BotRow(gap: 6, child: _Menu(onAsk: _ask)),
                  for (final question in _asked) ...[
                    const SizedBox(height: 45),
                    _UserRow(text: question),
                    const SizedBox(height: 26),
                    Transform.translate(
                      offset: const Offset(-3, 0),
                      child: _BotRow(
                        gap: 6,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(10, 8, 20, 14),
                          child: Text(ChatbotScreen.answers[question] ?? ChatbotScreen._fallback,
                              style: AppText.book(11.5, AppColors.black)),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            ChatInputBar(controller: _input, onSend: () => _ask(_input.text)),
          ],
        ),
      );
}

class _BotAvatar extends StatelessWidget {
  const _BotAvatar({this.size = 26, this.iconSize = 18});

  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
        child: SempatIcon(AppIcons.bot, size: iconSize, color: AppColors.background),
      );
}

class _BotRow extends StatelessWidget {
  const _BotRow({required this.child, required this.gap});

  final Widget child;
  final double gap;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _BotAvatar(),
          SizedBox(width: gap),
          Container(
            width: context.fluid(240, .5),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
            child: child,
          ),
        ],
      );
}

class _UserRow extends StatelessWidget {
  const _UserRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 240),
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
            ),
            child: Text(text, style: AppText.bold(11.5, AppColors.primaryLight)),
          ),
          Image.asset(AppAssets.avatarUser, width: 38, height: 43),
        ],
      );
}

/// Sapaan beserta enam pertanyaan yang dapat ditekan.
class _Menu extends StatelessWidget {
  const _Menu({required this.onAsk});

  final ValueChanged<String> onAsk;

  @override
  Widget build(BuildContext context) {
    final questions = ChatbotScreen.answers.keys.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 19),
          child: Text.rich(
            TextSpan(
              style: AppText.book(11.5, AppColors.black),
              children: [
                const TextSpan(text: 'Halo! Ada yang bisa kubantu?\nPilih pertanyaan atau tanyakan apa saja\ntentang '),
                TextSpan(text: 'SEMPAT', style: AppText.bold(11.5, AppColors.primary)),
              ],
            ),
          ),
        ),
        for (final (i, q) in questions.indexed)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onAsk(q),
            child: Container(
              width: double.infinity,
              height: i == 0 ? 32 : 33,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.centerLeft,
              decoration: i == questions.length - 1
                  ? null
                  : const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.chatLine))),
              child: Text(q.replaceFirst('bantuan pangan?', 'bantuan\npangan?'),
                  style: AppText.bold(11.5, AppColors.primaryDark).copyWith(letterSpacing: -.1)),
            ),
          ),
      ],
    );
  }
}
