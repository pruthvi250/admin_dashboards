// ignore_for_file: use_build_context_synchronously

import 'dart:developer';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e_commers_admin/authentication_pages.dart/login_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class DoctorSignup extends StatefulWidget {
  const DoctorSignup({super.key});

  @override
  State<DoctorSignup> createState() => _DoctorSignupState();
}

class _DoctorSignupState extends State<DoctorSignup> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _workexperienceController = TextEditingController();
  final _feesController = TextEditingController();

  Future <String> downloadImage() async{
        String url = await _firebaseStorage.ref().
        child("doctors/${_usernameController.text}").
        getDownloadURL();
          log("Image download");
          return url;
      }

  ImagePicker imagePicker = ImagePicker();
  XFile? doctorImage;


  final _qualificationController = TextEditingController();
  String? selectedRole;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _firebaseStorage = FirebaseStorage.instance;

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
                SizedBox(height: 10),

                Stack(
                  children: [
                  Padding(
                    padding: const EdgeInsets.all(15),
                    child: ClipRRect(
                      borderRadius: BorderRadiusGeometry.circular(50),
                      child: Container(
                        height: 100,
                        width: 100,
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20),color: Colors.grey),
                        child:Image.asset("assets/avatar.png",
                        height: 100,
                        width: 100,
                        fit: BoxFit.cover
                        )
                      ),
                    ),
                  ),

                  Positioned(
                    right: 25,
                    top: 95,
                    child: GestureDetector(
                      onTap: () async{
                        doctorImage = await  imagePicker.pickImage(source: ImageSource.gallery);
                        if(doctorImage?.path != null){
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Image add succesfully"),
                                backgroundColor: Colors.green,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          setState(() {});
                        } else{
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Image Not added"),
                                backgroundColor: Colors.red,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                        }
                      },
                      child: Icon(Icons.edit,color: Colors.blue,)))
                  ]
                ),

                // Username
                TextField(
                  controller: _usernameController,
                  decoration: InputDecoration(
                    labelText: 'username',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                SizedBox(height: 16),

                // Email
                TextField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: 'email',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: Icon(Icons.email),
                  ),
                ),
                SizedBox(height: 16),

                // Password
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: Icon(Icons.lock),
                  ),
                ),
                SizedBox(height: 30),

                // Phone Number
                TextField(
                  keyboardType: TextInputType.phone,
                  controller: _phoneController,
                  decoration: InputDecoration(
                    labelText: 'Phone Number ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: Icon(Icons.phone),
                  ),
                ),

                // 
                SizedBox(height: 30),
                TextField(
                  controller: _qualificationController,
                  decoration: InputDecoration(
                    labelText: 'your Qualification ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: Icon(Icons.school),
                  ),
                ),
                SizedBox(height: 30),
                TextField(
                  keyboardType: TextInputType.number,
                  controller: _workexperienceController,
                  decoration: InputDecoration(
                    labelText: 'your Work Experience ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: Icon(Icons.work),
                  ),
                ),
                SizedBox(height: 30),
                TextField(
                  keyboardType: TextInputType.number,
                  controller: _feesController,
                  decoration: InputDecoration(
                    labelText: 'enter your Charges ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: Icon(Icons.money),
                  ),
                ),
                SizedBox(height: 30),

                // Sign Up Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async{
                      if (_emailController.text.trim().isNotEmpty &&
      _passwordController.text.trim().isNotEmpty &&
      _feesController.text.trim().isNotEmpty &&
      _qualificationController.text.trim().isNotEmpty &&
      _workexperienceController.text.trim().isNotEmpty &&
      _usernameController.text.trim().isNotEmpty &&
      doctorImage != null) {
        
    final FirebaseAuth auth = FirebaseAuth.instance;
    await auth.createUserWithEmailAndPassword(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );

    final storageRef = _firebaseStorage.ref().child("products/${_usernameController.text}");

    if (kIsWeb) {
      Uint8List imageData = await doctorImage!.readAsBytes();
      await storageRef.putData(imageData);
    } else {
      await storageRef.putFile(File(doctorImage!.path));
    }

    String productPhoto = await downloadImage();

    Map<String, dynamic> doctordata = {
      'username': _usernameController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.trim(),
      'password': _passwordController.text.trim(),
      'qualification': _qualificationController.text.trim(),
      'work_experience': _workexperienceController.text.trim(),
      "charges": _feesController.text.trim(),
      "ProfilePic": productPhoto
    };

    await _firestore.collection('doctors').add(doctordata);
    log("Data added to Firestore: $doctordata");

    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) {
      return LoginPage();
    }));
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Fill all the fields"),
        backgroundColor: Colors.red,
      ),
    );
  }
                    },
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: Colors.blueAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Sign Up',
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