import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/help_service.dart';
import '../theme/app_colors.dart';

class HelpStep {
  final IconData icon;
  final String title;
  final String description;
  const HelpStep({
    required this.icon,
    required this.title,
    required this.description,
  });
}

/// Feuille d'aide réutilisable. Auto-affichage à la 1re visite (via [screenKey]),
/// puis ouverture manuelle via le bouton [HelpButton] dans l'app bar.
class HelpSheet {
  HelpSheet._();

  /// Affiche le tutoriel s'il n'a pas encore été vu.
  /// À appeler dans `initState()` après le premier frame.
  static Future<void> showIfFirstTime(
    BuildContext context, {
    required String screenKey,
    required String title,
    required String subtitle,
    required List<HelpStep> steps,
  }) async {
    final seen = await HelpService.isSeen(screenKey);
    if (seen) return;
    if (!context.mounted) return;
    await _show(context,
        screenKey: screenKey,
        title: title,
        subtitle: subtitle,
        steps: steps,
        autoMark: true);
  }

  /// Affiche manuellement le tutoriel (depuis le bouton ❔).
  static Future<void> showManually(
    BuildContext context, {
    required String screenKey,
    required String title,
    required String subtitle,
    required List<HelpStep> steps,
  }) async {
    if (!context.mounted) return;
    HapticFeedback.lightImpact();
    await _show(context,
        screenKey: screenKey,
        title: title,
        subtitle: subtitle,
        steps: steps,
        autoMark: false);
  }

  static Future<void> _show(
    BuildContext context, {
    required String screenKey,
    required String title,
    required String subtitle,
    required List<HelpStep> steps,
    required bool autoMark,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => _HelpSheetContent(
        title: title,
        subtitle: subtitle,
        steps: steps,
      ),
    );
    if (autoMark) {
      await HelpService.markSeen(screenKey);
    }
  }
}

class _HelpSheetContent extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<HelpStep> steps;

  const _HelpSheetContent({
    required this.title,
    required this.subtitle,
    required this.steps,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      expand: false,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 10),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.lightbulb_outline_rounded,
                        color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.darkText)),
                        const SizedBox(height: 2),
                        Text(subtitle,
                            style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.onSurfaceVariant,
                                height: 1.4)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.surfaceContainer),
            // Steps
            Expanded(
              child: ListView.builder(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                itemCount: steps.length,
                itemBuilder: (_, i) => _StepRow(index: i + 1, step: steps[i]),
              ),
            ),
            // CTA
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('J\'ai compris'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(50),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final int index;
  final HelpStep step;
  const _StepRow({required this.index, required this.step});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(step.icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('$index.',
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.outline)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(step.title,
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.darkText)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(step.description,
                    style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.onSurfaceVariant,
                        height: 1.45)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bouton ❔ à placer dans les `actions` d'un AppBar.
class HelpButton extends StatelessWidget {
  final String screenKey;
  final String title;
  final String subtitle;
  final List<HelpStep> steps;

  const HelpButton({
    super.key,
    required this.screenKey,
    required this.title,
    required this.subtitle,
    required this.steps,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Aide',
      icon: const Icon(Icons.help_outline_rounded),
      onPressed: () => HelpSheet.showManually(context,
          screenKey: screenKey,
          title: title,
          subtitle: subtitle,
          steps: steps),
    );
  }
}
