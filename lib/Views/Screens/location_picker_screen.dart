import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../Core/models/saved_location.dart';

class LocationPickerScreen extends StatefulWidget {
  final List<SavedLocation> initialLocations;

  const LocationPickerScreen({super.key, this.initialLocations = const []});

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  final Set<Marker> _markers = {};
  final List<SavedLocation> _savedLocations = [];
  LatLng? _selectedLocation;
  String _locationName = '';
  TextEditingController _nameController = TextEditingController();

  static const CameraPosition _defaultPosition = CameraPosition(
    target: LatLng(15.3699159, 44.1837039), // Default to Yemen coordinates
    zoom: 14,
  );

  @override
  void initState() {
    super.initState();
    _savedLocations.addAll(widget.initialLocations);
    _loadMarkers();
  }

  void _loadMarkers() {
    _markers.clear();

    // Add saved locations as markers
    for (var location in _savedLocations) {
      _markers.add(
        Marker(
          markerId: MarkerId(location.id),
          position: location.position,
          infoWindow: InfoWindow(
            title: location.name,
            snippet: 'Tap to remove',
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          onTap: () => _showLocationOptions(location),
        ),
      );
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Location Picker'),
        actions: [
          if (_savedLocations.isNotEmpty)
            IconButton(
              onPressed: _showSavedLocationsList,
              icon: Icon(Icons.list),
              tooltip: 'View Saved Locations',
            ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: (controller) {
              _controller.complete(controller);
            },
            initialCameraPosition: _defaultPosition,
            markers: _markers,
            onTap: (LatLng position) {
              _selectLocation(position);
            },
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: true,
          ),

          // Floating action button for current location
          Positioned(
            bottom: 100,
            right: 20,
            child: FloatingActionButton(
              mini: true,
              onPressed: _goToCurrentLocation,
              child: Icon(Icons.my_location),
              tooltip: 'Go to current location',
            ),
          ),

          // Save location button (shown when location is selected)
          if (_selectedLocation != null)
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: _buildSaveLocationCard(),
            ),
        ],
      ),
    );
  }

  Widget _buildSaveLocationCard() {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'New Location Selected',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Lat: ${_selectedLocation!.latitude.toStringAsFixed(6)}, '
                  'Lng: ${_selectedLocation!.longitude.toStringAsFixed(6)}',
              style: TextStyle(color: Colors.grey),
            ),
            SizedBox(height: 12),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Location Name',
                hintText: 'Enter a name for this location',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.edit_location),
              ),
              onChanged: (value) => _locationName = value,
            ),
            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedLocation = null;
                      _nameController.clear();
                    });
                  },
                  child: Text('Cancel'),
                ),
                SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _saveLocation,
                  child: Text('Save Location'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _selectLocation(LatLng position) {
    // Add temporary marker for selected location
    _markers.add(
      Marker(
        markerId: MarkerId('selected_location'),
        position: position,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        draggable: true,
        onDragEnd: (newPosition) {
          setState(() {
            _selectedLocation = newPosition;
          });
        },
      ),
    );

    setState(() {
      _selectedLocation = position;
    });

    // Move camera to selected location
    _moveCameraToPosition(position);
  }

  void _saveLocation() {
    if (_selectedLocation == null || _locationName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter a name for the location'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final newLocation = SavedLocation(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _locationName,
      position: _selectedLocation!,
      address: '', // You can add geocoding here to get address
      createdAt: DateTime.now(),
    );

    setState(() {
      _savedLocations.add(newLocation);
      _selectedLocation = null;
      _nameController.clear();
      _loadMarkers();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Location saved successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _moveCameraToPosition(LatLng position) async {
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

  void _goToCurrentLocation() async {
    // You need to add location permissions for this
    // For now, just go to default position
    final controller = await _controller.future;
    controller.animateCamera(
      CameraUpdate.newCameraPosition(_defaultPosition),
    );
  }

  void _showLocationOptions(SavedLocation location) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(location.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Coordinates:'),
            Text('Lat: ${location.position.latitude.toStringAsFixed(6)}'),
            Text('Lng: ${location.position.longitude.toStringAsFixed(6)}'),
            if (location.address.isNotEmpty)
              Text('Address: ${location.address}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _moveCameraToPosition(location.position);
            },
            child: Text('View on Map'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _removeLocation(location);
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

  void _removeLocation(SavedLocation location) {
    setState(() {
      _savedLocations.removeWhere((loc) => loc.id == location.id);
      _loadMarkers();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Location removed'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _showSavedLocationsList() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        padding: EdgeInsets.all(16),
        child: Column(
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
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.map, size: 20),
                            onPressed: () {
                              Navigator.pop(context);
                              _moveCameraToPosition(location.position);
                            },
                            tooltip: 'View on map',
                          ),
                          IconButton(
                            icon: Icon(Icons.delete, size: 20, color: Colors.red),
                            onPressed: () => _removeLocation(location),
                            tooltip: 'Remove',
                          ),
                        ],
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

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
}

