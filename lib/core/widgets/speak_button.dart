import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/tts_service.dart';
import '../theme/app_colors.dart';

/// Bouton 🔊 / 🔇 qui lit un texte via TTS.
/// Réagit en live à l'état de `TtsService` : pulse quand la lecture est active.
///
/// Usage :
/// ```
/// SpeakButton(text: 'Bonjour, ceci est un test.')
/// ```
class SpeakButton extends StatefulWidget {
  final String text;
  final double size;
  final Color? color;
  final String? tooltip;

  const SpeakButton({
    super.key,
    required this.text,
    this.size = 40,
    this.color,
    this.tooltip,
  });

  @override
  State<SpeakButton> createState() => _SpeakButtonState();
}

class _SpeakButtonState extends State<SpeakButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    TtsService.instance.addListener(_onTtsChange);
  }

  @override
  void dispose() {
    TtsService.instance.removeListener(_onTtsChange);
    _pulse.dispose();
    super.dispose();
  }

  void _onTtsChange() {
    final isActive = TtsService.instance.speakingText ==
        _trim(widget.text);
    if (isActive) {
      if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
    } else {
      if (_pulse.isAnimating) _pulse.reset();
    }
    if (mounted) setState(() {});
  }

  String _trim(String s) =>
      s.replaceAll(RegExp(r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}]', unicode: true), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? AppColors.primary;
    final isActive =
        TtsService.instance.speakingText == _trim(widget.text);

    return Tooltip(
      message: widget.tooltip ??
          (isActive ? 'Arrêter la lecture' : 'Écouter à voix haute'),
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (_, __) {
          final scale = isActive ? 1.0 + _pulse.value * 0.15 : 1.0;
          return Transform.scale(
            scale: scale,
            child: Material(
              color: isActive
                  ? color
                  : color.withValues(alpha: 0.10),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () {
                  HapticFeedback.lightImpact();
                  TtsService.instance.toggle(widget.text);
                },
                child: SizedBox(
                  width: widget.size,
                  height: widget.size,
                  child: Icon(
                    isActive
                        ? Icons.stop_rounded
                        : Icons.volume_up_rounded,
                    color: isActive ? Colors.white : color,
                    size: widget.size * 0.55,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
