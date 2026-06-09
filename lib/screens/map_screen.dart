/**
 * Developed by DinkAdink Team in collaboration with Innovation Center
 * 
 * DinkAdink Members:
 * 1. Getaneh Sintayehu    09 25 44 33 48
 * 2. Getaneh Desie        09 44 64 00 48
 * 3. Gedu Silamlak        09 49 71 14 84
 * 4. Gebre Maryam Difabaw  09 21 43 94 92
 * 5. Habtamu Belete       09 95 91 70 24
 */

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/place.dart';
import '../services/database_helper.dart';
import '../providers/settings_provider.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  String selectedCampus = 'Atse Tewodros';
  final List<String> campuses = ['Atse Tewodros', 'Atse Fasil', 'Maraki', 'GC', 'Teda'];
  final MapController _mapController = MapController();
  StreamSubscription<Position>? _positionStream;
  
  List<Place> localDbPlaces = [];
  List<LatLng> polylinePoints = [];
  LatLng? userLocation;
  double? userHeading; 
  Place? selectedPlace; 
  bool _isMapReady = false; 
  
  String distanceText = "";
  int walkTime = 0;
  int bikeTime = 0;
  int carTime = 0;
  bool _isCalculatingRoute = false;
  String _selectedMode = 'driving'; 

  final FlutterTts _tts = FlutterTts();
  String? _lastAnnouncedPlace;

  final Map<String, LatLng> campusCenters = {
    'Atse Tewodros': const LatLng(12.586522, 37.441975),
    'Atse Fasil': const LatLng(12.575528, 37.444614),
    'Maraki': const LatLng(12.586368, 37.445993),
    'GC': const LatLng(12.616377, 37.453258),
    'Teda': const LatLng(12.476067, 37.485181),
  };

  @override
  void initState() {
    super.initState();
    _loadLocalPlaces();
    _startLocationUpdates();
    _initTts();
  }

  void _initTts() async {
    await _tts.setVolume(1.0);
    await _tts.setSpeechRate(0.5);
    await _tts.setPitch(1.0);
  }

  Future<void> _speak(String text) async {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    if (!settings.isSoundOn) return;
    bool isAmharic = text.contains(RegExp(r'[\u1200-\u137F]'));
    await _tts.setLanguage(isAmharic ? "am-ET" : "en-US");
    await _tts.speak(text);
  }

  void _loadLocalPlaces() async {
    final places = await DatabaseHelper().getPlaces();
    setState(() { localDbPlaces = places; });
  }

  void _startLocationUpdates() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
      _positionStream = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 5),
      ).listen((Position pos) {
        if (mounted) {
          LatLng newLoc = LatLng(pos.latitude, pos.longitude);
          setState(() { userLocation = newLoc; userHeading = pos.heading; });
          _checkProximityToPlaces(newLoc);
        }
      });
    }
  }

  void _checkProximityToPlaces(LatLng currentPos) {
    const double proximityThreshold = 30.0;
    final Distance distance = const Distance();
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final allPlaces = [...mockPlaces, ...localDbPlaces]; 
    for (var place in allPlaces) {
      double d = distance.as(LengthUnit.Meter, currentPos, place.location);
      if (d < proximityThreshold) {
        if (_lastAnnouncedPlace != place.name) {
          _speak(settings.translate("You are near ${place.name}", "እርስዎ ${place.name} አቅራቢያ ነዎት"));
          _lastAnnouncedPlace = place.name;
        }
        return;
      }
    }
  }

  void _animatedMapMove(LatLng destLocation, double destZoom) {
    if (!_isMapReady) { _mapController.move(destLocation, destZoom); return; }
    final latTween = Tween<double>(begin: _mapController.camera.center.latitude, end: destLocation.latitude);
    final lngTween = Tween<double>(begin: _mapController.camera.center.longitude, end: destLocation.longitude);
    final zoomTween = Tween<double>(begin: _mapController.camera.zoom, end: destZoom);
    final controller = AnimationController(duration: const Duration(milliseconds: 1000), vsync: this);
    final animation = CurvedAnimation(parent: controller, curve: Curves.fastOutSlowIn);
    controller.addListener(() {
      if (_isMapReady) _mapController.move(LatLng(latTween.evaluate(animation), lngTween.evaluate(animation)), zoomTween.evaluate(animation));
    });
    controller.forward().then((_) => controller.dispose());
  }

  Future<void> _getCurrentUserLocation() async {
    if (userLocation != null) {
      _animatedMapMove(userLocation!, 18.0);
      _speak("Showing your location");
    } else {
      final pos = await Geolocator.getCurrentPosition();
      setState(() => userLocation = LatLng(pos.latitude, pos.longitude));
      _animatedMapMove(userLocation!, 18.0);
    }
  }

  Future<void> _calculateRealRoute(LatLng destination, SettingsProvider settings) async {
    setState(() {
      _isCalculatingRoute = true;
      polylinePoints.clear();
      distanceText = "መንገድ በመፈለግ ላይ...";
    });
    
    final start = userLocation ?? campusCenters[selectedCampus]!;
    String osrmMode = _selectedMode == 'driving' ? 'driving' : (_selectedMode == 'foot' ? 'walking' : 'cycling');
    
    final url = 'https://router.project-osrm.org/route/v1/$osrmMode/${start.longitude},${start.latitude};${destination.longitude},${destination.latitude}?overview=full&geometries=geojson';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['routes'] != null && data['routes'].isNotEmpty) {
          final route = data['routes'][0];
          double distanceMeters = route['distance'].toDouble();
          List<dynamic> coords = route['geometry']['coordinates'];
          
          setState(() {
            polylinePoints = coords.map((c) => LatLng(c[1], c[0])).toList();
            _updateTravelDetails(distanceMeters);
            if (_isMapReady && polylinePoints.isNotEmpty) {
              final bounds = LatLngBounds.fromPoints(polylinePoints);
              _mapController.fitCamera(CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(80)));
            }
          });
        }
      }
    } catch (e) {
      final Distance distanceTool = const Distance();
      double d = distanceTool.as(LengthUnit.Meter, start, destination);
      setState(() {
        polylinePoints = [start, destination];
        _updateTravelDetails(d);
      });
    }
    setState(() => _isCalculatingRoute = false);
  }

  void _updateTravelDetails(double distanceMeters) {
    setState(() {
      if (distanceMeters < 1000) {
        distanceText = "${distanceMeters.toStringAsFixed(0)} m";
      } else {
        distanceText = "${(distanceMeters / 1000).toStringAsFixed(2)} km";
      }

      walkTime = (distanceMeters / 65).round();
      bikeTime = (distanceMeters / 150).round();
      
      double baseCarSpeed = 400.0; 
      double trafficMultiplier = 1.0;
      int hour = DateTime.now().hour;
      
      if ((hour >= 8 && hour <= 10) || (hour >= 17 && hour <= 19)) {
        trafficMultiplier = 2.0; 
      }
      
      carTime = (distanceMeters / (baseCarSpeed / trafficMultiplier)).round(); 

      if (trafficMultiplier == 1.0 && carTime >= bikeTime) {
        carTime = (bikeTime * 0.4).round(); 
      }

      if (walkTime < 1) walkTime = 1;
      if (bikeTime < 1) bikeTime = 1;
      if (carTime < 1) carTime = 1;
    });
  }

  Future<void> _openGoogleMapsDetailed() async {
    if (selectedPlace == null) return;
    final start = userLocation ?? campusCenters[selectedCampus]!;
    final dest = selectedPlace!.location;
    final url = 'https://www.google.com/maps/dir/?api=1&origin=${start.latitude},${start.longitude}&destination=${dest.latitude},${dest.longitude}&travelmode=driving';
    
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    }
  }

  void _handleChatbotAction(String action) {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    LatLng? target;
    if (action == "move_maraki") {
      setState(() => selectedCampus = "Maraki");
      target = campusCenters["Maraki"];
    } else if (action == "move_tewodros") {
      setState(() => selectedCampus = "Atse Tewodros");
      target = campusCenters["Atse Tewodros"];
    } else if (action == "move_fasil") {
      setState(() => selectedCampus = "Atse Fasil");
      target = campusCenters["Atse Fasil"];
    } else if (action == "move_gc") {
      setState(() => selectedCampus = "GC");
      target = campusCenters["GC"];
    } else if (action == "move_teda") {
      setState(() => selectedCampus = "Teda");
      target = campusCenters["Teda"];
    }

    if (target != null) {
      _animatedMapMove(target, 17.5);
      setState(() {
        selectedPlace = Place(name: action.replaceAll("move_", "").toUpperCase(), category: "Campus", campus: selectedCampus, location: target!);
      });
      _calculateRealRoute(target, settings);
    }
  }

  void _showAboutDialogCustom() {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        elevation: 10,
        backgroundColor: settings.isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        child: Container(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: const Color(0xFF003366).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.groups, size: 60, color: Color(0xFF003366)),
                ),
                const SizedBox(height: 15),
                const Text(
                  "DinkAdink Team",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF003366)),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Developed by DinkAdink Team in collaboration with Innovation Center\nin May 2018 Gondar, Ethiopia",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic, color: Colors.grey),
                ),
                const Divider(height: 30),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text("Team Members:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                const SizedBox(height: 10),
                _memberRow("1. Getaneh Sintayehu", "09 25 44 33 48"),
                _memberRow("2. Getaneh Desie", "09 44 64 00 48"),
                _memberRow("3. Gedu Silamlak", "09 49 71 14 84"),
                _memberRow("4. Gebre Maryam Difabaw", "09 21 43 94 92"),
                _memberRow("5. Habtamu Belete", "09 95 91 70 24"),
                const Divider(height: 30),
                _contactItem(Icons.email, "getanehsitayehu21@gmail.com"),
                _contactItem(Icons.telegram, "@gecho1g"),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton(
                      onPressed: () {
                        showLicensePage(
                          context: context,
                          applicationName: 'UoG Campus Map',
                          applicationVersion: '1.0.0',
                          applicationIcon: const Icon(Icons.map, size: 50, color: Color(0xFF003366)),
                        );
                      },
                      child: const Text("LICENSES", style: TextStyle(color: Colors.blueGrey, fontSize: 12)),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF003366),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      child: const Text("CLOSE"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _memberRow(String name, String phone) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.w500))),
          Text(phone, style: const TextStyle(color: Colors.blue, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _contactItem(IconData icon, String info) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF003366)),
          const SizedBox(width: 10),
          Text(info, style: const TextStyle(fontSize: 14, color: Colors.black87)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('places').snapshots(),
      builder: (context, snapshot) {
        List<Place> allPlaces = [...mockPlaces, ...localDbPlaces];
        if (snapshot.hasData) {
          final cloudPlaces = snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return Place(
              name: data['name'] ?? 'No Name',
              category: data['category'] ?? 'General',
              campus: data['campus'] ?? 'Unknown',
              location: LatLng(data['latitude'] ?? 0.0, data['longitude'] ?? 0.0),
              description: data['description'] ?? '',
              imagePath: data['imageUrl'],
            );
          }).toList();
          allPlaces.addAll(cloudPlaces);
        }

        final currentCampusPlaces = allPlaces.where((p) => p.campus == selectedCampus).toList();

        return Scaffold(
          backgroundColor: Colors.black,
          appBar: _buildHeader(settings, allPlaces, currentCampusPlaces),
          body: Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: campusCenters[selectedCampus]!, 
                  initialZoom: 17.5,
                  onMapReady: () => setState(() => _isMapReady = true),
                ),
                children: [
                  TileLayer(
                    key: ValueKey(settings.isSatelliteView),
                    urlTemplate: settings.isSatelliteView 
                      ? 'https://{s}.google.com/vt/lyrs=s&x={x}&y={y}&z={z}' 
                      : 'https://{s}.google.com/vt/lyrs=m&x={x}&y={y}&z={z}',
                    subdomains: const ['mt0', 'mt1', 'mt2', 'mt3'],
                  ),
                  PolylineLayer(polylines: [
                    if (polylinePoints.isNotEmpty)
                      Polyline(
                        points: polylinePoints, 
                        color: Colors.green, 
                        strokeWidth: 8, 
                        borderColor: Colors.white, 
                        borderStrokeWidth: 2
                      )
                  ]),
                  MarkerLayer(markers: [
                    if (userLocation != null) 
                      Marker(
                        point: userLocation!, width: 45, height: 45,
                        child: const Icon(Icons.person_pin_circle, color: Colors.blue, size: 40),
                      ),
                    ...currentCampusPlaces.map((p) => Marker(
                      point: p.location,
                      width: 40, height: 40,
                      child: GestureDetector(
                        onTap: () {
                          setState(() => selectedPlace = p);
                          _calculateRealRoute(p.location, settings);
                        },
                        child: const Icon(Icons.location_on, color: Colors.red, size: 30),
                      ),
                    )),
                  ]),
                ],
              ),
              
              if (_isCalculatingRoute) const Center(child: CircularProgressIndicator()),
              
              // Top Box: Distance & Times
              if (selectedPlace != null && distanceText.isNotEmpty)
                Positioned(
                  top: 10, left: 10, right: 10,
                  child: Card(
                    elevation: 6, color: Colors.white.withOpacity(0.95),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildTravelInfo(Icons.directions_walk, walkTime, Colors.blue),
                          _buildTravelInfo(Icons.directions_bike, bikeTime, Colors.green),
                          _buildTravelInfo(Icons.directions_car, carTime, Colors.orange),
                          Container(width: 1.5, height: 25, color: Colors.grey[300]),
                          Text(distanceText, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF003366))),
                        ],
                      ),
                    ),
                  ),
                ),

              // Bottom Box: Place Detail with small "SHOW MORE" button at top-right
              if (selectedPlace != null)
                Positioned(
                  bottom: 100, left: 10, right: 10,
                  child: Card(
                    elevation: 10, color: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(selectedPlace!.name, 
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF003366))),
                                    const SizedBox(height: 4),
                                    Text(selectedPlace!.description.isEmpty ? "የጎንደር ዩኒቨርሲቲ አገልግሎት መስጫ ቦታ።" : selectedPlace!.description, 
                                      maxLines: 2, overflow: TextOverflow.ellipsis, 
                                      style: const TextStyle(color: Colors.black54, fontSize: 13, height: 1.2)),
                                  ],
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    icon: const Icon(Icons.close, color: Colors.red, size: 18),
                                    onPressed: () => setState(() { selectedPlace = null; polylinePoints.clear(); distanceText = ""; }),
                                  ),
                                  TextButton(
                                    onPressed: _openGoogleMapsDetailed,
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(horizontal: 8),
                                      minimumSize: const Size(0, 24),
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: const Text("SHOW MORE PATH", 
                                      style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 9)),
                                  ),
                                ],
                              )
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              Positioned(
                bottom: 120, left: 20,
                child: FloatingActionButton(mini: true, heroTag: 'loc_btn', onPressed: _getCurrentUserLocation, child: const Icon(Icons.my_location)),
              ),
              
              Positioned(
                bottom: 30, left: 20,
                child: FloatingActionButton.extended(
                  heroTag: 'chatbot_btn', 
                  backgroundColor: const Color(0xFF003366),
                  onPressed: () async {
                    final result = await Navigator.pushNamed(context, '/chatbot');
                    if (result != null && result is String) _handleChatbotAction(result);
                  }, 
                  icon: const Icon(Icons.chat, color: Colors.white),
                  label: const Text("uog chatbot", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),

              Positioned(
                bottom: 30, right: 20,
                child: FloatingActionButton.extended(
                  heroTag: 'explore_btn',
                  onPressed: () => _showPlacesListBottomSheet(currentCampusPlaces, settings),
                  icon: const Icon(Icons.map_outlined),
                  label: const Text("LIST OF PLACES", style: TextStyle(fontWeight: FontWeight.bold)),
                  backgroundColor: const Color(0xFF003366),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTravelInfo(IconData icon, int time, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 2),
        Text("$time min", style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
      ],
    );
  }

  void _showPlacesListBottomSheet(List<Place> places, SettingsProvider settings) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
        child: Column(
          children: [
            const SizedBox(height: 15),
            Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text("Explore $selectedCampus", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF003366))),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: places.length,
                itemBuilder: (context, i) {
                  final p = places[i];
                  return Card(
                    elevation: 3, margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    child: ListTile(
                      leading: ClipRRect(borderRadius: BorderRadius.circular(8), child: p.imagePath != null ? Image.network(p.imagePath!, width: 50, height: 50, fit: BoxFit.cover) : const CircleAvatar(child: Icon(Icons.place))),
                      title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(p.category, style: const TextStyle(color: Colors.blue, fontSize: 12)),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.pop(context);
                        setState(() => selectedPlace = p);
                        _calculateRealRoute(p.location, settings);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildHeader(SettingsProvider settings, List<Place> allPlaces, List<Place> campusPlaces) {
    return AppBar(
      backgroundColor: const Color(0xFF003366),
      foregroundColor: Colors.white,
      title: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedCampus,
          dropdownColor: const Color(0xFF003366),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
          onChanged: (val) {
            if (val != null) {
              setState(() { selectedCampus = val; polylinePoints.clear(); distanceText = ""; selectedPlace = null; });
              _animatedMapMove(campusCenters[val]!, 16.0);
            }
          },
          items: campuses.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
        ),
      ),
      actions: [
        IconButton(icon: const Icon(Icons.search), onPressed: () => _showSearchDialog(campusPlaces, settings)),
        IconButton(
          icon: Icon(settings.isSatelliteView ? Icons.map : Icons.satellite_alt, color: Colors.lightBlueAccent), 
          onPressed: () => settings.toggleMapView()
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (value) {
            switch (value) {
              case 'sound': settings.toggleSound(); break;
              case 'settings': Navigator.pushNamed(context, '/settings'); break;
              case 'about': _showAboutDialogCustom(); break;
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'sound',
              child: ListTile(
                leading: Icon(settings.isSoundOn ? Icons.volume_up : Icons.volume_off, color: Colors.orange),
                title: Text(settings.translate(settings.isSoundOn ? "Mute Sound" : "Enable Sound", settings.isSoundOn ? "ድምፅ አጥፋ" : "ድምፅ አብራ")),
              ),
            ),
            const PopupMenuItem(value: 'settings', child: ListTile(leading: Icon(Icons.settings, color: Colors.grey), title: Text("Settings / ቅንብሮች"))),
            const PopupMenuItem(value: 'about', child: ListTile(leading: Icon(Icons.info_outline, color: Colors.blue), title: Text("About / ስለ አፑ"))),
          ],
        ),
      ],
    );
  }

  void _showSearchDialog(List<Place> filteredPlaces, SettingsProvider settings) {
    showSearch(context: context, delegate: PlaceSearchDelegate(filteredPlaces, (place) {
      setState(() => selectedPlace = place);
      _calculateRealRoute(place.location, settings);
    }));
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    _tts.stop();
    super.dispose();
  }
}

class PlaceSearchDelegate extends SearchDelegate {
  final List<Place> filteredPlaces;
  final Function(Place) onPlaceSelected;
  PlaceSearchDelegate(this.filteredPlaces, this.onPlaceSelected);
  @override
  List<Widget>? buildActions(BuildContext context) => [IconButton(icon: const Icon(Icons.clear), onPressed: () => query = '')];
  @override
  Widget? buildLeading(BuildContext context) => IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => close(context, null));
  @override
  Widget buildResults(BuildContext context) => _buildList();
  @override
  Widget buildSuggestions(BuildContext context) => _buildList();
  Widget _buildList() {
    final suggestions = filteredPlaces.where((p) => p.name.toLowerCase().contains(query.toLowerCase())).toList();
    return ListView.builder(itemCount: suggestions.length, itemBuilder: (context, i) => ListTile(title: Text(suggestions[i].name), onTap: () { close(context, null); onPlaceSelected(suggestions[i]); }));
  }
}
