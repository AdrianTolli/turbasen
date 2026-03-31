import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

class MapPickerScreen extends StatefulWidget {
  final double? initialLatitude;
  final double? initialLongitude;

  const MapPickerScreen({super.key, this.initialLatitude, this.initialLongitude});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  double? _selectedLat;
  double? _selectedLng;
  CircleAnnotationManager? _annotationManager;
  CircleAnnotation? _currentAnnotation;

  Point get _initialCenter => Point(
        coordinates: Position(
          widget.initialLongitude ?? 8.0,
          widget.initialLatitude ?? 62.0,
        ),
      );

  double get _initialZoom =>
      (widget.initialLatitude != null && widget.initialLongitude != null) ? 12.0 : 5.0;

  @override
  void initState() {
    super.initState();
    _selectedLat = widget.initialLatitude;
    _selectedLng = widget.initialLongitude;
  }

  void _onMapCreated(MapboxMap mapboxMap) async {
    _annotationManager =
        await mapboxMap.annotations.createCircleAnnotationManager();

    // Place initial marker if editing
    if (_selectedLat != null && _selectedLng != null) {
      await _placeMarker(_selectedLat!, _selectedLng!);
    }

    // Listen for map taps
    mapboxMap.setOnMapTapListener((context) {
      final lat = context.point.coordinates.lat.toDouble();
      final lng = context.point.coordinates.lng.toDouble();
      setState(() {
        _selectedLat = lat;
        _selectedLng = lng;
      });
      _placeMarker(lat, lng);
    });
  }

  Future<void> _placeMarker(double lat, double lng) async {
    final manager = _annotationManager;
    if (manager == null) return;

    // Remove existing marker
    if (_currentAnnotation != null) {
      await manager.delete(_currentAnnotation!);
    }

    _currentAnnotation = await manager.create(
      CircleAnnotationOptions(
        geometry: Point(coordinates: Position(lng, lat)),
        circleRadius: 14,
        circleColor: Colors.red.toARGB32(),
        circleStrokeWidth: 3,
        circleStrokeColor: Colors.white.toARGB32(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Velg plassering'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          MapWidget(
            cameraOptions: CameraOptions(
              center: _initialCenter,
              zoom: _initialZoom,
            ),
            onMapCreated: _onMapCreated,
          ),
          if (_selectedLat != null && _selectedLng != null)
            Positioned(
              bottom: 24,
              left: 16,
              right: 16,
              child: ElevatedButton.icon(
                onPressed: () {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      Navigator.of(context).pop(<String, double>{
                        'latitude': _selectedLat!,
                        'longitude': _selectedLng!,
                      });
                    }
                  });
                },
                icon: const Icon(Icons.check),
                label: Text(
                  'Bekreft (${_selectedLat!.toStringAsFixed(5)}, ${_selectedLng!.toStringAsFixed(5)})',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
