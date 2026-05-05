import 'package:flutter/material.dart';
import 'package:skindetect/active.dart';
import 'product.dart';
import 'beauty_facts_api.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:skindetect/home_page.dart';
import 'package:skindetect/profile.dart';

class ProductListPage extends StatefulWidget {
  final List<String> ingredients;
  final String? selectedIngredient;

  const ProductListPage({
    super.key,
    required this.ingredients,
    this.selectedIngredient,
  });

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  late Future<List<Product>> futureProducts;

  TextEditingController searchController = TextEditingController();
  String? selectedType;

  final List<String> excludedTypes = [
    "body salts",
    "body wash",
    "bath oil",
    "peel",
    "balm",
    "oil",
    "exfoliator",
  ];

  @override
  void initState() {
    super.initState();
    futureProducts = ApiService.fetchProducts();

    // ✅ SHOW "wrinkle" in search bar (normalized)
    if (widget.selectedIngredient != null) {
      searchController.text = normalizeConcern(widget.selectedIngredient!);
    }
  }

  // normalize (remove plural "s")
  String normalizeConcern(String text) {
    text = text.toLowerCase().trim();

    switch (text) {
      case "dark circles":
        return "dark circle";
      case "wrinkles":
        return "wrinkle";
      case "dark spots":
        return "dark spot";
      case "blackheads":
        return "blackhead";
      case "acne":
        return "acne";
      default:
        return text;
    }

    //return text;
  }

  // general normalize
  String normalize(String text) {
    return text.toLowerCase().trim();
  }

  // convert API string → list
  List<String> parseIngredients(String raw) {
    return raw
        .replaceAll("[", "")
        .replaceAll("]", "")
        .replaceAll("'", "")
        .split(",")
        .map((e) => e.trim().toLowerCase())
        .toList();
  }

  // NEW: MATCHED INGREDIENTS FUNCTION
  List<String> getMatchedIngredients(
      List<String> userIngredients, List<String> productIngredients) {
    return userIngredients
        .where((ingredient) => productIngredients.contains(ingredient))
        .toList();
  }

  List<String> getProductTypes(List<Product> products) {
    return products
        .map((p) => p.type)
        .where((e) => e != null && e.isNotEmpty)
        .cast<String>()
        .toSet()
        .toList();
  }

  //  FILTER
  List<Product> applyFilters(List<Product> products) {
    final concern = widget.selectedIngredient != null
        ? normalizeConcern(widget.selectedIngredient!)
        : null;

    final userIngredients =
        widget.ingredients.map((e) => e.toLowerCase()).toList();

    final searchText = normalize(searchController.text);

    // SPECIAL CASE: DARK CIRCLE
    if (concern == "dark circle") {
      return products
          .where((product) {
            final productName = normalize(product.name);
            final productIngredients =
                parseIngredients(product.cleanIngreds ?? "");

            final matchesName = productName.contains("dark circle") ||
                productIngredients.contains("caffeine");

            final matchesIngredients = widget.ingredients.any(
              (ingredient) =>
                  productIngredients.contains(ingredient.toLowerCase()),
            );

            return matchesName && matchesIngredients;
          })
          .take(10)
          .toList();
    }

    if (concern == "acne") {
      return products
          .where((product) {
            final productName = normalize(product.name);
            final productIngredients =
                parseIngredients(product.cleanIngreds ?? "");

            final matchesName =
                productName.contains("redness") || productName.contains("acne");

            final matchesIngredients = widget.ingredients.any(
              (ingredient) =>
                  productIngredients.contains(ingredient.toLowerCase()),
            );

            return matchesName && matchesIngredients;
          })
          .take(5)
          .toList();
    }

    if (concern == null) {
      return products.where((product) {
        final type = (product.type ?? "").toLowerCase();

        if (excludedTypes.contains(type)) return false;
        final matchesSearch =
            searchText.isEmpty || normalize(product.name).contains(searchText);

        final matchesType = selectedType == null ||
            selectedType == "All" ||
            product.type == selectedType;

        return matchesSearch && matchesType;
      }).toList();
    }

    return products.where((product) {
      final type = product.type.toLowerCase();

      if (excludedTypes.contains(type)) return false;
      final productName = normalize(product.name);

      final productIngredients = parseIngredients(product.cleanIngreds ?? "");

      final matchesConcern =
          productName.contains(concern) || productName.contains("${concern}s");

      final matchesIngredients = userIngredients.any(
        (ingredient) => productIngredients.contains(ingredient),
      );

      final matchesSearch =
          searchText.isEmpty || productName.contains(searchText);

      return matchesConcern && matchesIngredients && matchesSearch;
    }).toList();
  }

  void _onTap(int index) {
    if (index == 2) return;

    if (index == 0) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => HomePage()));
    } else if (index == 1) {
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => SkincareList(
                    concern: '',
                  )));
    } else if (index == 3) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => ProfilePage()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100, // 🔥 modern background
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 202, 249, 243),
        elevation: 0,
        centerTitle: true,
        title: Text(
          "SkinCare Products",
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
      body: FutureBuilder<List<Product>>(
        future: futureProducts,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No products found"));
          }

          List<Product> products = snapshot.data!;
          List<String> types = getProductTypes(products);

          products = applyFilters(products);

          return Column(
            children: [
              //  SEARCH BAR
              Padding(
                padding: const EdgeInsets.all(10),
                child: TextField(
                  controller: searchController,
                  onChanged: (value) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: "Search product...",
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              // DROPDOWN
              if (widget.selectedIngredient == null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: selectedType,
                    hint: const Text("Filter by product type"),
                    items: [
                      const DropdownMenuItem(
                        value: "All",
                        child: Text("All"),
                      ),
                      ...types.map((type) => DropdownMenuItem(
                            value: type,
                            child: Text(type),
                          )),
                    ],
                    onChanged: (value) {
                      setState(() {
                        selectedType = value;
                      });
                    },
                  ),
                ),

              const SizedBox(height: 10),

              Expanded(
                child: ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];

                    final productIngredients =
                        parseIngredients(product.cleanIngreds ?? "");

                    List<String> matched = getMatchedIngredients(
                      widget.ingredients.map((e) => e.toLowerCase()).toList(),
                      productIngredients,
                    );

                    if (matched.isEmpty) {
                      final concern = widget.selectedIngredient != null
                          ? normalizeConcern(widget.selectedIngredient!)
                          : null;

                      if (concern == "dark circle") {
                        matched = [
                          "caffeine",
                        ];
                      }
                    }

                    return Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // PRODUCT NAME ONLY (CLEAN HEADER)
                            Text(
                              product.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 8),

                            // SUBTEXT (optional light detail)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.blueGrey.shade50,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                product.type ?? "Unknown type",
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.blueGrey.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            Divider(color: Colors.grey.shade200),

                            const SizedBox(height: 10),

                            // INGREDIENT CHIPS (ONLY CHIPS IN UI)
                            if (matched.isNotEmpty)
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: matched.map((ingredient) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade100,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      ingredient,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  );
                                }).toList(),
                              )
                            else
                              Text(
                                "No matching ingredients",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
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
