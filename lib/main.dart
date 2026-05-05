import 'package:flutter/material.dart';
import 'package:skindetect/home_page.dart';
//import 'package:skindetect/main_layout.dart';
//import 'package:skindetect/product_screen.dart';
//import 'package:skindetect/signin_page.dart';
//import 'package:skindetect/skin_detector.dart';
//import 'package:skindetect/ocr.dart';
//import 'package:skindetect/home_page.dart';
//import 'package:skindetect/signin_page.dart';
//import 'package:skindetect/skin_detector.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
//import 'package:skindetect/product_screen.dart';
//import 'package:skindetect/active.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // ✅ Ensure Flutter is ready
  await loadModel(); // 🔥 Load the TFLite model before the app starts
  runApp(const MyApp());
}

// Function to load the TensorFlow Lite model
Future<void> loadModel() async {
  try {
    final interpreter =
        await Interpreter.fromAsset('assets/model_unquant.tflite');
    print("✅ Model loaded successfully!");

    // Debugging: Get model input & output details
    var inputShape = interpreter.getInputTensor(0).shape;
    var outputShape = interpreter.getOutputTensor(0).shape;
    print("📌 Input shape: $inputShape");
    print("📌 Output shape: $outputShape");

    interpreter.close(); // ✅ Close interpreter after loading
  } catch (e) {
    print("❌ Error loading model: $e");
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        title: 'Skin Detection',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        debugShowCheckedModeBanner: false,
        home: const HomePage() // ✅ Start with HomePage
        );
  }
}
