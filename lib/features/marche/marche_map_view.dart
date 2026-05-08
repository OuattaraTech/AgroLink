import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/annonces_service.dart';
import '../../core/theme/app_colors.dart';

/// Vue carte des annonces marché (géolocalisation).
/// Reçoit la liste filtrée d'annonces déjà chargée par l'écran parent.
class MarcheMapView extends StatefulWidget {
  final List<Annonce> annonces;
  const MarcheMapView({super.key, required this.annonces});

  @override
  State<MarcheMapView> createState() => _MarcheMapViewState();
}

class _MarcheMapViewState extends State<MarcheMapView> {
  final _mapCtrl = MapController();
  Annonce? _selected;
  LatLng? _userPos;

  // Centre par défaut : Yamoussoukro (capitale CI)
  static const _defaultCenter = LatLng(6.8276, -5.2893);

  @override
  void initState() {
    super.initState();
    _locateMe(silent: true);
  }

  Future<void> _locateMe({bool silent = false}) async {
    if (!silent) HapticFeedback.lightImpact();
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return;
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      if (!mounted) return;
      final me = LatLng(pos.latitude, pos.longitude);
      setState(() => _userPos = me);
      _mapCtrl.move(me, 11);
    } catch (_) {
      // Silencieux : on garde le centre par défaut
    }
  }

  List<Annonce> get _annoncesGeolocalisees => widget.annonces
      .where((a) => a.latitude != null && a.longitude != null)
      .toList();

  // Centre adapté : utilisateur si dispo, sinon moyenne des annonces, sinon défaut
  LatLng get _initialCenter {
    if (_userPos != null) return _userPos!;
    final geo = _annoncesGeolocalisees;
    if (geo.isNotEmpty) {
      final avgLat = geo.map((a) => a.latitude!).reduce((a, b) => a + b) / geo.length;
      final avgLon = geo.map((a) => a.longitude!).reduce((a, b) => a + b) / geo.length;
      return LatLng(avgLat, avgLon);
    }
    return _defaultCenter;
  }

  @override
  Widget build(BuildContext context) {
    final geo = _annoncesGeolocalisees;
    final missing = widget.annonces.length - geo.length;

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapCtrl,
          options: MapOptions(
            initialCenter: _initialCenter,
            initialZoom: 8,
            minZoom: 5,
            maxZoom: 18,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
            onTap: (_, __) => setState(() => _selected = null),
          ),
          children: [
            TileLayer(
              urlTemplate:
                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'ci.agrolink.app',
              maxZoom: 19,
            ),
            // Marker de l'utilisateur
            if (_userPos != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: _userPos!,
                    width: 24, height: 24,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF2563EB),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            // Markers des annonces
            MarkerLayer(
              markers: [
                for (final a in geo)
                  Marker(
                    point: LatLng(a.latitude!, a.longitude!),
                    width: 44, height: 54,
                    alignment: Alignment.topCenter,
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        setState(() => _selected = a);
                        _mapCtrl.move(
                            LatLng(a.latitude!, a.longitude!), 13);
                      },
                      child: _PinMarker(
                        selected: _selected?.id == a.id,
                        prix: a.prix,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),

        // Bouton "Ma position"
        Positioned(
          right: 12,
          bottom: _selected != null ? 200 : 24,
          child: SafeArea(
            child: Material(
              color: Colors.white,
              shape: const CircleBorder(),
              elevation: 4,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => _locateMe(),
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Icon(Icons.my_location_rounded,
                      color: AppColors.primary, size: 24),
                ),
              ),
            ),
          ),
        ),

        // Bandeau "X annonces sans coordonnées"
        if (missing > 0)
          Positioned(
            top: 12, left: 12, right: 12,
            child: SafeArea(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.10),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        size: 16, color: AppColors.outline),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '$missing annonce${missing > 1 ? 's' : ''} '
                        'sans géolocalisation — visible${missing > 1 ? 's' : ''} '
                        'uniquement en vue liste',
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkText),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

        // Carte popup en bas avec aperçu de l'annonce sélectionnée
        if (_selected != null)
          Positioned(
            left: 12, right: 12, bottom: 12,
            child: SafeArea(
              child: _SelectedCard(
                annonce: _selected!,
                onClose: () => setState(() => _selected = null),
                onOpen: () {
                  Navigator.pushNamed(context, AppRoutes.detailProduit,
                      arguments: _selected!.id);
                },
              ),
            ),
          ),

        // Légende OSM (obligatoire)
        Positioned(
          left: 8, bottom: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            color: Colors.white.withValues(alpha: 0.7),
            child: const Text(
              '© OpenStreetMap',
              style: TextStyle(fontSize: 9, color: Colors.black87),
            ),
          ),
        ),
      ],
    );
  }
}

class _PinMarker extends StatelessWidget {
  final bool selected;
  final double prix;
  const _PinMarker({required this.selected, required this.prix});

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.accentOrange : AppColors.primary;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 6,
              ),
            ],
          ),
          child: Text(
            '${prix.toStringAsFixed(0)}F',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800),
          ),
        ),
        // Pointe du pin
        CustomPaint(
          size: const Size(12, 8),
          painter: _PinTipPainter(color: color),
        ),
      ],
    );
  }
}

class _PinTipPainter extends CustomPainter {
  final Color color;
  _PinTipPainter({required this.color});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = ui.Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PinTipPainter old) => old.color != color;
}

class _SelectedCard extends StatelessWidget {
  final Annonce annonce;
  final VoidCallback onOpen;
  final VoidCallback onClose;
  const _SelectedCard({
    required this.annonce,
    required this.onOpen,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final url = annonce.photoPrincipale;
    final lieu = annonce.region != null && annonce.region!.isNotEmpty
        ? annonce.region!
        : annonce.lieu;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 8,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 72, height: 72,
                  child: url != null
                      ? Image.network(url,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const _NoPhoto())
                      : const _NoPhoto(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(annonce.nom,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkText)),
                    const SizedBox(height: 2),
                    Text(
                        '${annonce.vendeurNom ?? '—'}, $lieu',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 11, color: Color(0xFF78716C))),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text('${annonce.prix.toStringAsFixed(0)} FCFA',
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.darkText)),
                        const Text(' /kg',
                            style: TextStyle(
                                fontSize: 11, color: Color(0xFFA8A29E))),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  IconButton(
                    onPressed: onClose,
                    icon: const Icon(Icons.close_rounded, size: 18),
                    visualDensity: VisualDensity.compact,
                  ),
                  const Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: Icon(Icons.chevron_right_rounded,
                        color: AppColors.primary),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoPhoto extends StatelessWidget {
  const _NoPhoto();
  @override
  Widget build(BuildContext context) => Container(
        color: AppColors.surfaceContainer,
        child: const Icon(Icons.image_outlined,
            color: AppColors.outline, size: 24),
      );
}
