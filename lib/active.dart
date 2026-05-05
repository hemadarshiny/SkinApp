import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:skindetect/home_page.dart';
import 'package:skindetect/product_screen.dart';
import 'package:skindetect/profile.dart';
import 'package:google_fonts/google_fonts.dart';

class SkincareList extends StatefulWidget {
  final String concern;

  const SkincareList({super.key, required this.concern});

  @override
  _SkincareListState createState() => _SkincareListState();
}

class _SkincareListState extends State<SkincareList> {
  final String apiKey =
      'patGEGHCbVJuBT54V.4a721a8d252f8e8b618cae9e6e13df527daef39960a7b3401f8d6884f0984ef3';
  final String baseId = 'appikI7SvKmvHXA9b';
  final String tableName = 'Skincare Ingredients';
  int visibleCount = 3;

  List<Map<String, dynamic>> records = [];
  List<Map<String, dynamic>> filteredRecords = [];

  bool isLoading = true;
  bool showDropdown = false;

  late String selectedType; // ✅ NEW
  final List<String> allowedSkinTypes = [
    "Wrinkles",
    "Dark Circles",
    "Dark Spots",
    "Blackheads",
    "Acne",
  ];

  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    selectedType = widget.concern;
    fetchData();
  }

  // ✅ PRIORITY LIST
  List<String> getPriorityList(String type) {
    switch (type) {
      case "Wrinkles":
        return ["glycine", "ceramide", "peptide", "retinol"];
      case "Dark Circles":
        return ["vitamin c", "azelaic", "lactic", "ceramide", "niacinamide"];
      case "Dark Spots":
        return [
          "glycolic",
          "salicylic",
          "gluconolactone",
          "aloe",
          "niacinamide"
        ];
      default:
        return [];
    }
  }

  // ✅ CLEAN + GROUP SKIN TYPES (UNCHANGED)
  Set<String> _extractSkinTypes(List<Map<String, dynamic>> data) {
    Set<String> rawTypes = {};

    for (var item in data) {
      var skinType = item['Suitable Skin Types'];
      if (skinType == null) continue;

      String raw = skinType
          .toString()
          .replaceAll('[', '')
          .replaceAll(']', '')
          .replaceAll('"', '')
          .replaceAll("'", '');

      List<String> split = raw.split(',');

      for (var value in split) {
        String clean = value.trim();
        if (clean.isNotEmpty && clean.toLowerCase() != 'null') {
          rawTypes.add(clean);
        }
      }
    }

    Map<String, List<String>> groups = {
      "Wrinkles": ["fine line", "dry", "elasticity"],
      "Dark Circles": ["dark circle", "pigment"],
      "Dark Spots": ["impaired", "redness", "post blemish"],
      "Blackheads": ["blackhead", "enlarged pores"],
      "Acne": ["acne", "pimple", "oil"],
    };

    Set<String> finalTypes = {};

    for (var group in groups.entries) {
      for (var item in rawTypes) {
        if (group.value
            .any((e) => item.toLowerCase().contains(e.toLowerCase()))) {
          finalTypes.add(group.key);
        }
      }
    }

    rawTypes.removeWhere((item) {
      for (var group in groups.values) {
        if (group.any((e) => item.toLowerCase().contains(e.toLowerCase()))) {
          return true;
        }
      }
      return false;
    });

    rawTypes.removeWhere((item) {
      String lower = item.toLowerCase();
      return lower.contains('uv') ||
          lower.contains('pregnancy') ||
          lower.contains('texture') ||
          lower.contains('radiance');
    });

    finalTypes.addAll(rawTypes);
    return finalTypes;
  }

  Future<void> fetchData() async {
    final url = Uri.parse(
        'https://api.airtable.com/v0/$baseId/${Uri.encodeComponent(tableName)}');

    final response = await http.get(url, headers: {
      'Authorization': 'Bearer $apiKey',
      'Content-Type': 'application/json',
    });

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      List<Map<String, dynamic>> temp = [];

      for (var record in data['records']) {
        temp.add(record['fields']);
      }

      setState(() {
        records = temp;
        filteredRecords = temp;
        //skinTypes = _extractSkinTypes(temp);
        isLoading = false;
      });
      if (widget.concern.isNotEmpty) {
        _filterBySkinType(widget.concern);
      }
    } else {
      setState(() => isLoading = false);
    }
  }

  // 🔍 SEARCH (UNCHANGED)
  void _filterSearch(String query) {
    final results = records.where((item) {
      final name = item['Name']?.toLowerCase() ?? '';
      return name.contains(query.toLowerCase());
    }).toList();

    setState(() {
      filteredRecords = results;
      showDropdown = query.isNotEmpty;
      visibleCount = 3; // Reset visible count on new search
    });
  }

  // 🌿 FILTER + PRIORITY SORT
  void _filterBySkinType(String type) {
    selectedType = type;

    final priority = getPriorityList(type);

    List<Map<String, dynamic>> results = records.where((item) {
      var skinType = item['Suitable Skin Types'];
      if (skinType == null) return false;

      String raw = skinType.toString().toLowerCase();

      if (type == "Wrinkles") {
        return raw.contains("fine") ||
            raw.contains("dry") ||
            raw.contains("elastic");
      }

      if (type == "Dark Circles") {
        return raw.contains("dark") || raw.contains("pigment");
      }

      if (type == "Dark Spots") {
        return raw.contains("redness") ||
            raw.contains("pigment") ||
            raw.contains("impaired");
      }
      if (type == "Blackheads") {
        return raw.contains("blackhead") && raw.contains("enlarged pores") ||
            raw.contains("oil");
      }

      if (type == "Acne") {
        return raw.contains("acne") && raw.contains("redness");
      }
      return raw.contains(type.toLowerCase());
    }).toList();

    // 🔥 SORT PRIORITY FIRST
    results.sort((a, b) {
      String nameA = (a['Name'] ?? '').toLowerCase();
      String nameB = (b['Name'] ?? '').toLowerCase();

      int indexA = priority.indexWhere((p) => nameA.contains(p));
      int indexB = priority.indexWhere((p) => nameB.contains(p));

      if (indexA == -1) indexA = 999;
      if (indexB == -1) indexB = 999;

      return indexA.compareTo(indexB);
    });

    setState(() {
      filteredRecords = results;
    });
  }

  void _resetFilter() {
    setState(() {
      selectedType = "";
      filteredRecords = records;
    });
  }

  void _onTap(int index) {
    if (index == 1) return;

    if (index == 0) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => HomePage()));
    } else if (index == 2) {
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => ProductListPage(
                    ingredients: [],
                  )));
    } else if (index == 3) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => ProfilePage()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 202, 249, 243),
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Active Ingredients",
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
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // 🔍 SEARCH
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: TextField(
                    controller: searchController,
                    onChanged: _filterSearch,
                    decoration: InputDecoration(
                      hintText: "Search active ingredient...",
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                // 🌿 CHIPS
                SizedBox(
                  height: 45,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: ChoiceChip(
                          label: const Text("All"),
                          selected: selectedType == "",
                          onSelected: (_) => _resetFilter(),
                        ),
                      ),
                      ...allowedSkinTypes.map((type) {
                        Color color;

                        switch (type) {
                          case "Wrinkles":
                            color = Colors.blue;
                            break;
                          case "Dark Circles":
                            color = Colors.green;
                            break;
                          case "Dark Spots":
                            color = Colors.pink;
                            break;
                          case "Blackheads":
                            color = Colors.orange;
                            break;
                          case "Acne":
                            color = Colors.purpleAccent;
                            break;
                          default:
                            color = Colors.yellow;
                        }

                        bool isSelected =
                            selectedType.toLowerCase() == type.toLowerCase();

                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: ChoiceChip(
                            label: Text(type),
                            selected: isSelected,
                            selectedColor: color.withOpacity(0.4),
                            backgroundColor: color.withOpacity(0.2),
                            onSelected: (_) => _filterBySkinType(type),
                            labelStyle: TextStyle(
                              fontSize: isSelected ? 16 : 13,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // 📋 LIST
                Expanded(
                  child: ListView.builder(
                    itemCount: (visibleCount > filteredRecords.length)
                        ? filteredRecords.length
                        : visibleCount,
                    itemBuilder: (context, index) {
                      final item = filteredRecords[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 3,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['Name'] ?? 'No Name',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 6),
                              Text(item['Description'] ?? 'No Description'),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // 🔥 LOAD MORE (MODERN ICON BUTTON ONLY)
                if (visibleCount < filteredRecords.length)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Center(
                      child: IconButton(
                        icon: const Icon(Icons.expand_more),
                        iconSize: 32,
                        onPressed: () {
                          setState(() {
                            visibleCount += 3;
                          });
                        },
                      ),
                    ),
                  ),

                // 🔍 SEARCH PRODUCT BUTTON
                if (selectedType != "")
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: ElevatedButton(
                      onPressed: () {
                        List<String> selectedIngredients = filteredRecords
                            .map((e) => e['Name'].toString().toLowerCase())
                            .toList();

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductListPage(
                              ingredients: selectedIngredients,
                              selectedIngredient: selectedType,
                            ),
                          ),
                        );
                      },
                      child: const Text("Sample Products"),
                    ),
                  ),
              ],
            ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        onTap: _onTap,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Color.fromARGB(255, 2, 127, 118),
        unselectedItemColor: Colors.grey,
        backgroundColor: const Color.fromARGB(255, 202, 249, 243),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
              icon: Icon(Icons.science), label: "Ingredients"),
          BottomNavigationBarItem(
              icon: Icon(Icons.shopping_bag), label: "Products"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}
