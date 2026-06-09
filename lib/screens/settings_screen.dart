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

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final isDark = settings.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: Text(settings.translate('Settings', 'ቅንብሮች')),
        backgroundColor: const Color(0xFF003366),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        color: isDark ? Colors.black : Colors.grey[50],
        child: ListView(
          children: [
            _buildSectionTitle(context, settings.translate('Appearance', 'የገጽታ ምርጫ')),
            _buildSettingCard(
              context,
              child: SwitchListTile(
                title: Text(settings.translate('Dark Mode', 'ጨለማ ሁኔታ')),
                value: settings.isDarkMode,
                onChanged: (val) => settings.toggleTheme(),
                secondary: Icon(Icons.brightness_4, color: isDark ? Colors.amber : Colors.blueGrey),
              ),
            ),
            _buildSettingCard(
              context,
              child: SwitchListTile(
                title: Text(settings.translate('Satellite View', 'የሳተላይት እይታ')),
                value: settings.isSatelliteView,
                onChanged: (val) => settings.toggleMapView(),
                secondary: Icon(Icons.satellite_alt, color: isDark ? Colors.lightBlueAccent : Colors.blue),
              ),
            ),
            
            _buildSectionTitle(context, settings.translate('Audio & Language', 'ድምፅ እና ቋንቋ')),
            _buildSettingCard(
              context,
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text(settings.translate('Sound Effects', 'የድምፅ ውጤቶች')),
                    value: settings.isSoundOn,
                    onChanged: (val) => settings.toggleSound(),
                    secondary: const Icon(Icons.volume_up, color: Colors.orange),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    title: Text(settings.translate('Language', 'ቋንቋ')),
                    subtitle: Text(settings.locale.languageCode == 'en' ? 'English' : 'አማርኛ'),
                    leading: const Icon(Icons.language, color: Colors.teal),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _showLanguageDialog(context, settings),
                  ),
                ],
              ),
            ),

            _buildSectionTitle(context, settings.translate('Support & Info', 'መረጃ እና ድጋፍ')),
            _buildSettingCard(
              context,
              child: Column(
                children: [
                  ListTile(
                    title: Text(settings.translate('Emergency Contacts', 'የአደጋ ጊዜ ስልኮች')),
                    leading: const Icon(Icons.emergency, color: Colors.red),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _showEmergencyDialog(context, settings),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    title: Text(settings.translate('About App', 'ስለ አፑ')),
                    leading: const Icon(Icons.info_outline, color: Colors.blueGrey),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _showAboutDialogCustom(context, settings),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: Provider.of<SettingsProvider>(context).isDarkMode ? Colors.amber : const Color(0xFF003366),
          fontWeight: FontWeight.bold,
          fontSize: 12,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingCard(BuildContext context, {required Widget child}) {
    final isDark = Provider.of<SettingsProvider>(context).isDarkMode;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: child,
    );
  }

  void _showLanguageDialog(BuildContext context, SettingsProvider settings) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(settings.translate('Select Language', 'ቋንቋ ይምረጡ')),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('English'),
              trailing: settings.locale.languageCode == 'en' ? const Icon(Icons.check, color: Colors.green) : null,
              onTap: () { settings.setLanguage('en'); Navigator.pop(context); }
            ),
            ListTile(
              title: const Text('አማርኛ'),
              trailing: settings.locale.languageCode == 'am' ? const Icon(Icons.check, color: Colors.green) : null,
              onTap: () { settings.setLanguage('am'); Navigator.pop(context); }
            ),
          ],
        ),
      ),
    );
  }

  void _showEmergencyDialog(BuildContext context, SettingsProvider settings) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(settings.translate('Emergency Contacts', 'የአደጋ ጊዜ ስልኮች')),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          width: double.maxFinite,
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('emergency_contacts').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(settings.translate('No emergency contacts found.', 'ምንም የአደጋ ጊዜ ስልክ አልተገኘም።')),
                );
              }
              return ListView.builder(
                shrinkWrap: true,
                itemCount: snapshot.data!.docs.length,
                itemBuilder: (context, i) {
                  var contact = snapshot.data!.docs[i].data() as Map<String, dynamic>;
                  return ListTile(
                    leading: const CircleAvatar(backgroundColor: Colors.red, child: Icon(Icons.phone, color: Colors.white, size: 20)),
                    title: Text(contact['name'] ?? 'Unknown'),
                    subtitle: Text(contact['phone'] ?? ''),
                    onTap: () async {
                      final Uri url = Uri.parse('tel:${contact['phone']}');
                      if (await canLaunchUrl(url)) {
                        await launchUrl(url);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(settings.translate('Could not launch dialer', 'መደወል አልተቻለም'))),
                        );
                      }
                    },
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }

  void _showAboutDialogCustom(BuildContext context, SettingsProvider settings) {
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
}
