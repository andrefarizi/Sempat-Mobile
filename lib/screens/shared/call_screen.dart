import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import '../../utils/extensions.dart';
import '../../widgets/common/at.dart';
import '../../widgets/common/sempat_icon.dart';
import '../../widgets/common/sempat_page.dart';

/// Layar panggilan suara.
class CallScreen extends StatefulWidget {
  const CallScreen({super.key, required this.role, required this.name, required this.avatar});

  final String role;
  final String name;
  final String avatar;

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  int _seconds = 2;
  bool _speaker = false;
  bool _muted = false;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() => _seconds++));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String get _duration =>
      '${(_seconds ~/ 60).toString().padLeft(2, '0')}:${(_seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final shift = context.topShift;
    final toko = widget.avatar == AppAssets.avatarToko;
    final avatarSize = toko ? const Size(133, 133) : const Size(143, 162);
    return Scaffold(
      body: Stack(
        children: [
          const Positioned(left: 0, right: 0, top: 0, child: StatusStrip()),
          Positioned(
            left: context.fluid(83, .5),
            width: 236,
            top: 134 + shift + math.max(0, context.heightDelta * .3),
            child: Column(
              children: [
                Text(widget.role, style: AppText.bold(18, AppColors.secondary)),
                SizedBox.fromSize(size: avatarSize, child: Image.asset(widget.avatar, fit: BoxFit.contain)),
                Text(widget.name,
                    textAlign: TextAlign.center, style: AppText.display(24, AppColors.black)),
                Text(_duration, style: AppText.bold(16, AppColors.textMuted)),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 125 + context.bottomExtra,
            height: 88,
            child: Stack(
              children: [
                At(33, 14,
                    pin: .5,
                    child: _RoundButton(
                      icon: AppIcons.sound,
                      iconSize: 37,
                      active: _speaker,
                      onTap: () => setState(() => _speaker = !_speaker),
                    )),
                At(151, 0,
                    pin: .5,
                    child: GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        width: 99,
                        height: 88,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.hangUp,
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: const SempatIcon(AppIcons.call, size: 50, color: AppColors.background),
                      ),
                    )),
                At(295, 14,
                    pin: .5,
                    child: _RoundButton(
                      icon: AppIcons.mute,
                      iconSize: 31,
                      active: _muted,
                      onTap: () => setState(() => _muted = !_muted),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.iconSize, required this.active, required this.onTap});

  final String icon;
  final double iconSize;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 73,
          height: 60,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppColors.primary : AppColors.field,
            borderRadius: BorderRadius.circular(100),
          ),
          child: SempatIcon(icon, size: iconSize, color: active ? Colors.white : AppColors.textStrong),
        ),
      );
}
