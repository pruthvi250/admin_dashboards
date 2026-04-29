
// import 'package:e_commers_admin/View/Doctor/View/doctor_dashboard.dart';
// import 'package:e_commers_admin/View/Doctor/widget/doctor_drawer.dart';
// import 'package:flutter/material.dart';

// class Analetics extends StatefulWidget {
//   const Analetics({super.key});

//   @override
//   State<Analetics> createState() => _AnaleticsState();
// }

// class _AnaleticsState extends State<Analetics> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//        appBar: AppBar(
//         actions: [
//            Padding(
//             padding: const EdgeInsets.all(10),
//             child: IconButton(onPressed: (){
//               Navigator.of(context).pushReplacement(  MaterialPageRoute(builder: (context)=>DoctorDashboard()));
//             }, icon: Icon(Icons.home))
//           ),
//         ],
//         ),
//       drawer: const DoctorDrawer(currentPage: 'Analytics'),
//       body: Column(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           Center(child: Text("Analetics"))
//         ],
//       ),
//     );
//   }
// }