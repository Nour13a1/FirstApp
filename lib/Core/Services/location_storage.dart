import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';


import '../../Views/Screens/location_picker_screen.dart';
import '../models/saved_location.dart';

class LocationStorage {
  static const String _key = 'saved_locations';

  static Future<List<SavedLocation>> getSavedLocations() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_key);

      if (jsonString == null || jsonString.isEmpty) return [];

      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((item) => SavedLocation.fromMap(item)).toList();
    } catch (e) {
      print('Error loading saved locations: $e');
      return [];
    }
  }

  static Future<void> saveLocations(List<SavedLocation> locations) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = locations.map((loc) => loc.toMap()).toList();
      await prefs.setString(_key, jsonEncode(jsonList));
    } catch (e) {
      print('Error saving locations: $e');
    }
  }

  static Future<void> addLocation(SavedLocation location) async {
    final locations = await getSavedLocations();
    locations.add(location);
    await saveLocations(locations);
  }

  static Future<void> removeLocation(String id) async {
    final locations = await getSavedLocations();
    locations.removeWhere((loc) => loc.id == id);
    await saveLocations(locations);
  }

  static Future<void> clearAllLocations() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}