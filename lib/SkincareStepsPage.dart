import 'package:flutter/material.dart';

class SkincareStepsPage extends StatelessWidget {
  const SkincareStepsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F2F2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F2F2),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Steps to Do Skincare",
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            const Text(
              "Follow the right order for healthy, glowing skin",
              style: TextStyle(
                  fontSize: 14, color: Color.fromARGB(255, 61, 61, 61)),
            ),
            const SizedBox(height: 5),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFE6E6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb, color: Colors.red),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Why order matters?",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        SizedBox(height: 5),
                        Text(
                          "Applying products in the right order helps your skin absorb nutrients better.",
                          style: TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  Image.asset(
                    "assets/images/girl.png",
                    height: 80,
                  )
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildStep(
              1,
              "Cleanser",
              "Remove dirt, oil, and impurities",
              "Use a gentle cleanser",
              "assets/images/cleanser.png",
            ),
            _buildStep(
              2,
              "Toner",
              "Balance skin pH",
              "Apply with cotton pad",
              "assets/images/toner.png",
            ),
            _buildStep(
              3,
              "Serum",
              "Treat acne, dark spots",
              "Use few drops and pat gently",
              "assets/images/serum.png",
            ),
            _buildStep(
              4,
              "Eye Cream",
              "Care for delicate eye area",
              "Use ring finger lightly",
              "assets/images/eyes.png",
            ),
            _buildStep(
              5,
              "Moisturizer",
              "Hydrate and lock moisture",
              "Choose based on skin concerns",
              "assets/images/mois.png",
            ),
            _buildStep(
              6,
              "Sunscreen",
              "Protect from UV rays",
              "Use SPF 30+",
              "assets/images/sun.png",
            ),
            _buildStep(
              7,
              "Night Treatment",
              "Use masks/exfoliants",
              "2-3 times per week",
              "assets/images/night.png",
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFE6E6),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Icon(Icons.favorite, color: Colors.red),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Consistency is key! Good skin takes time.",
                      style: TextStyle(fontWeight: FontWeight.w500),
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

  Widget _buildStep(
      int number, String title, String desc, String tip, String imagePath) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: Colors.pink,
                child: Text(
                  number.toString(),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              Container(
                width: 2,
                height: 60,
                color: Colors.pink.shade100,
              ),
            ],
          ),
          const SizedBox(width: 10),
          Container(
            width: 60,
            height: 60,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.pink.shade50,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Image.asset(imagePath),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                Text(desc, style: const TextStyle(fontSize: 13)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.pink.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lightbulb, size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          tip,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
