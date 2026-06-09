/**
 * Developed by DinkAdink Team in collaboration with Innovation Center
 * in May 2018 Gondar, Ethiopia
 * 
 * DinkAdink Members:
 * 1. Getaneh Sintayehu  09 25 44 33 48
 * 2. Getaneh Desie  09 44 64 00 48
 * 3. Gedu Silamlak 09 49 71 14 84
 * 4. Gebre Maryam Difabaw 09 21 43 94 92
 * 5. Habtamu Belete  09 95 91 70 24
 * 
 * Email: getanehsitayehu21@gmail.com
 * Telegram: @gecho1g
 */

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:latlong2/latlong.dart';
import '../providers/settings_provider.dart';
import 'location_picker_screen.dart';
import '../services/database_helper.dart';
import '../models/place.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  final _formKey = GlobalKey<FormState>();
  final _contactFormKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();
  final _descController = TextEditingController();
  
  final _contactNameController = TextEditingController();
  final _contactPhoneController = TextEditingController();
  
  String _selectedCategory = 'Academic';
  String _selectedCampus = 'Atse Tewodros';
  XFile? _selectedXFile;
  bool _isUploading = false;
  double _uploadProgress = 0;
  
  final List<String> _categories = ['Academic', 'Library', 'Admin', 'Social', 'Health', 'Dorm', 'Cafe', 'Clinic'];
  final List<String> _campuses = ['Atse Tewodros', 'Atse Fasil', 'Maraki', 'GC', 'Teda'];

  final Map<String, LatLng> campusCenters = {
    'Atse Tewodros': const LatLng(12.586522, 37.441975),
    'Atse Fasil': const LatLng(12.575528, 37.444614),
    'Maraki': const LatLng(12.586368, 37.445993),
    'GC': const LatLng(12.616377, 37.453258),
    'Teda': const LatLng(12.476067, 37.485181),
  };

  void _logout() {
    Provider.of<SettingsProvider>(context, listen: false).logoutAdmin();
    Navigator.of(context).pushNamedAndRemoveUntil('/admin_welcome', (route) => false);
  }

  void _showChangeCredentialsDialog() {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final currentUController = TextEditingController();
    final currentPController = TextEditingController();
    final newUController = TextEditingController();
    final newPController = TextEditingController();
    bool stepOne = true;
    bool isPasswordVisible = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(stepOne 
              ? settings.translate('Verify Current Admin', 'የአሁኑን አስተዳዳሪ አረጋግጥ') 
              : settings.translate('Set New Credentials', 'አዲስ መግቢያ መረጃ ይሙሉ')),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: stepOne ? [
                  TextField(
                    controller: currentUController, 
                    decoration: InputDecoration(
                      labelText: settings.translate('Current Username', 'የአሁኑ ተጠቃሚ ስም'),
                      prefixIcon: const Icon(Icons.person),
                    )
                  ),
                  TextField(
                    controller: currentPController, 
                    obscureText: !isPasswordVisible, 
                    decoration: InputDecoration(
                      labelText: settings.translate('Current Password', 'የአሁኑ የይለፍ ቃል'),
                      prefixIcon: const Icon(Icons.lock),
                      suffixIcon: IconButton(
                        icon: Icon(isPasswordVisible ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setDialogState(() => isPasswordVisible = !isPasswordVisible),
                      ),
                    )
                  ),
                ] : [
                  TextField(
                    controller: newUController, 
                    decoration: InputDecoration(
                      labelText: settings.translate('New Username', 'አዲስ ተጠቃሚ ስም'),
                      prefixIcon: const Icon(Icons.person_add),
                    )
                  ),
                  TextField(
                    controller: newPController, 
                    obscureText: !isPasswordVisible, 
                    decoration: InputDecoration(
                      labelText: settings.translate('New Password', 'አዲስ የይለፍ ቃል'),
                      prefixIcon: const Icon(Icons.lock_reset),
                      suffixIcon: IconButton(
                        icon: Icon(isPasswordVisible ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setDialogState(() => isPasswordVisible = !isPasswordVisible),
                      ),
                    )
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: Text(settings.translate('CANCEL', 'ሰርዝ'))),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF003366),
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  if (stepOne) {
                    if (currentUController.text == settings.adminUsername && 
                        currentPController.text == settings.adminPassword) {
                      setDialogState(() { 
                        stepOne = false; 
                        isPasswordVisible = false;
                      });
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(settings.translate('Invalid current credentials', 'የአሁኑ መረጃ ትክክል አይደለም')), backgroundColor: Colors.red)
                      );
                    }
                  } else {
                    if (newUController.text.trim().isNotEmpty && newPController.text.trim().isNotEmpty) {
                      settings.updateAdminCredentials(newUController.text.trim(), newPController.text.trim());
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(settings.translate('Credentials updated perfectly!', 'መረጃው በትክክል ተቀይሯል!')), backgroundColor: Colors.green)
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(settings.translate('Fields cannot be empty', 'ባዶ መሆን አይችልም')))
                      );
                    }
                  }
                },
                child: Text(stepOne ? settings.translate('NEXT', 'ቀጥል') : settings.translate('UPDATE', 'ቀይር')),
              ),
            ],
          );
        }
      ),
    );
  }

  void _showProfileScreen() {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: settings.isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
            const SizedBox(height: 30),
            const CircleAvatar(
              radius: 50,
              backgroundColor: Color(0xFF003366),
              child: Icon(Icons.person, size: 60, color: Colors.white),
            ),
            const SizedBox(height: 20),
            Text(settings.adminUsername.toUpperCase(), style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: settings.isDarkMode ? Colors.white : Colors.black)),
            const Text("System Administrator", style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 30),
            _profileItem(Icons.email, "Email", "admin@uog.edu.et", settings.isDarkMode),
            _profileItem(Icons.security, "Role", "Super Admin", settings.isDarkMode),
            _profileItem(Icons.access_time, "Last Login", "Just now", settings.isDarkMode),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(20),
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF003366),
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text("CLOSE", style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _profileItem(IconData icon, String label, String value, bool isDark) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF003366)),
      title: Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
      subtitle: Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
    );
  }

  void _showAboutDialogCustom(BuildContext context) {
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
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF003366),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    minimumSize: const Size(double.infinity, 45),
                  ),
                  child: const Text("CLOSE"),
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
    final isDark = Provider.of<SettingsProvider>(context).isDarkMode;
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: isDark ? Colors.black : Colors.grey[50],
        appBar: AppBar(
          title: const Text('UoG Admin Console'),
          backgroundColor: const Color(0xFF003366),
          foregroundColor: Colors.white,
          leading: Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu, size: 28),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.lock_outline), 
              onPressed: _showChangeCredentialsDialog,
              tooltip: "Change Credentials",
            ),
            IconButton(icon: const Icon(Icons.logout), onPressed: _logout),
          ],
          bottom: const TabBar(
            isScrollable: true,
            labelColor: Colors.white,
            indicatorColor: Colors.amber,
            tabs: [
              Tab(icon: Icon(Icons.dashboard_outlined), text: "Home"),
              Tab(icon: Icon(Icons.add_location_alt_outlined), text: "Add Place"),
              Tab(icon: Icon(Icons.contact_phone_outlined), text: "Contacts"),
              Tab(icon: Icon(Icons.settings_suggest_outlined), text: "Manage"),
            ],
          ),
        ),
        drawer: _buildSideDrawer(context),
        body: TabBarView(children: [
          _buildDashboardHome(isDark),
          _buildAddPlaceForm(isDark),
          _buildAddContactForm(isDark),
          _buildManageTab(isDark),
        ]),
      ),
    );
  }

  Widget _buildSideDrawer(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    return Drawer(
      backgroundColor: settings.isDarkMode ? const Color(0xFF121212) : Colors.white,
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF003366), Color(0xFF001A33)],
              ),
            ),
            accountName: Text(settings.adminUsername.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            accountEmail: const Text("admin@uog.edu.et"),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.admin_panel_settings, size: 45, color: Color(0xFF003366)),
            ),
          ),
          _drawerItem(Icons.person_outline, "My Profile", () { Navigator.pop(context); _showProfileScreen(); }, settings.isDarkMode),
          _drawerItem(Icons.home_outlined, "Dashboard Home", () { Navigator.pop(context); DefaultTabController.of(context).animateTo(0); }, settings.isDarkMode),
          _drawerItem(Icons.map_outlined, "View Public Map", () => Navigator.pushNamed(context, '/'), settings.isDarkMode),
          _drawerItem(Icons.settings_outlined, "App Settings", () => Navigator.pushNamed(context, '/settings'), settings.isDarkMode),
          _drawerItem(Icons.notifications_active_outlined, "Notifications", () {}, settings.isDarkMode),
          _drawerItem(Icons.help_outline, "Help & Support", () {}, settings.isDarkMode),
          _drawerItem(Icons.info_outline, "About System", () {
            Navigator.pop(context);
            _showAboutDialogCustom(context);
          }, settings.isDarkMode),
          const Spacer(),
          const Divider(),
          _drawerItem(Icons.logout, "Logout", () { Navigator.pop(context); _logout(); }, settings.isDarkMode, color: Colors.red),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, VoidCallback onTap, bool isDark, {Color color = const Color(0xFF003366)}) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: TextStyle(color: isDark ? Colors.white70 : color, fontWeight: FontWeight.w500)),
      onTap: onTap,
    );
  }

  Widget _buildDashboardHome(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 60, width: 60,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(image: NetworkImage('https://upload.wikimedia.org/wikipedia/en/thumb/8/8c/University_of_Gondar_logo.png/220px-University_of_Gondar_logo.png'), fit: BoxFit.contain),
                ),
              ),
              const SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Hello, Admin!", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF003366))),
                  const Text("System is running smoothly.", style: TextStyle(color: Colors.grey)),
                ],
              )
            ],
          ),
          const SizedBox(height: 30),
          Text("Quick Statistics", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
          const SizedBox(height: 15),
          GridView.count(
            crossAxisCount: 2, shrinkWrap: true, crossAxisSpacing: 15, mainAxisSpacing: 15, childAspectRatio: 1.2,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _buildStatCard("Total Places", Icons.place, Colors.blue, 'places', isDark),
              _buildStatCard("Emergency", Icons.phone, Colors.red, 'emergency_contacts', isDark),
              _buildStatCard("Campuses", Icons.school, Colors.orange, null, isDark, val: "5"),
              _buildStatCard("Active Admin", Icons.security, Colors.green, null, isDark, val: "Online"),
            ],
          ),
          const SizedBox(height: 30),
          Text("Recent Activities", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
          const SizedBox(height: 15),
          _buildRecentActivityList(isDark),
        ],
      ),
    );
  }

  Widget _buildRecentActivityList(bool isDark) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('places').orderBy('createdAt', descending: true).limit(5).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) return Card(color: isDark ? const Color(0xFF1E1E1E) : Colors.white, child: const ListTile(title: Text("No recent activities")));
        return Column(
          children: docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>? ?? {};
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              elevation: 0,
              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12), 
                side: BorderSide(color: isDark ? Colors.white10 : Colors.grey[200]!)
              ),
              child: ListTile(
                leading: const CircleAvatar(backgroundColor: Colors.blue, child: Icon(Icons.add, color: Colors.white)),
                title: Text("New place added: ${data['name'] ?? 'Unknown'}", style: TextStyle(color: isDark ? Colors.white : Colors.black)),
                subtitle: Text(data['campus'] ?? 'Unknown campus', style: const TextStyle(color: Colors.grey)),
                trailing: const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildStatCard(String title, IconData icon, Color color, String? coll, bool isDark, {String? val}) {
    return StreamBuilder<QuerySnapshot>(
      stream: coll != null ? FirebaseFirestore.instance.collection(coll).snapshots() : null,
      builder: (context, snapshot) {
        String display = val ?? (snapshot.hasData ? snapshot.data!.docs.length.toString() : "...");
        return Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white, 
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              if (!isDark) BoxShadow(color: color.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4))
            ],
            border: Border.all(color: isDark ? Colors.white10 : color.withOpacity(0.2)),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: color, size: 35),
            const SizedBox(height: 8),
            Text(display, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
            Text(title, style: const TextStyle(fontSize: 13, color: Colors.grey)),
          ]),
        );
      },
    );
  }

  Widget _buildManageTab(bool isDark) {
    return DefaultTabController(
      length: 2,
      child: Column(children: [
        TabBar(
          labelColor: isDark ? Colors.amber : const Color(0xFF003366), 
          unselectedLabelColor: Colors.grey, 
          indicatorColor: isDark ? Colors.amber : const Color(0xFF003366), 
          tabs: const [Tab(text: "PLACES"), Tab(text: "CONTACTS")]
        ),
        Expanded(child: TabBarView(children: [_buildPlacesList(isDark), _buildContactsList(isDark)])),
      ]),
    );
  }

  Widget _buildPlacesList(bool isDark) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('places').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("No records found", style: TextStyle(color: Colors.grey)));
        return ListView(padding: const EdgeInsets.all(10), children: snapshot.data!.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>? ?? {};
          final String name = data['name']?.toString() ?? 'Unnamed';
          final String campus = data['campus']?.toString() ?? 'Unknown';
          final String imageUrl = data['imageUrl']?.toString() ?? "";
          return Card(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            elevation: 2, margin: const EdgeInsets.only(bottom: 10), 
            child: ListTile(
              leading: ClipRRect(borderRadius: BorderRadius.circular(8), child: imageUrl.isNotEmpty ? Image.network(imageUrl, width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (c,e,s) => const Icon(Icons.image_not_supported)) : const Icon(Icons.place, color: Colors.blue)), 
              title: Text(name, style: TextStyle(color: isDark ? Colors.white : Colors.black)), 
              subtitle: Text(campus, style: const TextStyle(color: Colors.grey)), 
              trailing: IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () => _deleteItem(doc, true))
            )
          );
        }).toList());
      },
    );
  }

  Widget _buildContactsList(bool isDark) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('emergency_contacts').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("No contacts found", style: TextStyle(color: Colors.grey)));
        return ListView(padding: const EdgeInsets.all(10), children: snapshot.data!.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>? ?? {};
          final String name = data['name']?.toString() ?? 'No Name';
          final String phone = data['phone']?.toString() ?? 'No Phone';
          return Card(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            elevation: 2, margin: const EdgeInsets.only(bottom: 10), 
            child: ListTile(
              leading: const CircleAvatar(backgroundColor: Colors.green, child: Icon(Icons.phone, color: Colors.white, size: 20)), 
              title: Text(name, style: TextStyle(color: isDark ? Colors.white : Colors.black)), 
              subtitle: Text(phone, style: const TextStyle(color: Colors.grey)), 
              trailing: IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () => _deleteItem(doc, false))
            )
          );
        }).toList());
      },
    );
  }

  Future<void> _deleteItem(DocumentSnapshot doc, bool isPlace) async {
    bool? confirm = await showDialog(context: context, builder: (c) => AlertDialog(title: const Text("Delete Record"), content: const Text("Are you sure?"), actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text("CANCEL")), TextButton(onPressed: () => Navigator.pop(c, true), child: const Text("DELETE", style: TextStyle(color: Colors.red)))]));
    if (confirm == true) {
      if (isPlace) {
        final data = doc.data() as Map<String, dynamic>? ?? {};
        final String imageUrl = data['imageUrl']?.toString() ?? "";
        if (imageUrl.isNotEmpty) { try { await FirebaseStorage.instance.refFromURL(imageUrl).delete(); } catch (_) {} }
      }
      await doc.reference.delete();
    }
  }

  Future<void> _uploadAndSave() async {
    if (!_formKey.currentState!.validate() || _selectedXFile == null) {
      if (_selectedXFile == null) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select an image first!")));
      return;
    }
    
    final name = _nameController.text.trim();
    final campus = _selectedCampus;
    final category = _selectedCategory;
    final desc = _descController.text.trim();
    final lat = double.tryParse(_latController.text) ?? 0.0;
    final lng = double.tryParse(_lngController.text) ?? 0.0;

    setState(() { _isUploading = true; _uploadProgress = 0; });
    try {
      String fileName = "uog_${DateTime.now().millisecondsSinceEpoch}.jpg";
      Reference storageRef = FirebaseStorage.instance.ref().child('campus_images/$fileName');
      UploadTask uploadTask = kIsWeb ? storageRef.putData(await _selectedXFile!.readAsBytes()) : storageRef.putFile(File(_selectedXFile!.path));
      uploadTask.snapshotEvents.listen((s) { if (mounted) setState(() => _uploadProgress = s.bytesTransferred / s.totalBytes); });
      TaskSnapshot snap = await uploadTask;
      String url = await snap.ref.getDownloadURL();
      
      final placeData = {
        'name': name, 
        'category': category, 
        'campus': campus, 
        'description': desc, 
        'imageUrl': url, 
        'latitude': lat, 
        'longitude': lng, 
        'createdAt': FieldValue.serverTimestamp()
      };
      
      // Save to Cloud
      await FirebaseFirestore.instance.collection('places').add(placeData);
      
      // Save to Local Database for offline support (if not web)
      if (!kIsWeb) {
        await DatabaseHelper().insertPlace(Place(
          name: name,
          category: category,
          campus: campus,
          location: LatLng(lat, lng),
          description: desc,
          imagePath: url,
        ));
      }

      _nameController.clear(); _latController.clear(); _lngController.clear(); _descController.clear(); 
      setState(() => _selectedXFile = null);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Place saved successfully!"), backgroundColor: Colors.green));
    } catch (e) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red)); } finally { if (mounted) setState(() => _isUploading = false); }
  }

  @override
  void dispose() { _nameController.dispose(); _latController.dispose(); _lngController.dispose(); _descController.dispose(); _contactNameController.dispose(); _contactPhoneController.dispose(); super.dispose(); }

  Widget _buildAddPlaceForm(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(key: _formKey, child: Column(children: [
        if (_isUploading) ...[
          LinearProgressIndicator(value: _uploadProgress, minHeight: 8, borderRadius: BorderRadius.circular(10), color: Colors.blue, backgroundColor: Colors.blue.withOpacity(0.2)),
          const SizedBox(height: 5),
          Text("${(_uploadProgress * 100).toStringAsFixed(0)}% Uploaded", style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
        ],
        const SizedBox(height: 15),
        GestureDetector(
          onTap: () async {
            final XFile? img = await ImagePicker().pickImage(source: ImageSource.gallery);
            if (img != null) setState(() => _selectedXFile = img);
          },
          child: Container(
            height: 180, width: double.infinity, 
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.grey[100], 
              borderRadius: BorderRadius.circular(20), 
              border: Border.all(color: isDark ? Colors.white10 : Colors.grey[300]!)
            ),
            child: _selectedXFile != null 
              ? ClipRRect(borderRadius: BorderRadius.circular(20), child: kIsWeb ? Image.network(_selectedXFile!.path, fit: BoxFit.cover) : Image.file(File(_selectedXFile!.path), fit: BoxFit.cover))
              : const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add_photo_alternate, size: 50, color: Colors.grey), Text("Click to select image", style: TextStyle(color: Colors.grey))]),
          ),
        ),
        const SizedBox(height: 20),
        _buildTextField(_nameController, "Place Name", Icons.title, isDark, validator: (v) => v!.isEmpty ? "Required" : null),
        const SizedBox(height: 15),
        Row(children: [
          Expanded(child: _buildDropdown(_selectedCampus, "Campus", _campuses, (v) => setState(() => _selectedCampus = v!), isDark)),
          const SizedBox(width: 10),
          Expanded(child: _buildDropdown(_selectedCategory, "Category", _categories, (v) => setState(() => _selectedCategory = v!), isDark)),
        ]),
        const SizedBox(height: 15),
        _buildTextField(_descController, "Description", Icons.description, isDark, maxLines: 2),
        const SizedBox(height: 15),
        Row(children: [
          Expanded(child: _buildTextField(_latController, "Lat", Icons.location_on, isDark, keyboard: TextInputType.number)),
          const SizedBox(width: 10),
          Expanded(child: _buildTextField(_lngController, "Lng", Icons.location_on, isDark, keyboard: TextInputType.number)),
          const SizedBox(width: 10),
          Container(
            decoration: BoxDecoration(color: const Color(0xFF003366).withOpacity(0.1), shape: BoxShape.circle),
            child: IconButton(onPressed: () async {
              LatLng? loc = await Navigator.push(context, MaterialPageRoute(builder: (context) => LocationPickerScreen(initialLocation: campusCenters[_selectedCampus]!)));
              if (loc != null) setState(() { _latController.text = loc.latitude.toStringAsFixed(6); _lngController.text = loc.longitude.toStringAsFixed(6); });
            }, icon: const Icon(Icons.my_location, color: Color(0xFF003366))),
          ),
        ]),
        const SizedBox(height: 30),
        ElevatedButton(
          onPressed: _isUploading ? null : _uploadAndSave, 
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 55), 
            backgroundColor: const Color(0xFF003366), 
            foregroundColor: Colors.white, 
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
          ), 
          child: const Text("SAVE TO DATABASE", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))
        ),
      ])),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, bool isDark, {TextInputType keyboard = TextInputType.text, int maxLines = 1, String? Function(String?)? validator}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      maxLines: maxLines,
      validator: validator,
      style: TextStyle(color: isDark ? Colors.white : Colors.black),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.blue),
        labelStyle: const TextStyle(color: Colors.grey),
        filled: true,
        fillColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: isDark ? Colors.white10 : Colors.grey[300]!)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Colors.blue)),
      ),
    );
  }

  Widget _buildDropdown(String value, String label, List<String> items, Function(String?) onChanged, bool isDark) {
    return DropdownButtonFormField<String>(
      value: value,
      dropdownColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      style: TextStyle(color: isDark ? Colors.white : Colors.black),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey),
        filled: true,
        fillColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: isDark ? Colors.white10 : Colors.grey[300]!)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Colors.blue)),
      ),
      items: items.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildAddContactForm(bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(25),
      child: Form(key: _contactFormKey, child: Column(children: [
        const Icon(Icons.contact_phone, size: 60, color: Color(0xFF003366)),
        const SizedBox(height: 10),
        Text("Register Emergency Contact", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF003366))),
        const SizedBox(height: 30),
        _buildTextField(_contactNameController, "Name (e.g. Clinic)", Icons.business, isDark, validator: (v) => v!.isEmpty ? "Required" : null),
        const SizedBox(height: 15),
        _buildTextField(_contactPhoneController, "Phone Number", Icons.phone, isDark, keyboard: TextInputType.phone, validator: (v) => v!.isEmpty ? "Required" : null),
        const SizedBox(height: 35),
        SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: () async {
          if (_contactFormKey.currentState!.validate()) {
            final nameStr = _contactNameController.text.trim();
            final phoneStr = _contactPhoneController.text.trim();
            
            await FirebaseFirestore.instance.collection('emergency_contacts').add({
              'name': nameStr, 
              'phone': phoneStr, 
              'createdAt': FieldValue.serverTimestamp()
            });
            
            // Also save locally (if not web)
            if (!kIsWeb) {
              await DatabaseHelper().insertContact(nameStr, phoneStr);
            }
            
            _contactNameController.clear(); _contactPhoneController.clear();
            if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Contact saved successfully!"), backgroundColor: Colors.green));
          }
        }, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF003366), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: const Text("REGISTER CONTACT"))),
      ])),
    );
  }
}
