import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/config/supabase_config.dart';
import '../../core/constants/regions_ci.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/annonces_service.dart';
import '../../core/services/auth_service.dart';
import '../../core/theme/app_colors.dart';

class PublierProduitScreen extends StatefulWidget {
  const PublierProduitScreen({super.key});

  @override
  State<PublierProduitScreen> createState() => _PublierProduitScreenState();
}

class _PublierProduitScreenState extends State<PublierProduitScreen> {
  static const int _maxPhotos = 5;

  final _nom = TextEditingController();
  final _prix = TextEditingController();
  final _stock = TextEditingController();
  final _description = TextEditingController();
  final _lieu = TextEditingController();
  final _phone = TextEditingController();
  final _picker = ImagePicker();

  String? _categorie;
  String? _region;
  bool _locating = false;
  bool _publishing = false;
  double? _lat;
  double? _lon;
  final List<File> _photos = [];

  Future<void> _pickPhoto(ImageSource source) async {
    if (_photos.length >= _maxPhotos) {
      _showMsg('Maximum $_maxPhotos photos.');
      return;
    }
    try {
      final x = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (x == null) return;
      setState(() => _photos.add(File(x.path)));
    } catch (e) {
      _showMsg('Erreur photo : $e');
    }
  }

  void _ajouterPhoto() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.photo_camera_rounded, color: AppColors.primary),
              title: const Text('Prendre une photo'),
              onTap: () { Navigator.pop(ctx); _pickPhoto(ImageSource.camera); },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded, color: AppColors.primary),
              title: const Text('Choisir dans la galerie'),
              onTap: () { Navigator.pop(ctx); _pickPhoto(ImageSource.gallery); },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _detectLocation() async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      final serviceOn = await Geolocator.isLocationServiceEnabled();
      if (!serviceOn) {
        _showMsg('Activez la localisation sur votre appareil.');
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        _showMsg('Permission de localisation refusée.');
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      _lat = pos.latitude;
      _lon = pos.longitude;
      _lieu.text = '${pos.latitude.toStringAsFixed(5)}, ${pos.longitude.toStringAsFixed(5)}';
      _showMsg('Position détectée ✓');
    } catch (e) {
      _showMsg('Erreur: $e');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _showMsg(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  bool _validate() {
    if (_photos.isEmpty) { _showMsg('Ajoutez au moins une photo du produit.'); return false; }
    if (_nom.text.trim().isEmpty) { _showMsg('Nom du produit requis.'); return false; }
    if (_categorie == null) { _showMsg('Sélectionnez une catégorie.'); return false; }
    final prix = double.tryParse(_prix.text.replaceAll(',', '.'));
    final stock = double.tryParse(_stock.text.replaceAll(',', '.'));
    if (prix == null || prix <= 0) { _showMsg('Prix invalide.'); return false; }
    if (stock == null || stock <= 0) { _showMsg('Stock invalide.'); return false; }
    if (_lieu.text.trim().isEmpty) { _showMsg('Lieu de récolte requis.'); return false; }
    if (_region == null) { _showMsg('Sélectionnez une région.'); return false; }
    if (_phone.text.trim().isEmpty) { _showMsg('Numéro de téléphone requis.'); return false; }
    return true;
  }

  Future<void> _publier() async {
    if (_publishing) return;
    if (!_validate()) return;
    if (!SupabaseConfig.isConfigured) {
      _showMsg('Supabase non configuré — publication impossible.');
      return;
    }
    if (!AuthService.isLoggedIn) {
      _showMsg('Connectez-vous en tant que producteur pour publier.');
      Navigator.pushReplacementNamed(context, AppRoutes.connexion);
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() => _publishing = true);
    try {
      final urls = await AnnoncesService.uploadPhotos(_photos);
      await AnnoncesService.create(
        nom: _nom.text.trim(),
        categorie: _categorie!,
        prix: double.parse(_prix.text.replaceAll(',', '.')),
        stock: double.parse(_stock.text.replaceAll(',', '.')),
        description: _description.text.trim(),
        lieu: _lieu.text.trim(),
        region: _region,
        telephone: _phone.text.trim(),
        latitude: _lat,
        longitude: _lon,
        photos: urls,
      );
      if (!mounted) return;
      HapticFeedback.heavyImpact();
      _showMsg('Annonce publiée ✓');
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.marche, (r) => r.isFirst);
    } catch (e) {
      _showMsg('Erreur : $e');
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  Future<void> _apercu() async {
    if (!_validate()) return;
    Navigator.pushNamed(context, AppRoutes.apercuAnnonce, arguments: {
      'nom': _nom.text.trim(),
      'categorie': _categorie,
      'prix': double.parse(_prix.text.replaceAll(',', '.')),
      'stock': double.parse(_stock.text.replaceAll(',', '.')),
      'description': _description.text.trim(),
      'lieu': _lieu.text.trim(),
      'region': _region,
      'telephone': _phone.text.trim(),
      'latitude': _lat,
      'longitude': _lon,
      'photos': _photos.map((f) => f.path).toList(),
    });
  }

  @override
  void dispose() {
    for (final c in [_nom, _prix, _stock, _description, _lieu, _phone]) {
      c.dispose();
    }
    super.dispose();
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
        title: const Text('Publier un produit',
            style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 18)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          _sectionHeader('PHOTOS DU PRODUIT (${_photos.length}/$_maxPhotos)'),
          _photosCard(),
          _sectionHeader('INFORMATIONS GÉNÉRALES'),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _label('NOM DU PRODUIT'),
                const SizedBox(height: 6),
                TextField(
                  controller: _nom,
                  decoration: const InputDecoration(hintText: 'Ex: Tomates Cerises'),
                ),
                const SizedBox(height: 16),
                _label('CATÉGORIE'),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _categorie,
                  hint: const Text('Sélectionner une catégorie'),
                  items: const [
                    DropdownMenuItem(value: 'fruits', child: Text('Fruits')),
                    DropdownMenuItem(value: 'legumes', child: Text('Légumes')),
                    DropdownMenuItem(value: 'cereales', child: Text('Céréales')),
                    DropdownMenuItem(value: 'tubercules', child: Text('Tubercules')),
                  ],
                  onChanged: (v) => setState(() => _categorie = v),
                ),
              ],
            ),
          ),
          _sectionHeader('PRIX ET QUANTITÉ'),
          Row(
            children: [
              Expanded(
                child: _card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('PRIX (FCFA/KG)'),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _prix,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(hintText: '0.00'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('STOCK (KG)'),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _stock,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(hintText: '0'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          _sectionHeader('DÉTAILS DU PRODUIT'),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _label('DESCRIPTION DÉTAILLÉE'),
                const SizedBox(height: 6),
                TextField(
                  controller: _description,
                  minLines: 4,
                  maxLines: 8,
                  decoration: const InputDecoration(
                    hintText:
                        'Décrivez votre produit (variété, méthode de culture, conseils de conservation...)',
                  ),
                ),
              ],
            ),
          ),
          _sectionHeader('LOCALISATION'),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _label('RÉGION'),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _region,
                  isExpanded: true,
                  hint: const Text('Sélectionner une région'),
                  items: [
                    for (final r in regionsCI)
                      DropdownMenuItem(value: r, child: Text(r)),
                  ],
                  onChanged: (v) => setState(() => _region = v),
                ),
                const SizedBox(height: 16),
                _label('LIEU DE RÉCOLTE (VILLE / VILLAGE)'),
                const SizedBox(height: 6),
                TextField(
                  controller: _lieu,
                  decoration: const InputDecoration(
                    hintText: 'Ex: Daloa, Gagnoa...',
                    prefixIcon: Icon(Icons.location_on_rounded, color: AppColors.primary),
                  ),
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: _locating ? null : _detectLocation,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    height: 90,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_locating)
                              const SizedBox(
                                width: 14, height: 14,
                                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                              )
                            else
                              const Icon(Icons.my_location_rounded, size: 16, color: AppColors.primary),
                            const SizedBox(width: 6),
                            Text(_locating ? 'LOCALISATION...' : 'DÉTECTER MA POSITION GPS',
                                style: const TextStyle(
                                    fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: 0.5)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          _sectionHeader('CONTACT DU PRODUCTEUR'),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _label('NUMÉRO DE TÉLÉPHONE (visible par les acheteurs)'),
                const SizedBox(height: 6),
                TextField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    hintText: '+225 07...',
                    prefixIcon: Icon(Icons.call_rounded, color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton.icon(
                onPressed: _publishing ? null : _apercu,
                icon: const Icon(Icons.visibility_rounded),
                label: const Text("Aperçu de l'annonce"),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primaryContainer, width: 2),
                  foregroundColor: AppColors.primaryContainer,
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: _publishing ? null : _publier,
                icon: _publishing
                    ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(_publishing ? "Publication..." : "Publier l'annonce"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryContainer,
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _photosCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_photos.isEmpty)
            InkWell(
              onTap: _ajouterPhoto,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 2),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: const Icon(Icons.photo_camera_rounded, color: AppColors.primary, size: 32),
                    ),
                    const SizedBox(height: 10),
                    const Text('Ajouter des photos',
                        style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 15)),
                    const SizedBox(height: 4),
                    const Text('Appareil photo ou galerie — 1 à 5 photos',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.outline, fontSize: 12)),
                  ],
                ),
              ),
            )
          else
            SizedBox(
              height: 110,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _photos.length + (_photos.length < _maxPhotos ? 1 : 0),
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  if (i == _photos.length) {
                    return InkWell(
                      onTap: _ajouterPhoto,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 110,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 2),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo_rounded, color: AppColors.primary),
                            SizedBox(height: 4),
                            Text('Ajouter',
                                style: TextStyle(
                                    color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 11)),
                          ],
                        ),
                      ),
                    );
                  }
                  return Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          _photos[i],
                          width: 110,
                          height: 110,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: InkWell(
                          onTap: () => setState(() => _photos.removeAt(i)),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
                          ),
                        ),
                      ),
                      if (i == 0)
                        Positioned(
                          bottom: 4,
                          left: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text('PRINCIPALE',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 8, fontWeight: FontWeight.w800)),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String t) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(t,
              style: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: 0.8)),
        ),
      );

  Widget _label(String t) => Text(t,
      style: const TextStyle(
          fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.onSurfaceVariant, letterSpacing: 0.6));

  Widget _card({required Widget child}) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.3)),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2))],
        ),
        child: child,
      );
}
