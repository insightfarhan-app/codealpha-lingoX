import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lingo_x/HomePage/homepage.dart';
import 'package:lottie/lottie.dart';
import 'package:lingo_x/BottomBar/quiz_page.dart';

class QuizResultPage extends StatelessWidget {
  final int score;
  final int total;

  const QuizResultPage({
    super.key,
    required this.score,
    required this.total,
    required Null Function() onRestart,
  });

  @override
  Widget build(BuildContext context) {
    double percentage = (score / total) * 100;

    String message;
    String animation;
    if (score == total) {
      message = "🎉 Excellent! Perfect Score 🌟";
      animation = "assets/animations/success.json";
    } else if (score > total / 2) {
      message = "👏 Good Job! Keep practicing 💪";
      animation = "assets/animations/good.json";
    } else {
      message = "🔥 Don’t worry, practice makes perfect!";
      animation = "assets/animations/try_again.json";
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 🎬 Animated Result
                SizedBox(
                  height: 200,
                  child: Lottie.asset(animation, repeat: false),
                ),
                const SizedBox(height: 20),

                // 🏆 Title
                Text(
                  "Quiz Completed!",
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF6D28D9),
                  ),
                ),
                const SizedBox(height: 8),

                // ✨ Message
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(fontSize: 18, color: Colors.black87),
                ),
                const SizedBox(height: 30),

                // 📊 Score Card
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 24,
                    horizontal: 32,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        "$score / $total",
                        style: GoogleFonts.poppins(
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF3B82F6),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "${percentage.toStringAsFixed(1)}%",
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                // 🔘 Buttons
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const QuizPage()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6D28D9),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  icon: const Icon(Icons.restart_alt, color: Colors.white),
                  label: Text(
                    "Take New Quiz",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const HomePage()),
                      (route) => false,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 14,
                    ),
                    side: const BorderSide(color: Color(0xFFF59E0B), width: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  icon: const Icon(Icons.home, color: Color(0xFFF59E0B)),
                  label: Text(
                    "Go Home",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: const Color(0xFFF59E0B),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
