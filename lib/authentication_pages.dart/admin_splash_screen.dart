// ignore_for_file: use_build_context_synchronously

import 'package:e_commers_admin/authentication_pages.dart/login_page.dart';
import 'package:flutter/material.dart';

class AdminSplashScreen extends StatefulWidget{
  const AdminSplashScreen({super.key});

  @override
  State<StatefulWidget> createState() => _AdminSplashScreenState();
}

class _AdminSplashScreenState extends State{

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginPage()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.6,
                  maxWidth: MediaQuery.of(context).size.width * 0.8,
                ),
                child: Image.network(
                  "https://i.ytimg.com/vi/ybp-30dkt5w/maxresdefault.jpg",
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}