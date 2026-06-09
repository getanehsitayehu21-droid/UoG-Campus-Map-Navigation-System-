/**
 * Developed by DinkAdink Team in collaboration with Innovation Center
 * 
 * DinkAdink Members:
 * 1. Getaneh Sintayehu
 * 2. Getaneh Desie
 * 3. Gedu Silamlak
 * 4. Gebre Maryam Difabaw
 * 5. Habtamu Belete
 */

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';

class LocationPickerScreen extends StatefulWidget {
  final LatLng initialLocation;
  const LocationPickerScreen({super.key, required this.initialLocation});

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  LatLng? _selectedLocation;
  bool _hasPicked = false;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    // We don't set _selectedLocation here so it starts "empty" (bado)
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF003366),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("ቦታ ይምረጡ"),
        actions: [
          if (_hasPicked)
            TextButton(
              onPressed: () => Navigator.pop(context, _selectedLocation),
              child: const Text("እሺ (OK)", 
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: widget.initialLocation,
              initialZoom: 17.0,
              onTap: (tapPosition, point) {
                setState(() {
                  _selectedLocation = point;
                  _hasPicked = true;
                });
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://{s}.google.com/vt/lyrs=s&x={x}&y={y}&z={z}',
                subdomains: const ['mt0', 'mt1', 'mt2', 'mt3'],
              ),
              if (_hasPicked && _selectedLocation != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _selectedLocation!,
                      width: 50,
                      height: 50,
                      child: const Icon(Icons.location_on, color: Colors.red, size: 45),
                    ),
                  ],
                ),
            ],
          ),
          if (!_hasPicked)
            Positioned(
              top: 20,
              left: 50,
              right: 50,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  "እባክዎ ካርታው ላይ የሚፈልጉትን ቦታ ይንኩ",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          if (_hasPicked && _selectedLocation != null)
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Card(
                elevation: 5,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text("የተመረጠ ቦታ (Selected)", style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 5),
                      Text("Lat: ${_selectedLocation!.latitude.toStringAsFixed(6)}"),
                      Text("Lng: ${_selectedLocation!.longitude.toStringAsFixed(6)}"),
                      const SizedBox(height: 10),
                      const Text("(ለመቀየር ሌላ ቦታ መንካት ይችላሉ)", style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: _hasPicked 
        ? FloatingActionButton(
            backgroundColor: const Color(0xFF003366),
            onPressed: () => _mapController.move(_selectedLocation!, _mapController.camera.zoom),
            child: const Icon(Icons.my_location, color: Colors.white),
          )
        : null,
    );
  }
}
