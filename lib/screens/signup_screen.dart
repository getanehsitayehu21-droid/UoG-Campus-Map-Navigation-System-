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
 * Email :-getanehsitayehu21@gmail.com
 * telegram:- @gecho1g
 */

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController(); 
  bool _isLoading = false;

  Future<void> _submitSignup() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      try {
        // Remove spaces and special characters for a valid email/username
        String firstName = _firstNameController.text.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
        String lastName = _lastNameController.text.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
        
        if (firstName.isEmpty || lastName.isEmpty) {
          throw Exception("Name contains invalid characters");
        }

        String lastNamePart = lastName.length >= 3 ? lastName.substring(0, 3) : lastName;
        String username = "$firstName.$lastNamePart";
        String email = "$username@uog.edu";
        String password = "admin123";

        // Firebase Auth: Create new user
        UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        // Firestore: Store additional data
        await FirebaseFirestore.instance.collection('admins').doc(userCredential.user!.uid).set({
          'firstName': _firstNameController.text.trim(),
          'lastName': _lastNameController.text.trim(),
          'phone': _phoneController.text.trim(),
          'contactEmail': _emailController.text.trim(),
          'username': username,
          'authEmail': email,
          'role': 'admin',
          'createdAt': FieldValue.serverTimestamp(),
        });

        if (mounted) {
          _showSuccessDialog(username);
        }
      } on FirebaseAuthException catch (e) {
        String message = e.message ?? "An error occurred";
        if (e.code == 'operation-not-allowed') {
          message = "Email/Password sign-in is NOT enabled in Firebase Console. Please enable it under Build > Authentication > Sign-in method.";
        } else if (e.code == 'email-already-in-use') {
          message = "This admin name is already registered.";
        } else if (e.code == 'invalid-email') {
          message = "The generated email is invalid. Please check the name fields.";
        }
        _showErrorSnackBar("Firebase Error (${e.code}): $message");
      } catch (e) {
        _showErrorSnackBar("Error: ${e.toString()}");
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message), 
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 8),
        action: SnackBarAction(label: "OK", textColor: Colors.white, onPressed: () {}),
      )
    );
  }

  void _showSuccessDialog(String username) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("Admin Created Successfully"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Login Credentials:", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text("Username: $username"),
            const Text("Password: admin123"),
            const SizedBox(height: 10),
            const Text("Please keep this information safe.", style: TextStyle(color: Colors.red, fontSize: 12)),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context); 
            },
            child: const Text("GO TO LOGIN"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Admin Registration'),
        backgroundColor: const Color(0xFF003366),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Create Admin Account",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF003366)),
              ),
              const SizedBox(height: 30),
              
              TextFormField(
                controller: _firstNameController,
                decoration: const InputDecoration(labelText: "First Name", border: OutlineInputBorder(), prefixIcon: Icon(Icons.person_outline)),
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              const SizedBox(height: 15),
              
              TextFormField(
                controller: _lastNameController,
                decoration: const InputDecoration(labelText: "Last Name", border: OutlineInputBorder(), prefixIcon: Icon(Icons.person_outline)),
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              const SizedBox(height: 15),
              
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: "Phone Number", border: OutlineInputBorder(), prefixIcon: Icon(Icons.phone)),
                keyboardType: TextInputType.phone,
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              const SizedBox(height: 15),
              
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: "Contact Email", border: OutlineInputBorder(), prefixIcon: Icon(Icons.email_outlined)),
                keyboardType: TextInputType.emailAddress,
                validator: (v) => v!.isEmpty || !v.contains("@") ? "Enter a valid email" : null,
              ),
              const SizedBox(height: 30),
              
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitSignup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF003366),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("CREATE ADMIN", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }
}
