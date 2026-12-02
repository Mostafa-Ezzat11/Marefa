import 'package:flutter/material.dart';
import 'package:marefa/constants.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:marefa/onboarding/onboarding1.dart';
import 'package:marefa/onboarding/splash_view.dart';
import 'package:marefa/teacher/views/instructor_courses_view.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const Marefa());
}

class Marefa extends StatelessWidget {
  const Marefa({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        fontFamily: 'OpenSans',
        scaffoldBackgroundColor: AppColors.backgroundColor,
      ),
      home: SplashView(), //Scaffold(
      //   body: PaymentSuccessfulView(),
      //   // body: Center(
      //   //   child: Text(
      //   //     'Welcome my team ✌️',
      //   //     style: TextStyle(fontSize: 25),
      //   //   ),
      //   // ),
      // ),
    );
  }
}
