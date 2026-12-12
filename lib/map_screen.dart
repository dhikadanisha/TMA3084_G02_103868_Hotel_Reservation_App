import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class HotelMapScreen extends StatefulWidget {
  const HotelMapScreen({super.key});

  @override
  State<HotelMapScreen> createState() => _HotelMapScreenState();
}

class _HotelMapScreenState extends State<HotelMapScreen> {
  static const LatLng _fcsitCenter = LatLng(1.46829, 110.42905);

  final MapController _mapController = MapController();
  double _currentZoom = 15.0;
  double _currentRotation = 0.0;

  LatLng? _userLocation;
  String? _statusMessage;
  bool _isPermissionError = false;

  Future<void> _locateMe(List<QueryDocumentSnapshot> hotels) async {
    // 1. Check if location services (GPS) are enabled
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _isPermissionError = true;
        _statusMessage = 'Location services are disabled. Please turn on GPS to find the nearest hotel.';
      });
      return;
    }

    // 2. Check and request location permissions
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      setState(() {
        _isPermissionError = true;
        _statusMessage = 'Location permission is off. Enable location access in settings to see your position and nearest hotel.';
      });
      return;
    }

    // 3. Get current GPS coordinates
    final Position position = await Geolocator.getCurrentPosition();
    final LatLng userLatLng = LatLng(position.latitude, position.longitude);

    // 4. Find nearest hotel using Geolocator.distanceBetween
    String? nearestName;
    double shortestMeters = double.infinity;

    for (final doc in hotels) {
      final data = doc.data() as Map<String, dynamic>;
      final double? lat = (data['latitude'] as num?)?.toDouble();
      final double? lng = (data['longitude'] as num?)?.toDouble();
      if (lat == null || lng == null) continue;

      final double distance = Geolocator.distanceBetween(
        userLatLng.latitude,
        userLatLng.longitude,
        lat,
        lng,
      );

      if (distance < shortestMeters) {
        shortestMeters = distance;
        nearestName = data['name']?.toString() ?? 'Unnamed Hotel';
      }
    }

    final String distanceText = shortestMeters < 1000
        ? '${shortestMeters.toStringAsFixed(0)} m away'
        : '${(shortestMeters / 1000).toStringAsFixed(2)} km away';

    setState(() {
      _userLocation = userLatLng;
      _isPermissionError = false;
      _statusMessage = nearestName != null
          ? 'Nearest hotel: $nearestName ($distanceText)'
          : 'Location found, but no hotels with coordinates are available.';
    });

    _mapController.move(userLatLng, 15.0);
    _currentZoom = 15.0;
  }

  void _zoomIn() {
    setState(() => _currentZoom += 1.0);
    _mapController.move(_mapController.camera.center, _currentZoom);
  }

  void _zoomOut() {
    setState(() => _currentZoom -= 1.0);
    _mapController.move(_mapController.camera.center, _currentZoom);
  }

  void _rotate45() {
    setState(() => _currentRotation = (_currentRotation + 45.0) % 360.0);
    _mapController.rotate(_currentRotation);
  }

  void _recenterFcsit() {
    setState(() {
      _currentZoom = 15.0;
      _currentRotation = 0.0;
    });
    _mapController.move(_fcsitCenter, _currentZoom);
    _mapController.rotate(0.0);
  }

  @override
  Widget build(BuildContext context) {
    final String mapTilerKey = dotenv.env['MAPTILER_KEY'] ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Hotels Map'),
        actions: [
          IconButton(
            tooltip: 'Center on FCSIT',
            icon: const Icon(Icons.school),
            onPressed: _recenterFcsit,
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('hotels').snapshots(),
        builder: (context, snapshot) {
          final List<QueryDocumentSnapshot> hotelDocs =
              snapshot.data?.docs ?? [];

          // Build markers for all hotels in Firestore
          final List<Marker> markers = [];
          for (final doc in hotelDocs) {
            final data = doc.data() as Map<String, dynamic>;
            final double? lat = (data['latitude'] as num?)?.toDouble();
            final double? lng = (data['longitude'] as num?)?.toDouble();
            if (lat == null || lng == null) continue;

            final String name = data['name']?.toString() ?? 'Hotel';
            final String price = data['price'] != null
                ? 'RM ${data['price']}'
                : '';

            markers.add(
              Marker(
                point: LatLng(lat, lng),
                width: 120,
                height: 65,
                rotate: true,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 3),
                        ],
                      ),
                      child: Text(
                        price.isNotEmpty ? '$name ($price)' : name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Icon(Icons.location_on, color: Colors.red, size: 32),
                  ],
                ),
              ),
            );
          }

          // Add user marker if located
          if (_userLocation != null) {
            markers.add(
              Marker(
                point: _userLocation!,
                width: 80,
                height: 60,
                rotate: true,
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'You',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                        backgroundColor: Colors.white,
                      ),
                    ),
                    Icon(Icons.my_location, color: Colors.blue, size: 30),
                  ],
                ),
              ),
            );
          }

          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: const MapOptions(
                  initialCenter: _fcsitCenter,
                  initialZoom: 15.0,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://api.maptiler.com/maps/openstreetmap/{z}/{x}/{y}.jpg?key=$mapTilerKey',
                    userAgentPackageName: 'com.example.hotel_reservation_app',
                  ),
                  MarkerLayer(markers: markers),
                ],
              ),

              // Status / Nearest Hotel / Permission Denied Banner
              if (_statusMessage != null)
                Positioned(
                  top: 12,
                  left: 12,
                  right: 12,
                  child: Material(
                    elevation: 4,
                    borderRadius: BorderRadius.circular(12),
                    color: _isPermissionError
                        ? Colors.red.shade50
                        : Colors.teal.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Icon(
                            _isPermissionError
                                ? Icons.location_off
                                : Icons.hotel,
                            color: _isPermissionError
                                ? Colors.red.shade700
                                : Colors.teal.shade800,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _statusMessage!,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: _isPermissionError
                                    ? Colors.red.shade900
                                    : Colors.teal.shade900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // Map Control Buttons with Tooltips (Zoom In, Zoom Out, Rotate, Locate Me)
              Positioned(
                right: 16,
                bottom: 24,
                child: Column(
                  children: [
                    FloatingActionButton.small(
                      heroTag: 'zoom_in',
                      tooltip: 'Zoom in',
                      onPressed: _zoomIn,
                      child: const Icon(Icons.add),
                    ),
                    const SizedBox(height: 8),
                    FloatingActionButton.small(
                      heroTag: 'zoom_out',
                      tooltip: 'Zoom out',
                      onPressed: _zoomOut,
                      child: const Icon(Icons.remove),
                    ),
                    const SizedBox(height: 8),
                    FloatingActionButton.small(
                      heroTag: 'rotate_45',
                      tooltip: 'Rotate 45°',
                      onPressed: _rotate45,
                      child: const Icon(Icons.rotate_right),
                    ),
                    const SizedBox(height: 12),
                    FloatingActionButton.extended(
                      heroTag: 'locate_me',
                      tooltip: 'Locate me',
                      onPressed: () => _locateMe(hotelDocs),
                      icon: const Icon(Icons.my_location),
                      label: const Text('Locate me'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
