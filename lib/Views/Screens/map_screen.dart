import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';


import '../../Core/Services/location_storage.dart';
import '../../Core/models/saved_location.dart';
import 'location_picker_screen.dart' hide SavedLocation;

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  List<SavedLocation> _savedLocations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSavedLocations();
  }

  Future<void> _loadSavedLocations() async {
    setState(() {
      _isLoading = true;
    });

    final locations = await LocationStorage.getSavedLocations();

    setState(() {
      _savedLocations = locations;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Yemen Map'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.brown,
        elevation: 0,
        actions: [
          // Button to open location picker
          IconButton(
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => LocationPickerScreen(
                    initialLocations: _savedLocations,
                  ),
                ),
              );

              // Reload locations when returning
              if (result == true || result == null) {
                await _loadSavedLocations();
              }
            },
            icon: Icon(Icons.add_location),
            tooltip: 'Add Location',
          ),

          // Button to view saved locations
          if (_savedLocations.isNotEmpty)
            IconButton(
              onPressed: _showSavedLocationsList,
              icon: Icon(Icons.list),
              tooltip: 'Saved Locations',
            ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _buildMap(),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildMap() {
    return GoogleMap(
      onMapCreated: (controller) {
        _controller.complete(controller);
      },
      initialCameraPosition: CameraPosition(
        target: LatLng(15.3699159, 44.1837039), // Yemen coordinates
        zoom: 12,
      ),
      markers: _getMarkers(),
      polylines: _getPolylines(),
      myLocationEnabled: true,
      myLocationButtonEnabled: true,
      zoomControlsEnabled: true,
      onTap: (LatLng position) {
        // Optional: Add tap to create location
        _showAddLocationDialog(position);
      },
    );
  }

  Set<Marker> _getMarkers() {
    final Set<Marker> markers = {};

    // Add your existing palace markers
    markers.addAll({
      Marker(
        infoWindow: InfoWindow(title: "Khadeeja's Palace مدينة ثلاء التاريخية بجانب القصر"),
        markerId: MarkerId("Palace1"),
        position: LatLng(15.571347, 43.8994363),
      ),
      Marker(
        infoWindow: InfoWindow(title: "Khadeeja's Palace مدينة ثلاء التاريخية بجانب الحصن"),
        markerId: MarkerId("Palace2"),
        position: LatLng(15.571347, 43.8994300),
      ),
      Marker(
        infoWindow: InfoWindow(title: "Khadeeja's Palace مدينة ثلاء التاريخية بجانب شبام كوكبان"),
        markerId: MarkerId("Palace3"),
        position: LatLng(15.571347, 43.8994463),
      ),
    });

    // Add saved locations markers
    for (var location in _savedLocations) {
      markers.add(
        Marker(
          markerId: MarkerId(location.id),
          position: location.position,
          infoWindow: InfoWindow(title: location.name),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          onTap: () => _showLocationDetails(location),
        ),
      );
    }

    return markers;
  }

  Set<Polyline> _getPolylines() {
    final Set<Polyline> polylines = {};

    // Add your existing polyline
    polylines.add(
      Polyline(
        polylineId: PolylineId("route1"),
        points: [
          LatLng(15.3653837, 44.1902534),
          LatLng(15.3648109, 44.1887664),
          LatLng(15.3699159, 44.1837039),
        ],
        color: Colors.blue,
        width: 3,
      ),
    );

    // Add polyline connecting saved locations (if more than 1)
    if (_savedLocations.length > 1) {
      final points = _savedLocations.map((loc) => loc.position).toList();
      polylines.add(
        Polyline(
          polylineId: PolylineId("saved_locations_route"),
          points: points,
          color: Colors.green,
          width: 3,
          geodesic: true,
        ),
      );
    }

    return polylines;
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton(
      onPressed: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => LocationPickerScreen(
              initialLocations: _savedLocations,
            ),
          ),
        );

        if (result == true || result == null) {
          await _loadSavedLocations();
        }
      },
      child: Icon(Icons.add_location_alt),
      backgroundColor: Colors.brown,
      tooltip: 'Add New Location',
    );
  }

  void _showAddLocationDialog(LatLng position) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Location'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Add this location to saved locations?'),
            SizedBox(height: 10),
            Text(
              'Lat: ${position.latitude.toStringAsFixed(6)}\n'
                  'Lng: ${position.longitude.toStringAsFixed(6)}',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _navigateToAddLocationScreen(position);
            },
            child: Text('Add'),
          ),
        ],
      ),
    );
  }

  void _navigateToAddLocationScreen(LatLng position) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LocationPickerScreen(
          initialLocations: _savedLocations,
          // You might want to pass the preselected position
        ),
      ),
    );

    if (result == true || result == null) {
      await _loadSavedLocations();
    }
  }

  void _showLocationDetails(SavedLocation location) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(location.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Coordinates:'),
            Text('Latitude: ${location.position.latitude.toStringAsFixed(6)}'),
            Text('Longitude: ${location.position.longitude.toStringAsFixed(6)}'),
            if (location.address.isNotEmpty)
              Text('Address: ${location.address}'),
            SizedBox(height: 10),
            Text(
              'Added: ${location.createdAt.toString().split(' ')[0]}',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await LocationStorage.removeLocation(location.id);
              await _loadSavedLocations();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Location removed'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            child: Text(
              'Remove',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _showSavedLocationsList() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Saved Locations (${_savedLocations.length})',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: _savedLocations.length,
                itemBuilder: (context, index) {
                  final location = _savedLocations[index];
                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      leading: Icon(Icons.location_on, color: Colors.green),
                      title: Text(location.name),
                      subtitle: Text(
                        '${location.position.latitude.toStringAsFixed(4)}, '
                            '${location.position.longitude.toStringAsFixed(4)}',
                      ),
                      trailing: IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          await LocationStorage.removeLocation(location.id);
                          await _loadSavedLocations();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Location removed'),
                              backgroundColor: Colors.orange,
                            ),
                          );
                        },
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        _moveCameraToPosition(location.position);
                      },
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Close'),
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _moveCameraToPosition(LatLng position) async {
    final controller = await _controller.future;
    controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: position,
          zoom: 16,
        ),
      ),
    );
  }
}