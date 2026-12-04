import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart'; 
import 'package:latlong2/latlong.dart'; 
import '../services/gps_service.dart';
import '../models/user_session.dart';

class GpsScreen extends StatefulWidget {
  final String patientId;

  const GpsScreen({Key? key, required this.patientId}) : super(key: key);

  @override
  _GpsScreenState createState() => _GpsScreenState();
}

class _GpsScreenState extends State<GpsScreen> {
  final GpsService _gpsService = GpsService();
  String? jwtToken;
  
  bool _isLoading = false;

  // -- Map Variables --
  final MapController _mapController = MapController();
  List<Marker> _markers = [];
  List<Polyline> _polylines = [];

  // Initial Center 
  final LatLng _initialCenter = const LatLng(30.0444, 31.2357);
  double _currentZoom = 13.0;

  @override
  void initState() {
    super.initState();
    // 1. Extract Token from UserSession
    jwtToken = UserSession.token;
  }

  // Helper method to show error messages
  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // 1. Fetch Last Location
  Future<void> _fetchLastLocation() async {
    if (jwtToken == null) {
      _showErrorSnackBar('JWT Token is missing. Please login again.');
      return;
    }

    setState(() => _isLoading = true);

    final data = await _gpsService.getLastLocation(widget.patientId, jwtToken!);

    setState(() {
      _isLoading = false;
      
      if (data != null && data['lat'] != null) {
        _markers.clear();
        _polylines.clear(); 

        LatLng newLocation = LatLng(data['lat'], data['lon']);

        _markers.add(
          Marker(
            point: newLocation,
            width: 40,
            height: 40,
            child: const Icon(
              Icons.location_pin,
              color: Colors.red,
              size: 40,
            ),
          ),
        );

        _mapController.move(newLocation, 15.0);
      } else {
        _showErrorSnackBar('No location data available for this patient yet.');
      }
    });
  }

  // 2. Fetch Location History (Route)
  Future<void> _fetchHistory() async {
    if (jwtToken == null) {
      _showErrorSnackBar('JWT Token is missing. Please login again.');
      return;
    }

    setState(() => _isLoading = true);

    // Dates for June
    String fromDate = '2026-06-01T00:00:00Z';
    String toDate = '2026-06-30T23:59:59Z';
    final data = await _gpsService.getHistory(widget.patientId, fromDate, toDate, jwtToken!);

    setState(() {
      _isLoading = false;
      
      if (data != null && data.isNotEmpty) {
        _markers.clear();
        _polylines.clear();

        List<LatLng> routePoints = [];

        // Loop through data and extract points
        for (var point in data) {
          if (point['lat'] != null && point['lon'] != null) {
            routePoints.add(LatLng(point['lat'], point['lon']));
          }
        }

        if (routePoints.isNotEmpty) {
          _polylines.add(
            Polyline(
              points: routePoints,
              color: Colors.blueAccent,
              strokeWidth: 4.0,
            ),
          );

          _markers.add(
            Marker(
              point: routePoints.first,
              child: const Icon(Icons.trip_origin, color: Colors.green),
            ),
          );
          _markers.add(
            Marker(
              point: routePoints.last,
              child: const Icon(Icons.location_pin, color: Colors.red),
            ),
          );

          _mapController.move(routePoints.last, 14.0);
        } else {
           _showErrorSnackBar('No valid coordinates found in history.');
        }
      } else {
        _showErrorSnackBar('No location history available for this patient in the selected date range.');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Device Tracker"), 
        centerTitle: true
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _fetchLastLocation,
                  icon: const Icon(Icons.my_location),
                  label: const Text('Last Location'),
                ),
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _fetchHistory,
                  icon: const Icon(Icons.timeline),
                  label: const Text('History'),
                ),
              ],
            ),
          ),
          if (_isLoading) const LinearProgressIndicator(),
          
          Expanded(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _initialCenter,
                initialZoom: _currentZoom,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.alzware.app', 
                ),
                PolylineLayer(polylines: _polylines),
                MarkerLayer(markers: _markers),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
