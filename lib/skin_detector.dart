import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:skindetect/active.dart';
import 'package:skindetect/home_page.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:flutter/services.dart';
import 'package:skindetect/skin_data.dart';
import 'package:google_fonts/google_fonts.dart';

class SkinDetector extends StatefulWidget {
  @override
  _SkinDetectorState createState() => _SkinDetectorState();
}

class _SkinDetectorState extends State<SkinDetector> {
  File? _selectedImage;
  String _result = "No image selected";
  String cleanResult(String result) {
    return result.split(":")[0].trim();
  }

  late Interpreter _interpreter;
  bool _isModelLoaded = false;
  List<String> _labels = [];

  @override
  void initState() {
    super.initState();
    _loadModel();
    _loadLabels();
  }

  Future<img.Image?> _detectFaceAndCrop(File imageFile) async {
    try {
      // ✅ Correct way for ML Kit
      final inputImage = InputImage.fromFilePath(imageFile.path);

      final faceDetector = FaceDetector(
        options: FaceDetectorOptions(
          performanceMode: FaceDetectorMode.accurate,
        ),
      );

      final faces = await faceDetector.processImage(inputImage);

      print("Faces detected: ${faces.length}");

      if (faces.isEmpty) {
        print("❌ No face detected!");
        faceDetector.close();
        return null;
      }

      final face = faces.first;
      final boundingBox = face.boundingBox;

      // ✅ Decode image safely
      final bytes = await imageFile.readAsBytes();
      img.Image? original = img.decodeImage(bytes);

      if (original == null) {
        print("❌ Image decode failed!");
        faceDetector.close();
        return null;
      }

      // ✅ Safe bounding box
      int left = boundingBox.left.toInt();
      int top = boundingBox.top.toInt();
      int width = boundingBox.width.toInt();
      int height = boundingBox.height.toInt();

      // Clamp values
      left = left.clamp(0, original.width - 1);
      top = top.clamp(0, original.height - 1);
      width = width.clamp(1, original.width - left);
      height = height.clamp(1, original.height - top);

      if (width <= 0 || height <= 0) {
        print("❌ Invalid crop size!");
        faceDetector.close();
        return null;
      }

      // ✅ NEW correct syntax for image package
      img.Image cropped = img.copyCrop(
        original,
        left,
        top,
        width,
        height,
      );

      faceDetector.close();
      return cropped;
    } catch (e) {
      print("❌ Face detection error: $e");
      return null;
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await ImagePicker().pickImage(source: source);
    if (pickedFile == null) return;

    File imageFile = File(pickedFile.path);

    // 1️⃣ Detect face automatically
    img.Image? croppedFace = await _detectFaceAndCrop(imageFile);

    if (croppedFace != null) {
      print("✅ Face detected, processing...");

      // ✅ SAFE saving (FIXED)
      final tempDir = Directory.systemTemp;
      final path = '${tempDir.path}/face.png';

      final bytes = img.encodePng(croppedFace);

      if (bytes.isEmpty) {
        print("❌ Image encoding failed!");
        return;
      }

      final croppedFile = await File(path).writeAsBytes(bytes);
      print("✅ Face image saved successfully");

      setState(() {
        _selectedImage = croppedFile;
        _result = "Processing...";
      });

      // 2️⃣ Let user crop specific area
      File? userCroppedFile = await _cropImage(croppedFile);

      if (userCroppedFile != null) {
        print("✅ User cropped image");
        setState(() => _selectedImage = userCroppedFile);

        try {
          _runModel(userCroppedFile);
        } catch (e) {
          print("❌ Model crash: $e");
        }
      } else {
        print("⚠️ User skipped cropping");

        try {
          _runModel(croppedFile);
        } catch (e) {
          print("❌ Model crash: $e");
        }
      }
    } else {
      // ❌ No face detected → STOP here
      setState(() {
        _selectedImage = imageFile;
        _result = "❌ No face detected! Please upload a clear face photo.";
      });

      return; // 🔥 VERY IMPORTANT (prevents model from running)
    }
  }

  Future<File?> _cropImage(File imageFile) async {
    CroppedFile? croppedFile = await ImageCropper().cropImage(
      sourcePath: imageFile.path,
    );

    if (croppedFile != null) {
      return File(croppedFile.path);
    }
    return null;
  }

  Future<void> _loadModel() async {
    try {
      _interpreter = await Interpreter.fromAsset('assets/model_unquant.tflite');
      setState(() => _isModelLoaded = true);
      print("✅ Model loaded successfully!");
    } catch (e) {
      print("❌ Error loading model: $e");
    }
  }

  Future<void> _loadLabels() async {
    try {
      String labelsString = await rootBundle.loadString('assets/labels.txt');
      setState(() {
        _labels = labelsString
            .split('\n')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty) // ✅ remove empty lines
            .toList();
      });
      print("✅ Labels loaded: $_labels");
    } catch (e) {
      print("❌ Error loading labels: $e");
      setState(() => _labels = ["Dark Spots", "Dark Circles", "Wrinkles"]);
    }
  }

