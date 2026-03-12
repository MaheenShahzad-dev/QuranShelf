import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:quran_app/Splash.dart';

void main() async{
await Hive.initFlutter();
 await Hive.openBox('bookmarks');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return  ScreenUtilInit(
      designSize: const Size(320, 690), 
      minTextAdapt: true, 
      builder: (_, child) {
        return MaterialApp(
          title: 'Quran Shelf',
          debugShowCheckedModeBanner: false,
          home: const SplashScreen(),
        );
      },
    );
  }
}

