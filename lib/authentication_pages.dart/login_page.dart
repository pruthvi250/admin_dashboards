// ignore_for_file: library_private_types_in_public_api, use_key_in_widget_constructors, non_constant_identifier_names, deprecated_member_use, use_build_context_synchronously

import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e_commers_admin/Controller/authentication.dart';
import 'package:e_commers_admin/View/Admin/dashboard_screen.dart';
import 'package:e_commers_admin/View/Doctor/View/doctor_dashboard.dart';
import 'package:e_commers_admin/View/Vendor/Home_page.dart';
import 'package:e_commers_admin/View/pathalogy/dashboard.dart';
import 'package:e_commers_admin/authentication_pages.dart/signup.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final Authentication auth = Authentication();
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  String? selectedRole;
  String? loginEmail;

  final List<String> roles = ['Admin', 'vendors', 'doctors', 'pathologies'];

  Future<void> getloginIf() async{
    QuerySnapshot querySnapshot =await  firestore.collection(selectedRole!).where("email",isEqualTo: _usernameController.text.trim()).get();
    loginEmail = querySnapshot.docs.first['email'];
    setState(() {});
  }

  void clearControllers() {
    _usernameController.clear();
    _passwordController.clear();
  }

  void navigateToNext(UserCredential userCredential) async{
    final username = _usernameController.text.trim();

    switch (selectedRole) {
      case 'Admin':
        if (userCredential.user?.email == username) {
          clearControllers();
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DashboardScreen()),
          );
        }
        break;
      case 'vendors':
      await getloginIf();
        if (loginEmail! == username) {
          clearControllers();
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AdminHomePage()),
          );
        }
        break;
      case 'doctors':
      await getloginIf();
        if (loginEmail! == username) {
          clearControllers();
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DoctorDashboard()),
          );
        }else{
          log("select valid role");
        }
        break; 

      case 'pathologies':
      await getloginIf();
        if (loginEmail! == username) {
          clearControllers();
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DashboardWrapper()),
          );
        }{
          log("select valid role");
        }
        break;

      default:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Please select a valid role."),
            backgroundColor: Colors.red,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 600;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const Text(
                "Baymax",
                style: TextStyle(
                  fontSize: 35,
                  color: Colors.blueAccent,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 50),
              Container(
                width: isMobile ? size.width * 0.9 : 400,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 12,
                      spreadRadius: 4,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Sign In',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueAccent,
                      ),
                    ),
                    const SizedBox(height: 30),

                    /// Role Dropdown
                    DropdownButtonFormField<String>(
                      value: selectedRole,
                      decoration: InputDecoration(
                        labelText: 'Select Role',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      items: roles
                          .map(
                            (role) => DropdownMenuItem(
                              value: role,
                              child: Text(role),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedRole = value;
                        });
                      },
                    ),
                    const SizedBox(height: 20),

                    /// Username
                    TextField(
                      controller: _usernameController,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        prefixIcon: const Icon(Icons.person),
                      ),
                    ),
                    const SizedBox(height: 16),

                    /// Password
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        prefixIcon: const Icon(Icons.lock),
                      ),
                    ),
                    const SizedBox(height: 30),

                    /// Login Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          final email = _usernameController.text.trim();
                          final password = _passwordController.text.trim();

                          if (selectedRole == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Please select your role."),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          final userCredential = await auth.login(
                            email,
                            password,
                            context,
                          );
                          if (userCredential != null &&
                              userCredential.user != null) {
                            navigateToNext(userCredential);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Login failed. Try again."),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          backgroundColor: Colors.blueAccent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'Login',
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Don't have an account?"),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => SignUpPage()),
                            );
                          },
                          child: const Text('Sign Up'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
