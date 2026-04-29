// ignore_for_file: curly_braces_in_flow_control_structures, deprecated_member_use, use_build_context_synchronously, unnecessary_string_interpolations

import 'dart:developer';
import 'dart:io' show File; // Only used on non-web
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e_commers_admin/Model/product_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart'; // kIsWeb
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> with TickerProviderStateMixin {
  List<ProductModel> modelproducts = [];
  late AnimationController _animationController;

  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController mrpCtrl = TextEditingController();
  final TextEditingController discountCtrl = TextEditingController();
  String? selectedCategory;
  int? editingIndex;
  final ImagePicker imagePicker = ImagePicker();
  XFile? productImage;

  final FirebaseFirestore firebaseFirestore = FirebaseFirestore.instance;
  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;
  final FirebaseStorage firebaseStorage = FirebaseStorage.instance;

  final List<String> categories = [
    "Nutritional Drink",
    "Health Care Devices",
    "Skin Care",
    "Immunity Booster",
    "Elderly Care",
    "Food & Beverage",
    "Hair Care",
    "Fitness & Health",
    "Oral Care",
    "Smart Watches",
    "Sanitizer & Handwash",
    "Vaporizer & Nebulizer",
    "Weight Management",
    "Support & Braces",
  ];

  /// Uploads the picked image and returns the download URL (works for Web + Mobile)
Future<String?> uploadImageAndGetUrl() async {
  if (productImage == null) return null;

  try {
    // Create a safe file name
    final rawName = nameCtrl.text.trim().isEmpty
        ? DateTime.now().millisecondsSinceEpoch.toString()
        : nameCtrl.text.trim();
    final safeName = rawName.replaceAll(RegExp(r'\s+'), '_');

    // Create Firebase Storage path: products/{vendorEmail}/{fileName}
    final user = firebaseAuth.currentUser;
    final shopSegment =
        (user?.email ?? 'unknown').replaceAll(RegExp(r'[@.]'), '_');
    final fileName = '${safeName}_${DateTime.now().millisecondsSinceEpoch}';
    final storagePath = 'products/$shopSegment/$fileName';
    final storageRef = firebaseStorage.ref().child(storagePath);

    UploadTask uploadTask;

    if (kIsWeb) {
      // ✅ Web: upload bytes
      Uint8List bytes = await productImage!.readAsBytes();
      uploadTask = storageRef.putData(bytes);
    } else {
      // ✅ Mobile / Emulator: upload file
      uploadTask = storageRef.putFile(File(productImage!.path));
    }

    // Wait until upload completes
    final snapshot = await uploadTask.whenComplete(() {});
    // Get download URL after upload success
    final downloadUrl = await snapshot.ref.getDownloadURL();

    log('✅ Image uploaded successfully: $downloadUrl');
    return downloadUrl;
  } on FirebaseException catch (e, st) {
    log('🔥 Firebase Storage Error: $e\n$st');
    return null;
  } catch (e, st) {
    log('🔥 General Error uploading image: $e\n$st');
    return null;
  }
}

Future<void> deleteProduct(ProductModel product) async {
  try {
    // 🔥 Step 1: Delete image from Firebase Storage
    if (product.productImg.isNotEmpty) {
      try {
        final ref = await firebaseStorage.refFromURL(product.productImg);
        await ref.delete();
        log("✅ Image deleted from storage: ${product.productImg}");
      } catch (e) {
        log("⚠️ Image deletion skipped or failed: $e");
      }
    }

    // 🔥 Step 2: Delete product document from Firestore
    await firebaseFirestore.collection('Healthproducts').doc(product.id).delete();
    log("✅ Product deleted from Firestore: ${product.productname}");

    // 🔥 Step 3: Remove from local list
    setState(() {
      modelproducts.remove(product);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("✅ Deleted ${product.productname}"), backgroundColor: Colors.green),
    );
  } catch (e, st) {
    log("❌ Error deleting product: $e\n$st");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Failed to delete product: $e"), backgroundColor: Colors.red),
    );
  }
}


  void addOrUpdateProduct() async {
    // validation
    if (nameCtrl.text.isEmpty ||
        mrpCtrl.text.isEmpty ||
        discountCtrl.text.isEmpty ||
        selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields'), backgroundColor: Colors.red),
      );
      return;
    }

    if (productImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a product image'), backgroundColor: Colors.red),
      );
      return;
    }

    double mrp = double.tryParse(mrpCtrl.text) ?? 0;
    double discount = double.tryParse(discountCtrl.text) ?? 0;
    double finalPrice = mrp - (mrp * discount / 100);

    User? user = firebaseAuth.currentUser;
    log("current user email: ${user?.email}");

    // get vendor/shop details
    QuerySnapshot userData = await firebaseFirestore
        .collection('vendors')
        .where('email', isEqualTo: user?.email)
        .get();

    if (userData.docs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vendor data not found'), backgroundColor: Colors.red),
      );
      return;
    }

    try {
      // upload image and get download URL
      final productPhotoUrl = await uploadImageAndGetUrl();
      if (productPhotoUrl == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Image upload failed'), backgroundColor: Colors.red),
        );
        return;
      }
