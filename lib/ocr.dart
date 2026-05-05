import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:string_similarity/string_similarity.dart';

class BannedProduct extends StatefulWidget {
  @override
  _BannedProductState createState() => _BannedProductState();
}

class _BannedProductState extends State<BannedProduct> {
  File? _image;
  String _extractedText = "";
  List<String> bannedProducts = [];
  final TextEditingController _searchController = TextEditingController();

  final ImagePicker _picker = ImagePicker();
  final TextRecognizer _textRecognizer = TextRecognizer();

  @override
  void initState() {
    super.initState();
    _loadBannedProducts();
  }

  // Load banned products from JSON file
  Future<void> _loadBannedProducts() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/List.json');
      final Map<String, dynamic> data = json.decode(jsonString);
      setState(() {
        bannedProducts = data["Sheet1"]
            .map<String>((item) => item["Nama Produk"].toString())
            .toList();
      });
      print("✅ JSON Loaded Successfully!");
      print("📜 Banned Products List: $bannedProducts");
    } catch (e) {
      print("❌ Error loading JSON: $e");
    }
  }

  // Function to pick image from gallery
  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
      _scanText();
    }
  }

  // Function to capture image from camera
  Future<void> _captureImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
      _scanText();
    }
  }

  // Function to scan text from the image using ML Kit
  Future<void> _scanText() async {
    if (_image == null) return;

    final inputImage = InputImage.fromFile(_image!);
    final RecognizedText recognizedText =
        await _textRecognizer.processImage(inputImage);

    List<String> lines = recognizedText.text.split("\n");

    // Extract first 3 lines for better accuracy
    String extractedText = lines.take(3).join(" ");

    setState(() {
      _extractedText = extractedText;
    });

    _checkBannedProducts(_extractedText);
  }

  // Function to check if extracted text matches a banned product
  void _checkBannedProducts(String text) {
    String cleanedText = _cleanText(text);

    print("🔎 Extracted Text: $cleanedText");

    for (String banned in bannedProducts) {
      String cleanedBanned = _cleanText(banned);

      double similarity = cleanedText.similarityTo(cleanedBanned);
      print("⚖ Comparing with: $cleanedBanned - Similarity: $similarity");

      if (cleanedText.contains(cleanedBanned) || similarity >= 0.7) {
        _showAlert("⚠ Warning!", "$banned is a banned product.");
        return;
      }
    }
    _showAlert("✅ Safe", "No banned products detected.");
  }

  // Search Function: Checks if the user-entered product is in the banned list
  void _searchProduct() {
    String query = _cleanText(_searchController.text);

    if (query.isEmpty) return;

    for (String banned in bannedProducts) {
      String cleanedBanned = _cleanText(banned);

      double similarity = query.similarityTo(cleanedBanned);
      print("🔍 Searching: $query vs $cleanedBanned - Similarity: $similarity");

      if (query.contains(cleanedBanned) || similarity >= 0.7) {
        _showAlert("⚠ Warning!", "$banned is a banned product.");
        return;
      }
    }
    _showAlert("✅ Safe", "No banned products detected.");
  }

  // Clean text: Remove special characters and standardize
  String _cleanText(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9 ]'), '') // Remove special characters
        .replaceAll(
            RegExp(r'\s+'), ' ') // Replace multiple spaces with single space
        .trim();
  }

  // Function to show an alert dialog
  void _showAlert(String title, String message) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("OK"),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _textRecognizer.close();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Product Scanner")),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_image != null) Image.file(_image!, height: 200),
              ElevatedButton(
                onPressed: _captureImage,
                child: Text("Capture Image"),
              ),
              ElevatedButton(
                onPressed: _pickImage,
                child: Text("Pick from Gallery"),
              ),
              SizedBox(height: 10),
              Text(
                "Extracted Text:",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Text(
                _extractedText,
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: "Search Product",
                  border: OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(Icons.search),
                    onPressed: _searchProduct,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
