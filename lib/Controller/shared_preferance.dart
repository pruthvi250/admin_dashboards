// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:shared_preferences_android/shared_preferences_android.dart';

// class SharedPreferance {
//   String email = "";
//   String password = "";
//   bool isLoggedIn = false;

//   // set data
//   void setData(Map<String, dynamic> userData)async {

//     SharedPreferences setsharedPreferencesobj = await SharedPreferences.getInstance();

//     await setsharedPreferencesobj.setString('email', userData['email']);
//     await setsharedPreferencesobj.setString('password', userData['password']);
//     await setsharedPreferencesobj.setBool('isLoggedIn', userData['isLoggedIn']);

//     // get data
//     void getData() async{
//       SharedPreferences getsharedPreferencesobj = await SharedPreferences.getInstance();

//       email = getsharedPreferencesobj.getString("email") ?? "";
//       password = getsharedPreferencesobj.getString("password") ?? "";
//       isLoggedIn = getsharedPreferencesobj.getBool("isLoggedIn") ?? false;
//     }
//   }


// }