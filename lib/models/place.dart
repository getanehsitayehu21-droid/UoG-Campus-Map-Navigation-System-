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

import 'package:latlong2/latlong.dart';

class Place {
  final int? id;
  final String name;
  final String category;
  final String campus;
  final LatLng location;
  final String description;
  final String? imagePath;

  Place({
    this.id,
    required this.name,
    required this.category,
    required this.campus,
    required this.location,
    this.description = "",
    this.imagePath,
  });
}

final List<Place> mockPlaces = [
  // Atse Tewodros Campus Places
  Place(name: "Veternari Library", category: "Library", campus: "Atse Tewodros", location: const LatLng(12.583760, 37.439276)),
  Place(name: "UoG Secondary School", category: "Education", campus: "Atse Tewodros", location: const LatLng(12.580991, 37.441729)),
  Place(name: "Male Penta", category: "Dormitory", campus: "Atse Tewodros", location: const LatLng(12.582523, 37.441190)),
  Place(name: "Atse Tewodros Cafe", category: "Cafe", campus: "Atse Tewodros", location: const LatLng(12.583820, 37.442491)),
  Place(name: "Female Penta", category: "Dormitory", campus: "Atse Tewodros", location: const LatLng(12.585553, 37.441460)),
  Place(name: "Atse Tewodros Library", category: "Library", campus: "Atse Tewodros", location: const LatLng(12.587789, 37.441406)),
  Place(name: "Atse Tewodros Stadium", category: "Sports", campus: "Atse Tewodros", location: const LatLng(12.586273, 37.440147)),
  Place(name: "Atse Tewodros Game Zone", category: "Recreation", campus: "Atse Tewodros", location: const LatLng(12.585302, 37.439957)),
  Place(name: "UoG Main Registrar", category: "Office", campus: "Atse Tewodros", location: const LatLng(12.5876, 37.439387)),
  Place(name: "College of Veternery M/Clinic", category: "Clinic", campus: "Atse Tewodros", location: const LatLng(12.584739, 37.439056)),
  Place(name: "College of Veternery Student Class", category: "Academic", campus: "Atse Tewodros", location: const LatLng(12.584056, 37.440070)),
  Place(name: "College of Veternery Laboratory", category: "Academic", campus: "Atse Tewodros", location: const LatLng(12.583799, 37.439998)),
  Place(name: "Student Class TB14", category: "Academic", campus: "Atse Tewodros", location: const LatLng(12.587285, 37.442328)),
  Place(name: "T Lounge", category: "Cafe", campus: "Atse Tewodros", location: const LatLng(12.584900, 37.440909)),
  Place(name: "Student Class T14", category: "Academic", campus: "Atse Tewodros", location: const LatLng(12.587833, 37.442273)),
  Place(name: "IT and CS Lab Class", category: "Academic", campus: "Atse Tewodros", location: const LatLng(12.588312, 37.441504)),
  Place(name: "Head Office", category: "Office", campus: "Atse Tewodros", location: const LatLng(12.589076, 37.442821)),
  Place(name: "UoG Main Door", category: "Entrance", campus: "Atse Tewodros", location: const LatLng(12.590696, 37.444084)),
  Place(name: "ሰባ ደረጃ", category: "Landmark", campus: "Atse Tewodros", location: const LatLng(12.586879, 37.443133)),
];
