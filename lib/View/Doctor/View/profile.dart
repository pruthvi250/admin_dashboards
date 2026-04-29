// ignore_for_file: use_build_context_synchronously, avoid_print

import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e_commers_admin/View/Doctor/widget/doctor_drawer.dart';
import 'package:e_commers_admin/authentication_pages.dart/login_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> with TickerProviderStateMixin {
  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final ImagePicker imagePicker = ImagePicker();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final workExperienceController = TextEditingController();
  final degreeController = TextEditingController();
  final contactNumberController = TextEditingController();
  final feesController = TextEditingController();

  String? imageUrl;
  XFile? pickedImage;
  bool isLoading = false;
  
  late AnimationController _animationController;
  late AnimationController _profileImageController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _profileImageController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _profileImageController, curve: Curves.elasticOut),
    );
    
    _animationController.forward();
    _profileImageController.forward();
    getUserData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _profileImageController.dispose();
    super.dispose();
  }

  Future<void> getUserData() async {
    try {
      setState(() => isLoading = true);
      final user = firebaseAuth.currentUser;
      if (user == null) {
        setState(() => isLoading = false);
        return;
      }

      final snapshot = await firestore
          .collection('doctors')
          .where('email', isEqualTo: user.email)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final data = snapshot.docs.first.data();
        nameController.text = data['username'] ?? '';
        emailController.text = data['email'] ?? '';
        workExperienceController.text = data['work_experience'] ?? '';
        degreeController.text = data['qualification'] ?? '';
        contactNumberController.text = data['phone'] ?? '';
        feesController.text = data['fees'] ?? data['charges'] ?? '';
        
        // Fetch ProfilePic from Firebase
        final profilePicUrl = data['ProfilePic'];
        if (profilePicUrl != null && profilePicUrl.isNotEmpty) {
          imageUrl = profilePicUrl;
          log('Profile image loaded: $imageUrl');
        } else {
          imageUrl = null;
          log('No profile image found in database');
        }
      }
      setState(() => isLoading = false);
    } catch (e) {
      log('Error loading user data: $e');
      setState(() => isLoading = false);
    }
  }

  /// ✅ Upload Image to Firebase Storage under doctors folder
  Future<String?> uploadImageToFirebase(XFile file) async {
    try {
      final user = firebaseAuth.currentUser;
      if (user == null) return null;

      // Create unique filename with timestamp
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = '${user.uid}_$timestamp.jpg';
      
      // Upload to Firebase Storage under doctors folder
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('doctors')
          .child(fileName);

      UploadTask uploadTask;
      if (kIsWeb) {
        Uint8List bytes = await file.readAsBytes();
        uploadTask = storageRef.putData(bytes);
      } else {
        uploadTask = storageRef.putFile(File(file.path));
      }

      // Wait for upload to complete
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      
      log("Image uploaded successfully: $downloadUrl");
      return downloadUrl;
    } catch (e) {
      log("Error uploading image: $e");
      return null;
    }
  }

  /// ✅ Change Profile Photo - Upload to Firebase Storage and update Firestore
  Future<void> changeProfilePhoto() async {
    try {
      final picked = await imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );
      if (picked == null) return;

      setState(() => isLoading = true);
      _profileImageController.reset();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              const SizedBox(width: 12),
              const Text("Uploading image to Firebase Storage..."),
            ],
          ),
          backgroundColor: Colors.blue,
          duration: const Duration(seconds: 3),
        ),
      );

      // Upload image to Firebase Storage
      final uploadedUrl = await uploadImageToFirebase(picked);
      if (uploadedUrl == null) {
        setState(() => isLoading = false);
        return;
      }

      // Update the local state immediately for UI feedback
      setState(() {
        imageUrl = uploadedUrl;
      });
      
      _profileImageController.forward();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 8),
              const Text("Photo uploaded! Click 'Save Profile' to update."),
            ],
          ),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 3),
        ),
      );
      
      setState(() => isLoading = false);
    } catch (e) {
      log("Error changing profile photo: $e");
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error, color: Colors.white),
              const SizedBox(width: 8),
              Text("Upload failed: $e"),
            ],
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// ✅ Save profile data including updated ProfilePic to Firestore
  Future<void> saveProfileData() async {
    try {
      setState(() => isLoading = true);
      
      final user = firebaseAuth.currentUser;
      if (user == null) {
        setState(() => isLoading = false);
        return;
      }

      // Prepare data to update in Firestore doctors collection
      Map<String, dynamic> data = {
        "email": emailController.text.trim(),
        "phone": contactNumberController.text.trim(),
        "qualification": degreeController.text.trim(),
        "username": nameController.text.trim(),
        "work_experience": workExperienceController.text.trim(),
        "charges": feesController.text.trim(),
        "ProfilePic": imageUrl, // This will include the new uploaded image URL
        "updatedAt": FieldValue.serverTimestamp(),
      };

      // Find and update the doctor document
      final snapshot = await firestore
          .collection('doctors')
          .where('email', isEqualTo: user.email)
          .get();

      if (snapshot.docs.isNotEmpty) {
        // Update existing document
        await firestore
            .collection('doctors')
            .doc(snapshot.docs.first.id)
            .update(data);
        log('Doctor profile updated successfully');
      } else {
        // Create new document if doesn't exist
        data['createdAt'] = FieldValue.serverTimestamp();
        await firestore.collection('doctors').add(data);
        log('New doctor profile created');
      }

      // Refresh data to ensure UI shows updated information
      await getUserData();
      
      setState(() => isLoading = false);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 8),
              const Text("Profile saved successfully!"),
            ],
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      log("Error saving profile: $e");
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error, color: Colors.white),
              const SizedBox(width: 8),
              Text("Save failed: $e"),
            ],
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// ✅ Display profile image fetched from Firebase Firestore ProfilePic field
  Widget _buildProfileImage() {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Stack(
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Colors.blue.shade400, Colors.blue.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(66),
                    child: isLoading
                        ? Container(
                            width: 130,
                            height: 130,
                            color: Colors.grey[200],
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          )
                        : (imageUrl != null && imageUrl!.isNotEmpty)
                            ? Image.network(
                                imageUrl!,
                                height: 130,
                                width: 130,
                                fit: BoxFit.cover,
                                loadingBuilder: (context, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return Container(
                                    width: 130,
                                    height: 130,
                                    color: Colors.grey[200],
                                    child: const Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  );
                                },
                                errorBuilder: (context, error, stackTrace) {
                                  log('Error loading profile image: $error');
                                  return Container(
                                    width: 130,
                                    height: 130,
                                    color: Colors.grey[200],
                                    child: Icon(
                                      Icons.person,
                                      size: 60,
                                      color: Colors.grey[400],
                                    ),
                                  );
                                },
                              )
                            : Container(
                                width: 130,
                                height: 130,
                                color: Colors.grey[200],
                                child: Icon(
                                  Icons.person,
                                  size: 60,
                                  color: Colors.grey[400],
                                ),
                              ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        centerTitle: true,
        title: const Text(
          "Profile",
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => LoginPage()),
                (route) => false,
              );
            },
            tooltip: 'Logout',
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Profile Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: changeProfilePhoto,
                        child: _buildProfileImage(),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        nameController.text.isNotEmpty ? nameController.text : 'Dr. John Smith',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        degreeController.text.isNotEmpty ? degreeController.text : 'Cardiologist',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: isLoading ? null : changeProfilePhoto,
                        icon: isLoading
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Icon(Icons.camera_alt_rounded),
                        label: Text(isLoading ? 'Uploading...' : 'Change Photo'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                // Profile Form
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Personal Information',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 20),
                      
                      TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 400),
                        tween: Tween(begin: 0.0, end: 1.0),
                        builder: (context, value, child) {
                          return Transform.translate(
                            offset: Offset(20 * (1 - value), 0),
                            child: Opacity(
                              opacity: value,
                              child: buildTextField(
                                "Full Name",
                                nameController,
                                TextInputType.text,
                                Icons.person_rounded,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      
                      TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 500),
                        tween: Tween(begin: 0.0, end: 1.0),
                        builder: (context, value, child) {
                          return Transform.translate(
                            offset: Offset(20 * (1 - value), 0),
                            child: Opacity(
                              opacity: value,
                              child: buildTextField(
                                "Email Address",
                                emailController,
                                TextInputType.emailAddress,
                                Icons.email_rounded,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      
                      TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 600),
                        tween: Tween(begin: 0.0, end: 1.0),
                        builder: (context, value, child) {
                          return Transform.translate(
                            offset: Offset(20 * (1 - value), 0),
                            child: Opacity(
                              opacity: value,
                              child: buildTextField(
                                "Contact Number",
                                contactNumberController,
                                TextInputType.phone,
                                Icons.phone_rounded,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      
                      TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 700),
                        tween: Tween(begin: 0.0, end: 1.0),
                        builder: (context, value, child) {
                          return Transform.translate(
                            offset: Offset(20 * (1 - value), 0),
                            child: Opacity(
                              opacity: value,
                              child: buildTextField(
                                "Qualification",
                                degreeController,
                                TextInputType.text,
                                Icons.school_rounded,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      
                      TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 800),
                        tween: Tween(begin: 0.0, end: 1.0),
                        builder: (context, value, child) {
                          return Transform.translate(
                            offset: Offset(20 * (1 - value), 0),
                            child: Opacity(
                              opacity: value,
                              child: buildTextField(
                                "Work Experience (Years)",
                                workExperienceController,
                                TextInputType.number,
                                Icons.work_rounded,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      
                      TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 900),
                        tween: Tween(begin: 0.0, end: 1.0),
                        builder: (context, value, child) {
                          return Transform.translate(
                            offset: Offset(20 * (1 - value), 0),
                            child: Opacity(
                              opacity: value,
                              child: buildTextField(
                                "Consultation Fees",
                                feesController,
                                TextInputType.number,
                                Icons.attach_money_rounded,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                // Save Button
                TweenAnimationBuilder<double>(
                  duration: const Duration(milliseconds: 1000),
                  tween: Tween(begin: 0.0, end: 1.0),
                  builder: (context, value, child) {
                    return Transform.scale(
                      scale: value,
                      child: Container(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : saveProfileData,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                          child: isLoading
                              ? const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'Saving...',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                )
                              : const Text(
                                  'Save Profile',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildTextField(String label, TextEditingController controller, TextInputType type, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: type,
          decoration: InputDecoration(
            hintText: "Enter $label",
            prefixIcon: Icon(
              icon,
              color: Colors.grey[600],
              size: 20,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.blue, width: 2),
            ),
            filled: true,
            fillColor: Colors.grey[50],
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
      ],
    );
  }
}
