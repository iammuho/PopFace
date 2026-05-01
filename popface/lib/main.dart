import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:popface/screens/menu_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const PopFaceApp());
}

class PopFaceApp extends StatelessWidget {
  const PopFaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PopFace',
      home: MenuScreen(),
    );
  }
}
