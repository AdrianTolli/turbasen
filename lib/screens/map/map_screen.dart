import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import '../../models/destination_model.dart';
import '../../utils/constants.dart';
import '../../providers/challenge_provider.dart';
import '../../providers/destination_provider.dart';
import '../../providers/checkin_provider.dart';
import '../../providers/location_provider.dart';
import 'challenges_modal.dart';
import 'destination_bottom_sheet.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

bool get _isMapSupported =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
     defaultTargetPlatform == TargetPlatform.iOS);

class _MapScreenState extends ConsumerState<MapScreen> {
  PointAnnotationManager? _annotationManager;
  final Map<String, Destination> _annotationDestinations = {};
  List<PointAnnotation?> _currentAnnotations = [];
  MapboxMap? _mapboxMap;
  bool _imagesAdded = false;
  bool _isReady = false;
  bool _listenersSetUp = false;
  bool _isSearching = false;
  String _searchQuery = '';
  final _searchController = TextEditingController();
  Set<String> _selectedTags = {};

  static const _markerSize = 96.0;

  Future<Uint8List> _renderMarkerImage(Color color, IconData icon) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final size = _markerSize;
    final pinWidth = size * 0.7;
    final pinHeight = size;

    // Teardrop shape
    final path = Path();
    final cx = size / 2;
    final radius = pinWidth / 2;
    // Top circle
    path.addArc(
      Rect.fromCircle(center: Offset(cx, radius), radius: radius),
      3.14159, // pi
      3.14159, // pi (half circle, top)
    );
    // Right curve to bottom point
    path.quadraticBezierTo(cx + radius, radius + radius * 0.8, cx, pinHeight - 4);
    // Left curve back up
    path.quadraticBezierTo(cx - radius, radius + radius * 0.8, cx - radius, radius);
    path.close();

    // Shadow
    final shadowPaint = Paint()
      ..color = Colors.black26
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.save();
    canvas.translate(2, 2);
    canvas.drawPath(path, shadowPaint);
    canvas.restore();

    // Fill
    final fillPaint = Paint()..color = color;
    canvas.drawPath(path, fillPaint);

    // Border
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawPath(path, borderPaint);

