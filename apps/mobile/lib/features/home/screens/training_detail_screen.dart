import 'package:flutter/material.dart';

class TrainingDetailScreen extends StatelessWidget {
  final String title;
  final String image;
  final String duration;
  final String level;
  final String calories;

  const TrainingDetailScreen({
    super.key,
    required this.title,
    required this.image,
    required this.duration,
    required this.level,
    required this.calories,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Image.asset(image),
                Positioned.fill(
                  child: Center(
                    child: Icon(
                      Icons.play_circle_fill,
                      size: 64,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                title.toUpperCase(),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _infoItem("⏱ $duration"),
                  _infoItem("🔥 $calories kcal"),
                  _infoItem("🎯 $level"),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  minimumSize: Size(double.infinity, 50),
                ),
                child: const Text("START TRAINING"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoItem(String text) {
    return Text(
      text,
      style: const TextStyle(color: Colors.white70, fontSize: 16),
    );
  }
}
