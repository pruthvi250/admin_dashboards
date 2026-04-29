import 'package:flutter/material.dart';

class WelcomeBanner extends StatelessWidget {
  const WelcomeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double containerHeight = constraints.maxWidth > 600 ? 250 : 200;
        double fontSize = constraints.maxWidth > 600 ? 32 : 24;
        double padding = constraints.maxWidth > 600 ? 32 : 20;
        
        return Container(
          height: containerHeight,
          padding: EdgeInsets.all(padding),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            image: const DecorationImage(
              image: AssetImage('assets/images/healthcare.png'),
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(Colors.black54, BlendMode.darken),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Welcome back,", style: TextStyle(fontSize: 16, color: Colors.white70)),
              Text("Admin", style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 8),
              const Flexible(
                child: Text(
                  "Oversee and manage the health of your platform.",
                  style: TextStyle(color: Colors.white70),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
              const Spacer(),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.analytics_outlined, color: Colors.white, size: 18),
                  label: const Text("Generate Report", style: TextStyle(color: Colors.white, fontSize: 14)),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: Colors.white54),
                    ),
                  ),
                ),
              )
            ],
          ),
        );
      },
    );
  }
}