  Future<void> _runModel(File imageFile) async {
    if (!_isModelLoaded) {
      setState(() => _result = "Model is not loaded!");
      return;
    }

    try {
      // Decode image
      img.Image? imageInput = img.decodeImage(imageFile.readAsBytesSync());
      if (imageInput == null) {
        setState(() => _result = "Error: Could not decode image!");
        return;
      }

      // Resize to model input size
      imageInput = img.copyResize(imageInput, width: 224, height: 224);

      // Convert to normalized input [1,224,224,3]
      var input = List.generate(1, (_) {
        return List.generate(224, (y) {
          return List.generate(224, (x) {
            final pixel = imageInput!.getPixel(x, y);
            return [
              img.getRed(pixel) / 255.0,
              img.getGreen(pixel) / 255.0,
              img.getBlue(pixel) / 255.0,
            ];
          });
        });
      });

      // Output buffer [1,3] exactly
      var output = List.generate(1, (_) => List.filled(_labels.length, 0.0));

      // Run interpreter
      _interpreter.run(input, output);

      // Get max confidence
      List<double> outputList = output[0].cast<double>();
      int maxIndex =
          outputList.indexOf(outputList.reduce((a, b) => a > b ? a : b));
      String detectedIssue = _labels[maxIndex];

      setState(() => _result = detectedIssue);
    } catch (e) {
      print("❌ Error processing image: $e");
      setState(() => _result = "Error: Failed to process image!");
    }
  }

  @override
  void dispose() {
    _interpreter.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 202, 249, 243),
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Skin Detector",
          style: GoogleFonts.hedvigLettersSerif(
            color: Colors.black,
            fontSize: 22,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (_) => HomePage(),
              ),
              (route) => false,
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            /// 📷 IMAGE CARD
            Container(
              width: double.infinity,
              height: 220,
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 6, 6, 6).withOpacity(0.4),
                borderRadius: BorderRadius.circular(20),
              ),
              child: _selectedImage != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.file(
                        _selectedImage!,
                        fit: BoxFit.cover,
                      ),
                    )
                  : const Icon(Icons.image,
                      size: 80, color: Color.fromARGB(255, 215, 215, 215)),
            ),

            const SizedBox(height: 20),

            /// 📊 RESULT CARD
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black,
                    blurRadius: 8,
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Detected Skin Concern",
                    style: TextStyle(
                      fontSize: 14,
                      color: Color.fromARGB(255, 119, 119, 119),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _result.isEmpty ? "—" : _result,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// 🧠 WHAT IS CONTAINER
            if (_result.isNotEmpty && !_result.contains("No image"))
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "What is this?",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      skinConditions.containsKey(cleanResult(_result))
                          ? skinConditions[cleanResult(_result)]!["what"]!
                          : "No information available.",
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 16),

            /// ⚠️ CAUSES CONTAINER
            if (_result.isNotEmpty && !_result.contains("No image"))
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF7FF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Causes",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      skinConditions.containsKey(cleanResult(_result))
                          ? skinConditions[cleanResult(_result)]!["causes"]!
                          : "No information available.",
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 20),

            /// 📸 BUTTONS
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(
                      Icons.photo_library,
                      color: Colors.black,
                    ),
                    label: const Text(
                      "Gallery",
                      style: TextStyle(
                        fontSize: 16,
                        color: Color.fromARGB(255, 0, 0, 0),
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: const Color.fromARGB(255, 62, 253, 211),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt,
                        color: Color.fromARGB(255, 62, 253, 211)),
                    label: const Text(
                      "Camera",
                      style: TextStyle(
                        fontSize: 16,
                        color: Color.fromARGB(255, 25, 224, 194),
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: const Color.fromARGB(255, 0, 0, 0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            /// 🔥 NEXT STEP BUTTON (you will use this later)
            if (_result.isNotEmpty &&
                !_result.contains("No image") &&
                _result != "Other Diseases" &&
                _result != "Normal skin")
              ElevatedButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SkincareList(
                        concern: _result,
                      ),
                    ),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 154, 176, 176),
                  padding:
                      const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Find Active Ingredients",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
