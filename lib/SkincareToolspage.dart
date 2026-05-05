import 'package:flutter/material.dart';

class SkincareToolsPage extends StatelessWidget {
  const SkincareToolsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFCAF9F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFFCAF9F3),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Skincare Tools",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF8F7), // soft mint
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  /// TEXT (LEFT)
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Tools that make your skincare routine more effective",
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF3D3D3D),
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          "Little tools, big glow! ",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0B5E57),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 10),

                  /// IMAGE (RIGHT)
                  Image.asset(
                    "assets/images/girl.png",
                    height: 80,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            /// GRID
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.75,
              children: [
                _toolCard(
                  "Jade Roller",
                  "Reduces puffiness & improves circulation",
                  "Best for: Puffiness",
                  "assets/images/jade.png",
                ),
                _toolCard(
                  "Gua Sha",
                  "Lift & improve blood circulation",
                  "Best for: Firming",
                  "assets/images/gua.png",
                ),
                _toolCard(
                  "Cleansing Brush",
                  "Cleans pores & removes dirt",
                  "Best for: exfoliate",
                  "assets/images/brush.png",
                ),
                _toolCard(
                  "Face Steamer",
                  "Opens pores & improves absorption",
                  "Best for: Hydration",
                  "assets/images/spray.png",
                ),
                _toolCard(
                  "Ice Roller",
                  "Tightens pores",
                  "Best for: Swelling",
                  "assets/images/ice.png",
                ),
                _toolCard(
                  "Pimple Patch",
                  "Heals pimples faster",
                  "Best for: Acne",
                  "assets/images/pimple.png",
                ),
                _toolCard(
                  "Blackhead Tool",
                  "Removes blackheads safely",
                  "Best for: Blackheads",
                  "assets/images/black.png",
                ),
                _toolCard(
                  "LED Mask",
                  "Light therapy for skin issues",
                  "Best for: Brightening",
                  "assets/images/led.png",
                ),
              ],
            ),

            const SizedBox(height: 8),

            /// FOOTER
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                children: [
                  Icon(Icons.favorite, color: Colors.pink),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Tools work better with consistency and the right routine.",
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// CARD
  Widget _toolCard(
      String title, String desc, String bestFor, String imagePath) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          /// IMAGE
          Container(
            height: 80,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF8F7),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Image.asset(imagePath),
          ),

          const SizedBox(height: 10),

          /// TITLE
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B5E57),
            ),
          ),

          const SizedBox(height: 5),

          /// DESC
          Text(
            desc,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12),
          ),

          const SizedBox(height: 8),

          /// BEST FOR
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFE6F4F1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              bestFor,
              style: const TextStyle(fontSize: 11),
            ),
          )
        ],
      ),
    );
  }
}