    // Icon
    final iconPainter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: radius * 0.9,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    iconPainter.layout();
    iconPainter.paint(
      canvas,
      Offset(cx - iconPainter.width / 2, radius - iconPainter.height / 2),
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(size.toInt(), size.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  void _onMapCreated(MapboxMap mapboxMap) async {
    _mapboxMap = mapboxMap;

    await mapboxMap.location.updateSettings(
      LocationComponentSettings(
        enabled: true,
        pulsingEnabled: true,
      ),
    );

    // Add custom marker images to the map style
    if (!_imagesAdded) {
      final visitedImage = await _renderMarkerImage(
        const Color(0xFF4CAF50), // Green
        Icons.terrain,
      );
      final unvisitedImage = await _renderMarkerImage(
        const Color(0xFF78909C), // Blue-grey
        Icons.terrain,
      );
      await mapboxMap.style.addStyleImage(
        'marker-visited',
        1.0,
        MbxImage(width: _markerSize.toInt(), height: _markerSize.toInt(), data: visitedImage),
        false,
        [],
        [],
        null,
      );
      await mapboxMap.style.addStyleImage(
        'marker-unvisited',
        1.0,
        MbxImage(width: _markerSize.toInt(), height: _markerSize.toInt(), data: unvisitedImage),
        false,
        [],
        [],
        null,
      );
      _imagesAdded = true;
    }

    _annotationManager = await mapboxMap.annotations.createPointAnnotationManager();
    _annotationManager?.tapEvents(onTap: (annotation) {
      final destination = _annotationDestinations[annotation.id];
      if (destination != null) {
        _showDestinationSheet(destination);
      }
    });

    // Center map on user's position
    final locationService = ref.read(locationServiceProvider);
    final hasPermission = await locationService.checkAndRequestPermission();
    if (hasPermission) {
      try {
        final position = await locationService.getCurrentPosition();
        await mapboxMap.setCamera(
          CameraOptions(
            center: Point(coordinates: Position(position.longitude, position.latitude)),
            zoom: 10.0,
          ),
        );
      } catch (_) {}
    }

    // Load markers — if data is already available, use it immediately;
    // otherwise listen for the first emission
    final destinations = ref.read(destinationsProvider).valueOrNull;
    final visited = ref.read(userVisitedDestinationIdsProvider).valueOrNull;
    if (destinations != null && visited != null) {
      _updateMarkers(destinations, visited);
      if (mounted) setState(() => _isReady = true);
    } else {
      ref.listenManual(destinationsProvider, (_, next) {
        final dests = next.valueOrNull;
        final vis = ref.read(userVisitedDestinationIdsProvider).valueOrNull ?? {};
        if (dests != null) {
          _updateMarkers(dests, vis);
          if (mounted) setState(() => _isReady = true);
        }
      });
    }
  }

  void _showDestinationSheet(Destination destination) {
    showModalBottomSheet(
      context: context,
      builder: (_) => DestinationBottomSheet(destination: destination),
    );
  }

  void _showTagFilter() {
    final destinations = ref.read(destinationsProvider).valueOrNull ?? [];
    final allTags = <String>{};
    for (final d in destinations) {
      for (final t in d.tags) {
        allTags.add(t.toLowerCase());
      }
    }

    final fylkeTags = allTags
        .where((t) => kFylkeTags.contains(t))
        .toList()
      ..sort();
    final andreTags = allTags
        .where((t) => !kFylkeTags.contains(t))
        .toList()
      ..sort();

    var tempSelected = Set<String>.from(_selectedTags);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.3,
          maxChildSize: 0.85,
          expand: false,
          builder: (context, scrollController) => Padding(
            padding: EdgeInsets.fromLTRB(
                16, 16, 16, 16 + MediaQuery.of(context).viewPadding.bottom),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Filtrer etter tag',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    if (tempSelected.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          setModalState(() => tempSelected = {});
                        },
                        child: const Text('Nullstill'),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (fylkeTags.isNotEmpty) ...[
                          Text('Fylker',
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey[700],
                                  fontSize: 13)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: fylkeTags.map((tag) {
                              final selected = tempSelected.contains(tag);
                              return FilterChip(
                                label: Text(tag),
                                selected: selected,
                                selectedColor: Colors.green.shade100,
                                checkmarkColor: Colors.green,
                                onSelected: (value) {
                                  setModalState(() {
                                    if (value) {
                                      tempSelected.add(tag);
                                    } else {
                                      tempSelected.remove(tag);
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (andreTags.isNotEmpty) ...[
                          Text('Andre',
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey[700],
                                  fontSize: 13)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: andreTags.map((tag) {
                              final selected = tempSelected.contains(tag);
                              return FilterChip(
                                label: Text(tag),
                                selected: selected,
                                selectedColor: Colors.green.shade100,
                                checkmarkColor: Colors.green,
                                onSelected: (value) {
                                  setModalState(() {
                                    if (value) {
                                      tempSelected.add(tag);
                                    } else {
                                      tempSelected.remove(tag);
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() => _selectedTags = tempSelected);
                    // Re-render markers with filter
                    final dests =
                        ref.read(destinationsProvider).valueOrNull ?? [];
                    final vis = ref
                            .read(userVisitedDestinationIdsProvider)
                            .valueOrNull ??
                        {};
                    _updateMarkers(dests, vis);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Bruk filter'),
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    final destinations = ref.read(destinationsProvider).valueOrNull ?? [];
    final query = _searchQuery.toLowerCase();
    final filtered = destinations
        .where((d) => d.name.toLowerCase().contains(query))
        .take(8)
        .toList();

    if (filtered.isEmpty) return const SizedBox.shrink();

    return Material(
      elevation: 4,
      child: ListView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: filtered.length,
        itemBuilder: (_, i) {
          final dest = filtered[i];
          return ListTile(
            dense: true,
            leading: const Icon(Icons.location_on, size: 20),
            title: Text(dest.name),
            subtitle: Text('${dest.elevation.toInt()} moh'),
            onTap: () {
              setState(() {
                _isSearching = false;
                _searchQuery = '';
                _searchController.clear();
              });
              _mapboxMap?.flyTo(
                CameraOptions(
                  center: Point(
                      coordinates:
                          Position(dest.longitude, dest.latitude)),
                  zoom: 13.0,
                ),
                MapAnimationOptions(duration: 1500),
              );
            },
          );
        },
      ),
    );
  }

  void _showChallengesModal() {
    showModalBottomSheet(
      context: context,
      builder: (_) => ChallengesModal(
        onFlyToDestination: (destination) {
          _mapboxMap?.flyTo(
            CameraOptions(
              center: Point(
                  coordinates:
                      Position(destination.longitude, destination.latitude)),
              zoom: 13.0,
            ),
            MapAnimationOptions(duration: 3000),
          );
        },
      ),
    );
  }

  void _updateMarkers(List<Destination> destinations, Set<String> visitedIds) async {
    final manager = _annotationManager;
    if (manager == null) return;

    if (_currentAnnotations.isNotEmpty) {
      await manager.deleteAll();
      _currentAnnotations = [];
      _annotationDestinations.clear();
    }

    final options = <PointAnnotationOptions>[];
    final destList = <Destination>[];

    final filtered = _selectedTags.isEmpty
        ? destinations
        : destinations.where((d) =>
            d.tags.any((t) => _selectedTags.contains(t.toLowerCase()))).toList();

    for (final dest in filtered) {
      final isVisited = visitedIds.contains(dest.id);
      options.add(
        PointAnnotationOptions(
          geometry: Point(coordinates: Position(dest.longitude, dest.latitude)),
          iconImage: isVisited ? 'marker-visited' : 'marker-unvisited',
          iconSize: 0.5,
          iconAnchor: IconAnchor.BOTTOM,
        ),
      );
      destList.add(dest);
    }

    final annotations = await manager.createMulti(options);
    _currentAnnotations = annotations;

    for (var i = 0; i < annotations.length; i++) {
      final annotation = annotations[i];
      if (annotation != null) {
        _annotationDestinations[annotation.id] = destList[i];
      }
    }
  }

  void _setupListeners() {
    if (_listenersSetUp) return;
    _listenersSetUp = true;

    ref.listenManual(destinationsProvider, (_, next) {
      final dests = next.valueOrNull;
      final vis = ref.read(userVisitedDestinationIdsProvider).valueOrNull ?? {};
      if (dests != null && _annotationManager != null) {
        _updateMarkers(dests, vis);
      }
    });

    ref.listenManual(userVisitedDestinationIdsProvider, (_, next) {
      final vis = next.valueOrNull;
      final dests = ref.read(destinationsProvider).valueOrNull;
      if (vis != null && dests != null && _annotationManager != null) {
        _updateMarkers(dests, vis);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Keep providers alive
    ref.watch(destinationsProvider);
    ref.watch(userVisitedDestinationIdsProvider);
    final activeChallengeCount = ref.watch(activeChallengesProvider).length;

    _setupListeners();

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                cursorColor: Colors.white,
                decoration: const InputDecoration(
                  hintText: 'S\u00f8k destinasjoner...',
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
                onChanged: (v) => setState(() => _searchQuery = v),
              )
            : const Text('Kart'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          if (_isSearching)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => setState(() {
                _isSearching = false;
                _searchQuery = '';
                _searchController.clear();
              }),
            )
          else ...[
            IconButton(
              icon: Badge(
                isLabelVisible: _selectedTags.isNotEmpty,
                label: Text('${_selectedTags.length}'),
                child: const Icon(Icons.filter_list),
              ),
              onPressed: _showTagFilter,
            ),
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () => setState(() => _isSearching = true),
            ),
          ],
        ],
      ),
      body: _isMapSupported
          ? Stack(
              children: [
                MapWidget(
                  styleUri: Theme.of(context).brightness == Brightness.dark
                      ? MapboxStyles.DARK
                      : MapboxStyles.STANDARD,
                  cameraOptions: CameraOptions(
                    center: Point(coordinates: Position(8.0, 62.0)),
                    zoom: 5.0,
                  ),
                  onMapCreated: _onMapCreated,
                ),
                if (!_isReady)
                  const ColoredBox(
                    color: Colors.white,
                    child: Center(child: CircularProgressIndicator(color: Colors.green)),
                  ),
                Positioned(
                  bottom: 12,
                  right: 12,
                  child: GestureDetector(
                    onTap: _showChallengesModal,
                    child: Badge(
                      isLabelVisible: activeChallengeCount > 0,
                      label: Text('$activeChallengeCount'),
                      child: Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.emoji_events,
                          color: Colors.green,
                          size: 26,
                        ),
                      ),
                    ),
                  ),
                ),
                if (_isSearching && _searchQuery.isNotEmpty)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: _buildSearchResults(),
                  ),
              ],
            )
          : const Center(
              child: Text('Kart st\u00f8ttes ikke p\u00e5 denne plattformen.\nVennligst bruk Android eller iOS.', textAlign: TextAlign.center),
            ),
    );
  }
}
