import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lingo_x/BottomBar/quiz_result.dart';
import 'package:lingo_x/Data/quiz_data.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  List<Map<String, dynamic>> _questions = [];
  int _currentIndex = 0;
  int _score = 0;
  String? _selectedAnswer;
  bool _answered = false;

  @override
  void initState() {
    super.initState();
    _generateQuiz();
  }

  void _generateQuiz() {
    _questions = List<Map<String, dynamic>>.from(quizQuestions)..shuffle();
    _questions = _questions.take(10).toList();
    _currentIndex = 0;
    _score = 0;
    _selectedAnswer = null;
    _answered = false;
  }

  void _nextQuestion() {
    if (_answered) {
      if (_currentIndex < _questions.length - 1) {
        setState(() {
          _currentIndex++;
          _selectedAnswer = null;
          _answered = false;
        });
      } else {
        _showResult();
      }
    }
  }

  void _checkAnswer(String option) {
    if (_answered) return;
    setState(() {
      _selectedAnswer = option;
      _answered = true;
      if (option == _questions[_currentIndex]["answer"]) {
        _score++;
      }
    });
  }

  void _showResult() async {
    await _updateDailyProgressWithFirestore(_score);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => QuizResultPage(
          score: _score,
          total: _questions.length,
          onRestart: () {
            setState(() {
              _generateQuiz();
            });
          },
        ),
      ),
    );
  }

  // 🔹 Firestore daily progress update
  Future<void> _updateDailyProgressWithFirestore(int score) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final today = DateTime.now();
    final todayStr = "${today.year}-${today.month}-${today.day}";

    final dailyRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('progress')
        .doc('daily');

    final dailySnap = await dailyRef.get();

    double currentProgress = 0;
    double currentXP = 0;

    if (dailySnap.exists) {
      final data = dailySnap.data()!;
      if (data['date'] != todayStr) {
        // New day: reset progress
        currentProgress = 0;
        currentXP = 0;
      } else {
        currentProgress = (data['progress'] ?? 0.0).toDouble();
        currentXP = (data['xp'] ?? 0.0).toDouble();
      }
    }

    // 🔹 Each quiz question contributes equally to daily progress
    double progressIncrement = score / _questions.length;
    currentProgress += progressIncrement;
    currentProgress = currentProgress.clamp(0.0, 1.0);

    currentXP += score * 100; // 100 XP per correct answer

    await dailyRef.set({
      'date': todayStr,
      'progress': currentProgress,
      'xp': currentXP,
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) return const SizedBox();

    final question = _questions[_currentIndex];
    double progress = (_currentIndex + 1) / _questions.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 2,
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFF6D28D9), Color(0xFF3B82F6)],
          ).createShader(bounds),
          child: Text(
            "English Quiz",
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // Question progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 12,
                  backgroundColor: Colors.grey.shade300,
                  valueColor: const AlwaysStoppedAnimation(Color(0xFF6D28D9)),
                ),
              ),
              const SizedBox(height: 25),

              // Question Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Text(
                  question["question"],
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1F2937),
                  ),
                ),
              ),
              const SizedBox(height: 25),

              // Options
              Expanded(
                child: ListView.builder(
                  itemCount: question["options"].length,
                  itemBuilder: (context, index) {
                    final option = question["options"][index];
                    final isSelected = option == _selectedAnswer;
                    final isCorrect = option == question["answer"];

                    Color fillColor = Colors.white;
                    Color borderColor = Colors.grey.shade400;
                    Color textColor = const Color(0xFF1F2937);

                    if (_answered) {
                      if (isCorrect) {
                        fillColor = Colors.green.shade100;
                        borderColor = Colors.green;
                        textColor = Colors.green.shade800;
                      } else if (isSelected && !isCorrect) {
                        fillColor = Colors.red.shade100;
                        borderColor = Colors.red;
                        textColor = Colors.red.shade800;
                      }
                    } else if (isSelected) {
                      fillColor = const Color(0xFF6D28D9).withOpacity(0.1);
                      borderColor = const Color(0xFF6D28D9);
                      textColor = const Color(0xFF6D28D9);
                    }

                    return GestureDetector(
                      onTap: () => _checkAnswer(option),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(vertical: 10),
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 18,
                        ),
                        decoration: BoxDecoration(
                          color: fillColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: borderColor, width: 2),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSelected
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              color: isSelected
                                  ? const Color(0xFF6D28D9)
                                  : Colors.grey,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                option,
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: textColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Next Button
              ElevatedButton(
                onPressed: _nextQuestion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF59E0B),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 50,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 6,
                ),
                child: Text(
                  _currentIndex == _questions.length - 1
                      ? "Finish 🎯"
                      : "Next →",
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}
