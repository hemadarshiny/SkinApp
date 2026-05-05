import 'package:flutter/material.dart';

class SkincareDoDontPage extends StatefulWidget {
  const SkincareDoDontPage({super.key});

  @override
  State<SkincareDoDontPage> createState() => _SkincareDoDontPageState();
}

class _SkincareDoDontPageState extends State<SkincareDoDontPage> {
  bool isDoSelected = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F6F4),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Skincare Do & Don’t",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFE8FEFB),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.teal.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: const Row(
              children: [
                Icon(Icons.info, color: Colors.teal),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "Follow good skincare habits and avoid harmful ones to keep your skin healthy and glowing.",
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: const Color(0xFFD5F1ED),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => isDoSelected = true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: isDoSelected
                            ? const Color(0xFF2E7D32)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Center(
                        child: Text(
                          "Do",
                          style: TextStyle(
                            color: isDoSelected ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => isDoSelected = false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: !isDoSelected
                            ? const Color(0xFFD32F2F)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Center(
                        child: Text(
                          "Don’t",
                          style: TextStyle(
                            color: !isDoSelected ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                isDoSelected ? "Good Habits ✔" : "Avoid These ❌",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 5),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: isDoSelected
                  ? _buildList(_doList(), true)
                  : _buildList(_dontList(), false),
            ),
          ),
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                colors: [Color(0xFFE6F4F1), Color(0xFFD0F0EA)],
              ),
            ),
            child: const Row(
              children: [
                Icon(Icons.favorite, color: Colors.pink),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "Be kind to your skin, and your skin will thank you! ✨",
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<Map<String, String>> items, bool isDo) {
    return ListView.builder(
      key: ValueKey(isDo),
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];

        return InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {},
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Stack(
              children: [
                Row(
                  children: [
                    Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        color: isDo
                            ? const Color(0xFFE8F5E9)
                            : const Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Image.asset(
                          item["image"]!,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item["title"]!,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item["desc"]!,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: CircleAvatar(
                    radius: 12,
                    backgroundColor: isDo ? Colors.green : Colors.red,
                    child: Icon(
                      isDo ? Icons.check : Icons.close,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Map<String, String>> _doList() => [
        {
          "title": "Cleanse Gently",
          "desc": "Clean your face twice a day",
          "image": "assets/images/clean.png"
        },
        {
          "title": "Use Right Products",
          "desc": "Choose based on skin type",
          "image": "assets/images/product.png"
        },
        {
          "title": "Moisturize Daily",
          "desc": "Keep skin hydrated",
          "image": "assets/images/cmois.png"
        },
        {
          "title": "Wear Sunscreen",
          "desc": "Protect from UV rays",
          "image": "assets/images/sunscreenc.png"
        },
        {
          "title": "Stay Hydrated",
          "desc": "Drink enough water",
          "image": "assets/images/water.png"
        },
        {
          "title": "Get Enough Sleep",
          "desc": "Repair and glow naturally",
          "image": "assets/images/sleep.png"
        },
      ];

  List<Map<String, String>> _dontList() => [
        {
          "title": "Don’t Over-Cleanse",
          "desc": "Can dry out your skin",
          "image": "assets/images/harsh.png"
        },
        {
          "title": "Too Many Products",
          "desc": "Can irritate skin",
          "image": "assets/images/many.png"
        },
        {
          "title": "Don’t Pick Skin",
          "desc": "Causes scars",
          "image": "assets/images/skinc.png"
        },
        {
          "title": "Skip Sunscreen",
          "desc": "Leads to damage",
          "image": "assets/images/sunuse.png"
        },
        {
          "title": "Sleep with Makeup",
          "desc": "Clogs pores & causes acne",
          "image": "assets/images/remove.png"
        },
        {
          "title": "Stay Up Late",
          "desc": "Causes dull skin",
          "image": "assets/images/night.png"
        },
      ];
}
