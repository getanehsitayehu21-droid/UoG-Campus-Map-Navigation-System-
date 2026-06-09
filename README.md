# University of Gondar (UoG) Campus Map App

A comprehensive Flutter application designed to help students, staff, and visitors navigate the various campuses of the University of Gondar.

## Features

- **Multi-Campus Support:** Dropdown selection for Tewodros, Fasil, Maraki, GC, and Teda campuses.
- **Interactive Map:** Integrated with `flutter_map` for real-time visualization.
- **Offline Support:** Local database (sqflite) integration for offline place searching and navigation.
- **Smart Header:** Expanding search bar for quick location discovery.
- **Campus Chatbot:** Floating action button for instant assistance.
- **Admin Panel:** Secure access for managing campus landmarks and navigation data.
- **List of Places:** Categorized view of locations (Libraries, Cafes, Labs) per campus.

## Project Structure

- `lib/models/`: Data models for Places and Campuses.
- `lib/screens/`: UI screens including MapView and AdminPanel.
- `lib/services/`: Backend logic for Database (SQLite) and Location services.
- `lib/widgets/`: Reusable UI components.

## Getting Started

1. **Install Dependencies:**
   ```bash
   flutter pub get
   ```

2. **Run the App:**
   ```bash
   flutter run
   ```

## Dependencies

- `flutter_map`: Map rendering.
- `sqflite`: Offline database storage.
- `latlong2`: Geographic coordinates handling.
- `geolocator`: User location services.
- `flutter_polyline_points`: Navigation path plotting.