log("UPLOAD IMAGE $productPhotoUrl");
      final newProduct = {
        "name": nameCtrl.text.trim(),
        "mrp": mrp.toStringAsFixed(2),
        "discount": "${discount.toStringAsFixed(0)} %",
        "finalPrice": finalPrice.toStringAsFixed(2),
        "category": selectedCategory,
        "shopName": userData.docs.first['shopName'],
        "shopemail": userData.docs.first['email'],
        "product photo": productPhotoUrl,
        "location": userData.docs.first['location'],
        "createdAt": FieldValue.serverTimestamp(),
      };

      await firebaseFirestore.collection('Healthproducts').add(newProduct);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("✅ Product Added Successfully!"),
          backgroundColor: Colors.green,
        ),
      );

      // clear inputs
      nameCtrl.clear();
      mrpCtrl.clear();
      discountCtrl.clear();
      selectedCategory = null;
      productImage = null;

      // refresh
      await getUserData();
    } on FirebaseException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Failed to add Product: ${e.message}"), backgroundColor: Colors.red),
      );
    } catch (e, st) {
      log('Unexpected error: $e\n$st');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();
    getUserData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  /// fetches vendor products for the current user and fills modelproducts
  Future<void> getUserData() async {
    try {
      User? user = firebaseAuth.currentUser;
      if (user == null) {
        modelproducts = [];
        setState(() {});
        return;
      }

      // get only products for this vendor
      QuerySnapshot allproducts = await firebaseFirestore
          .collection('Healthproducts')
          .where('shopemail', isEqualTo: user.email)
          .get();

     modelproducts = allproducts.docs.map((doc) {
  final d = doc.data() as Map<String, dynamic>;
  return ProductModel(
    id: doc.id, // ✅ add Firestore doc ID
    productname: d['name'] ?? '',
    venderemail: d['shopemail'] ?? '',
    mrp: d['mrp'] ?? '',
    discount: d['discount'] ?? '',
    finalPrice: d['finalPrice'] ?? '',
    category: d['category'] ?? '',
    productImg: d['product photo'] ?? '',
  );
}).toList();


      setState(() {});
    } catch (e, st) {
      log('Error loading products: $e\n$st');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error loading products: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = editingIndex != null;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeTransition(
              opacity: _animationController,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Medical Products",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2196F3).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "${modelproducts.length} Products",
                      style: const TextStyle(
                        color: Color(0xFF2196F3),
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Add Product Form
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Add New Product",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: nameCtrl,
                          decoration: InputDecoration(
                            labelText: "Product Name",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.grey[50],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: selectedCategory,
                          decoration: InputDecoration(
                            labelText: "Category",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.grey[50],
                          ),
                          items: categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                          onChanged: (val) => setState(() => selectedCategory = val),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: mrpCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: "MRP (₹)",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.grey[50],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextField(
                          controller: discountCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: "Discount (%)",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.grey[50],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () async {
                          final picked = await imagePicker.pickImage(source: ImageSource.gallery);
                          if (picked != null) {
                            setState(() => productImage = picked);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Image added successfully"), backgroundColor: Colors.green),
                            );
                          }
                        },
                        icon: const Icon(Icons.image),
                        label: const Text("Add Image"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[100],
                          foregroundColor: Colors.grey[700],
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        onPressed: addOrUpdateProduct,
                        icon: Icon(isEditing ? Icons.update : Icons.add),
                        label: Text(isEditing ? "Update Product" : "Add Product"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2196F3),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Product Grid
            Expanded(
              child: modelproducts.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 80,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "No products added yet",
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Add your first medical product above",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    )
                  : GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 20,
                        mainAxisSpacing: 20,
                        childAspectRatio: 0.8,
                      ),
                      itemCount: modelproducts.length,
                      itemBuilder: (context, index) {
                        final p = modelproducts[index];
                        return SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 1),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: _animationController,
                            curve: Interval(
                              index * 0.1,
                              1.0,
                              curve: Curves.easeOutCubic,
                            ),
                          )),
                          child: _ProductFlipCard(product: p, onDelete: () => deleteProduct(p)),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductFlipCard extends StatefulWidget {
  final ProductModel product;
  final VoidCallback onDelete;

  const _ProductFlipCard({required this.product, required this.onDelete});

  @override
  State<_ProductFlipCard> createState() => _ProductFlipCardState();
}

class _ProductFlipCardState extends State<_ProductFlipCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _flipAnimation;
  bool isFlipped = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _flip() {
    if (isFlipped) {
      _controller.reverse();
    } else {
      _controller.forward();
    }
    setState(() => isFlipped = !isFlipped);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _flip,
      child: AnimatedBuilder(
        animation: _flipAnimation,
        builder: (context, child) {
          final isShowingFront = _flipAnimation.value < 0.5;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(_flipAnimation.value * 3.14159),
            child: isShowingFront ? _buildFrontCard() : _buildBackCard(),
          );
        },
      ),
    );
  }

  Widget _buildFrontCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                color: Colors.grey[100],
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: widget.product.productImg.isNotEmpty
                    ? Image.network(
                        widget.product.productImg,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: Colors.grey[200],
                          child: Icon(
                            Icons.medical_services,
                            size: 50,
                            color: Colors.grey[400],
                          ),
                        ),
                      )
                    : Container(
                        color: Colors.grey[200],
                        child: Icon(
                          Icons.medical_services,
                          size: 50,
                          color: Colors.grey[400],
                        ),
                      ),
              ),
            ),
          ),
          // Product Info
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.product.productname,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.product.category,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Text(
                        "₹${widget.product.finalPrice}",
                        style: const TextStyle(
                          color: Color(0xFF2196F3),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "₹${widget.product.mrp}",
                        style: TextStyle(
                          color: Colors.grey[500],
                          decoration: TextDecoration.lineThrough,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "${widget.product.discount} OFF",
                      style: const TextStyle(
                        color: Colors.green,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackCard() {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()..rotateY(3.14159),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF2196F3).withOpacity(0.8),
              const Color(0xFF1976D2),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.medical_services,
                color: Colors.white,
                size: 40,
              ),
              const SizedBox(height: 16),
              Text(
                widget.product.productname,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildActionButton(
                    Icons.edit,
                    "Edit",
                    () {},
                  ),
                  _buildActionButton(
                    Icons.delete,
                    "Delete",
                    widget.onDelete,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}