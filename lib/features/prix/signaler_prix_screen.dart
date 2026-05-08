import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/config/supabase_config.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/prix_service.dart';
import '../../core/theme/app_colors.dart';

class SignalerPrixScreen extends StatefulWidget {
  const SignalerPrixScreen({super.key});

  @override
  State<SignalerPrixScreen> createState() => _SignalerPrixScreenState();
}

class _SignalerPrixScreenState extends State<SignalerPrixScreen> {
  String? _produit;
  final _marche = TextEditingController();
  final _lieu = TextEditingController();
  final _prix = TextEditingController();
  final _observation = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _marche.dispose();
    _lieu.dispose();
    _prix.dispose();
    _observation.dispose();
    super.dispose();
  }

  void _msg(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _submit() async {
    if (_sending) return;
    if (!SupabaseConfig.isConfigured) {
      _msg('Supabase non configuré.');
      return;
    }
    if (!AuthService.isLoggedIn) {
      _msg('Connectez-vous en tant que producteur.');
      return;
    }
    if (_produit == null) { _msg('Choisissez un produit.'); return; }
    final prix = double.tryParse(_prix.text.replaceAll(',', '.'));
    if (prix == null || prix <= 0) { _msg('Prix invalide.'); return; }
    if (_marche.text.trim().isEmpty) { _msg('Nom du marché requis.'); return; }
    if (_lieu.text.trim().isEmpty) { _msg('Lieu (ville / région) requis.'); return; }

    setState(() => _sending = true);
    try {
      final result = await PrixService.signaler(
        produit: _produit!,
        marche: _marche.text.trim(),
        lieu: _lieu.text.trim(),
        prix: prix,
        observation: _observation.text.trim(),
      );
      if (!mounted) return;
      _showConfirmDialog(result);
    } catch (e) {
      _msg('Échec : $e');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _showConfirmDialog(PrixSignale r) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            Icon(_statusIcon(r.status), color: _statusColor(r.status)),
            const SizedBox(width: 8),
            Text(_statusTitle(r.status)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Merci pour votre contribution ${r.produit.isNotEmpty ? '— ${r.produit}' : ''}.'),
            const SizedBox(height: 8),
            if (r.status == PrixStatus.enAttente)
              const Text(
                'La moyenne officielle de cette semaine n\'est pas encore publiée. '
                'Votre prix sera comparé dès qu\'elle sera disponible.',
                style: TextStyle(fontSize: 13, color: AppColors.onSurfaceVariant),
              )
            else if (r.prixOfficiel != null)
              Text(
                'Prix officiel : ${r.prixOfficiel!.toStringAsFixed(0)} FCFA/kg\n'
                'Écart : ${r.ecartPct!.toStringAsFixed(1)} %',
                style: const TextStyle(fontSize: 13, color: AppColors.onSurfaceVariant),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context, true);
            },
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Signaler un prix',
            style: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _infoBanner(),
              const SizedBox(height: 16),
              _label('PRODUIT VIVRIER'),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _produit,
                decoration: const InputDecoration(),
                hint: const Text('Choisir un produit'),
                items: [
                  for (final p in PrixService.vivriers)
                    DropdownMenuItem(value: p, child: Text(p)),
                ],
                onChanged: (v) => setState(() => _produit = v),
              ),
              const SizedBox(height: 16),
              _label('MARCHÉ LOCAL'),
              const SizedBox(height: 6),
              TextField(
                controller: _marche,
                decoration: const InputDecoration(hintText: 'Ex : Marché de Gouro'),
              ),
              const SizedBox(height: 16),
              _label('VILLE / RÉGION'),
              const SizedBox(height: 6),
              TextField(
                controller: _lieu,
                decoration: const InputDecoration(hintText: 'Ex : Yamoussoukro, Lacs'),
              ),
              const SizedBox(height: 16),
              _label('PRIX CONSTATÉ (FCFA/kg)'),
              const SizedBox(height: 6),
              TextField(
                controller: _prix,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                decoration: const InputDecoration(hintText: '0'),
              ),
              const SizedBox(height: 16),
              _label('OBSERVATION (FACULTATIF)'),
              const SizedBox(height: 6),
              TextField(
                controller: _observation,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Qualité, rareté, transport, etc.',
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _sending ? null : _submit,
                child: _sending
                    ? const SizedBox(
                        height: 22, width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                      )
                    : const Text('Envoyer le signalement'),
              ),
              const SizedBox(height: 12),
              const Text(
                'Votre signalement sera comparé à la moyenne hebdomadaire officielle OCPV-CI '
                'pour validation automatique (tolérance ±15 %).',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppColors.outline, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoBanner() => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.primaryFixed.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Icon(Icons.campaign_rounded, color: AppColors.primary),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Partagez les prix observés sur votre marché local. '
                'Les moyennes officielles confirment ou corrigent vos données.',
                style: TextStyle(fontSize: 13, color: AppColors.darkText, height: 1.4),
              ),
            ),
          ],
        ),
      );

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(left: 2),
        child: Text(t,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: AppColors.outline,
            )),
      );
}

IconData _statusIcon(PrixStatus s) {
  switch (s) {
    case PrixStatus.valide:
      return Icons.verified_rounded;
    case PrixStatus.ecart:
      return Icons.warning_amber_rounded;
    case PrixStatus.enAttente:
      return Icons.hourglass_top_rounded;
  }
}

Color _statusColor(PrixStatus s) {
  switch (s) {
    case PrixStatus.valide:
      return AppColors.primary;
    case PrixStatus.ecart:
      return AppColors.accentOrange;
    case PrixStatus.enAttente:
      return AppColors.outline;
  }
}

String _statusTitle(PrixStatus s) {
  switch (s) {
    case PrixStatus.valide:
      return 'Prix validé';
    case PrixStatus.ecart:
      return 'Écart important';
    case PrixStatus.enAttente:
      return 'En attente de validation';
  }
}
