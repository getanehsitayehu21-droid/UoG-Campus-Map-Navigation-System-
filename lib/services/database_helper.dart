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

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart'; 
import '../models/place.dart';
import 'package:latlong2/latlong.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database?> get database async {
    if (kIsWeb) return null; 
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'uog_map.db');
    return await openDatabase(
      path,
      version: 4, 
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE places(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            category TEXT,
            campus TEXT,
            latitude REAL,
            longitude REAL,
            description TEXT,
            imagePath TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE emergency_contacts(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            phone TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE settings(
            key TEXT PRIMARY KEY,
            value TEXT
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE places ADD COLUMN description TEXT DEFAULT ""');
          await db.execute('ALTER TABLE places ADD COLUMN imagePath TEXT');
        }
        if (oldVersion < 3) {
          await db.execute('''
            CREATE TABLE emergency_contacts(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT,
              phone TEXT
            )
          ''');
        }
        if (oldVersion < 4) {
          await db.execute('''
            CREATE TABLE settings(
              key TEXT PRIMARY KEY,
              value TEXT
            )
          ''');
        }
      },
    );
  }

  // --- Settings Persistence ---
  Future<void> saveSetting(String key, String value) async {
    if (kIsWeb) return;
    Database? db = await database;
    if (db == null) return;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getSetting(String key) async {
    if (kIsWeb) return null;
    Database? db = await database;
    if (db == null) return null;
    List<Map<String, dynamic>> maps = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    if (maps.isNotEmpty) {
      return maps.first['value'] as String;
    }
    return null;
  }

  // --- Places Methods ---
  Future<int> insertPlace(Place place) async {
    if (kIsWeb) return 0;
    Database? db = await database;
    if (db == null) return 0;
    return await db.insert('places', {
      'name': place.name,
      'category': place.category,
      'campus': place.campus,
      'latitude': place.location.latitude,
      'longitude': place.location.longitude,
      'description': place.description,
      'imagePath': place.imagePath,
    });
  }

  Future<List<Place>> getPlaces() async {
    if (kIsWeb) return [];
    Database? db = await database;
    if (db == null) return [];
    final List<Map<String, dynamic>> maps = await db.query('places');
    return List.generate(maps.length, (i) {
      return Place(
        id: maps[i]['id'],
        name: maps[i]['name'],
        category: maps[i]['category'],
        campus: maps[i]['campus'],
        location: LatLng(maps[i]['latitude'], maps[i]['longitude']),
        description: maps[i]['description'] ?? "",
        imagePath: maps[i]['imagePath'],
      );
    });
  }

  Future<void> deletePlaceByName(String name) async {
    if (kIsWeb) return;
    Database? db = await database;
    if (db == null) return;
    await db.delete('places', where: 'name = ?', whereArgs: [name]);
  }

  // --- Emergency Contact Methods ---
  Future<int> insertContact(String name, String phone) async {
    if (kIsWeb) return 0;
    Database? db = await database;
    if (db == null) return 0;
    return await db.insert('emergency_contacts', {'name': name, 'phone': phone});
  }

  Future<List<Map<String, dynamic>>> getContacts() async {
    if (kIsWeb) return [];
    Database? db = await database;
    if (db == null) return [];
    return await db.query('emergency_contacts');
  }

  Future<void> deleteContact(int id) async {
    if (kIsWeb) return;
    Database? db = await database;
    if (db == null) return;
    await db.delete('emergency_contacts', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteContactByName(String name) async {
    if (kIsWeb) return;
    Database? db = await database;
    if (db == null) return;
    await db.delete('emergency_contacts', where: 'name = ?', whereArgs: [name]);
  }
}
