// ignore_for_file: use_key_in_widget_constructors, library_private_types_in_public_api, deprecated_member_use, non_constant_identifier_names

import 'package:e_commers_admin/authentication_pages.dart/doctor_signup.dart';
import 'package:e_commers_admin/authentication_pages.dart/pathology_signup.dart';
import 'package:e_commers_admin/authentication_pages.dart/vender_signup.dart';
import 'package:flutter/material.dart';

class SignUpPage extends StatefulWidget {
  @override
  _SignUpPageState createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  String? selectedRole;

  final List<String> roles = ['Vendor', 'Doctor', 'Pathology'];

  Navigation() {
    
          switch (selectedRole) {
            // case 'Admin':
            //   Navigator.push(context, MaterialPageRoute(builder: (_) => AdminPage()));
            //   break;

            case 'Vendor':             
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => VenderSignup()),
              );
              break;
          
            case 'Doctor':         
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => DoctorSignup()),
              );            
              break;

            case 'Pathology':
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PathologySignup()),
              );
              break;
          }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 600;

    return Scaffold(
      backgroundColor: Color(0xFFF2F2F2),
      appBar: AppBar(title: Text("Sign Up")),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: isMobile ? size.width * 0.9 : 400,
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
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
                Text(
                  'Create Account',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueAccent,
                  ),
                ),
                SizedBox(height: 30),

                // Role Dropdown
                DropdownButtonFormField<String>(
                  value: selectedRole,
                  decoration: InputDecoration(
                    labelText: 'Select Role',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: roles.map((role) {
                    return DropdownMenuItem(
                      value: role,
                      child: Text(role), 
                      );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedRole = value;
                    });
                  },
                ),
                SizedBox(height: 20),

                // Sign Up Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: (){
                     Navigation();
                    },
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: Colors.blueAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Next',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),

                // Go back to Login
                SizedBox(height: 16),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text("Already have an account? Login"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
