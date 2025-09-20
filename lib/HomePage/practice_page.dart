import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PracticePage extends StatefulWidget {
  const PracticePage({super.key});

  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage> {
  List<dynamic> practiceData = [];
  List<dynamic> filteredData = [];
  int currentIndex = 0;
  int score = 0;
  int correctAnswers = 0;
  int wrongAnswers = 0;
  bool isAnswered = false;
  String selectedAnswer = "";
  String selectedCategory = "all";
  TextEditingController translationController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadState();
    loadPracticeData();
  }

  @override
  void dispose() {
    translationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      currentIndex = prefs.getInt("currentIndex") ?? 0;
      score = prefs.getInt("score") ?? 0;
      correctAnswers = prefs.getInt("correctAnswers") ?? 0;
      wrongAnswers = prefs.getInt("wrongAnswers") ?? 0;
      selectedCategory = prefs.getString("selectedCategory") ?? "all";
    });
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt("currentIndex", currentIndex);
    await prefs.setInt("score", score);
    await prefs.setInt("correctAnswers", correctAnswers);
    await prefs.setInt("wrongAnswers", wrongAnswers);
    await prefs.setString("selectedCategory", selectedCategory);
  }

  Future<void> loadPracticeData() async {
    final String response = await rootBundle.loadString(
      "assets/library/practice_data.json",
    );
    final data = json.decode(response);

    setState(() {
      practiceData = data["practice"];
      _filterByCategory(selectedCategory);
    });
  }

  void _filterByCategory(String category) {
    setState(() {
      if (category == "all") {
        filteredData = practiceData;
      } else {
        filteredData = practiceData
            .where((item) => item["type"] == category)
            .toList();
      }
      currentIndex = 0;
      selectedCategory = category;
    });
    _saveState();
  }

  void _checkAnswer(String answer, dynamic correctAnswer) {
    setState(() {
      isAnswered = true;
      selectedAnswer = answer;

      final userAns = _normalizeAnswer(answer);

      List<String> validAnswers = [];

      if (correctAnswer is String) {
        validAnswers = [_normalizeAnswer(correctAnswer)];
      } else if (correctAnswer is List) {
        validAnswers = correctAnswer
            .map((a) => _normalizeAnswer(a.toString()))
            .toList();
      } else {
        validAnswers = [_normalizeAnswer(correctAnswer.toString())];
      }

      print('User answer: "$userAns"');
      print('Valid answers: $validAnswers');
      print('Match found: ${validAnswers.contains(userAns)}');

      if (validAnswers.contains(userAns)) {
        score++;
        correctAnswers++;
        print('Correct! Score: $score');
      } else {
        wrongAnswers++;
        print('Wrong! Total wrong: $wrongAnswers');
      }
    });

    Future.delayed(const Duration(seconds: 1), () {
      _nextQuestion();
    });
  }

  String _normalizeAnswer(String input) {
    return input
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  void _nextQuestion() {
    if (currentIndex < filteredData.length - 1) {
      setState(() {
        currentIndex++;
        isAnswered = false;
        selectedAnswer = "";
        translationController.clear();
      });
      _saveState();
    } else {
      _showFinishDialog();
    }
  }

  void _resetProgress() {
    setState(() {
      currentIndex = 0;
      score = 0;
      correctAnswers = 0;
      wrongAnswers = 0;
      isAnswered = false;
      selectedAnswer = "";
      translationController.clear();
    });
    _saveState();
  }

  void _showFinishDialog() {
    double percentage =
        (correctAnswers / (correctAnswers + wrongAnswers)) * 100;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("🎉 Practice Completed!"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Correct: $correctAnswers ✅"),
            Text("Wrong: $wrongAnswers ❌"),
            const SizedBox(height: 10),
            Text(
              "Final Score: ${percentage.toStringAsFixed(1)}%",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6D28D9),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resetProgress();
            },
            child: const Text("🔄 Restart"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("✅ Close"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (filteredData.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final item = filteredData[currentIndex];
    final String type = item["type"];
    final String question = item["question"] ?? "";

    double percentage = (correctAnswers + wrongAnswers) > 0
        ? (correctAnswers / (correctAnswers + wrongAnswers)) * 100
        : 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6D28D9),
        elevation: 3,
        title: Text(
          "Practice (${selectedCategory.toUpperCase()})",
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_alt, color: Colors.white),
            onSelected: _filterByCategory,
            itemBuilder: (context) => [
              const PopupMenuItem(value: "all", child: Text("All")),
              const PopupMenuItem(value: "mcq", child: Text("MCQs")),
              const PopupMenuItem(
                value: "fill_blank",
                child: Text("Fill in Blanks"),
              ),
              const PopupMenuItem(value: "rearrange", child: Text("Rearrange")),
              const PopupMenuItem(
                value: "translation",
                child: Text("Translation"),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 80),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: 8,
                        color: Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _scoreStat(
                                Icons.check_circle,
                                correctAnswers,
                                "Correct",
                                Colors.green,
                              ),
                              _scoreStat(
                                Icons.cancel,
                                wrongAnswers,
                                "Wrong",
                                Colors.red,
                              ),
                              _scoreStat(
                                Icons.star,
                                percentage.toInt(),
                                "Score %",
                                const Color(0xFF6D28D9),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      LinearProgressIndicator(
                        value: (currentIndex + 1) / filteredData.length,
                        backgroundColor: Colors.grey.shade300,
                        color: const Color(0xFF3B82F6),
                        minHeight: 10,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      const SizedBox(height: 20),

                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 500),
                          child: Container(
                            key: ValueKey(currentIndex),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF6D28D9), Color(0xFF3B82F6)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  question,
                                  style: GoogleFonts.montserrat(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                if (type == "mcq") _mcqWidget(item),
                                if (type == "fill_blank")
                                  _fillBlankWidget(item),
                                if (type == "rearrange") _rearrangeWidget(item),
                                if (type == "translation")
                                  _translationWidget(item),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Action Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF59E0B),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 25,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: _resetProgress,
                            icon: const Icon(
                              Icons.refresh,
                              color: Colors.white,
                            ),
                            label: const Text(
                              "Reset",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF6D28D9),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 25,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: _showFinishDialog,
                            icon: const Icon(Icons.flag, color: Colors.white),
                            label: const Text(
                              "Finish",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _scoreStat(IconData icon, int value, String label, Color color) {
    return Column(
      children: [
        CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          radius: 26,
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(height: 8),
        Text(
          "$value",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: const Color(0xFF1F2937),
          ),
        ),
      ],
    );
  }

  Widget _mcqWidget(Map item) {
    List options = List.from(item["options"]);
    options.shuffle(Random());

    return Column(
      children: options.map((opt) {
        final isCorrect =
            _normalizeAnswer(opt.toString()) ==
            _normalizeAnswer(item["answer"].toString());
        final isSelected = opt == selectedAnswer;

        Color bgColor = Colors.white;
        if (isAnswered) {
          if (isSelected && isCorrect) {
            bgColor = Colors.green;
          } else if (isSelected && !isCorrect) {
            bgColor = Colors.red;
          } else if (isCorrect) {
            bgColor = Colors.green;
          }
        }

        return GestureDetector(
          onTap: () {
            if (!isAnswered) _checkAnswer(opt, item["answer"]);
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.circle_outlined, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    opt,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      color: const Color(0xFF1F2937),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _fillBlankWidget(Map item) {
    final controller = TextEditingController();
    return Column(
      children: [
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: "Type your answer...",
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 12,
              horizontal: 16,
            ),
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF3B82F6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: () {
            if (!isAnswered) {
              _checkAnswer(controller.text, item["answer"]);
            }
          },
          child: const Text("Check", style: TextStyle(color: Colors.white)),
        ),
        if (isAnswered)
          Text(
            "Correct Answer: ${item["answer"]}",
            style: const TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
      ],
    );
  }

  Widget _rearrangeWidget(Map item) {
    final words = (item["words"] as List).cast<String>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: words
              .map(
                (word) => Chip(
                  label: Text(
                    word,
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF1F2937),
                    ),
                  ),
                  backgroundColor: Colors.white,
                  elevation: 3,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                ),
              )
              .toList(),
        ),
        if (isAnswered)
          Text(
            "Correct Answer: ${item["answer"]}",
            style: const TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
      ],
    );
  }

  Widget _translationWidget(Map item) {
    return Column(
      children: [
        TextField(
          controller: translationController,
          decoration: InputDecoration(
            hintText: "Translate here...",
            filled: true,
            fillColor: const Color.fromARGB(255, 11, 11, 11),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 12,
              horizontal: 16,
            ),
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF59E0B),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: () {
            if (!isAnswered && translationController.text.isNotEmpty) {
              _checkAnswer(translationController.text, item["answer"]);
            }
          },
          child: const Text("Check", style: TextStyle(color: Colors.white)),
        ),
        if (isAnswered)
          Column(
            children: [
              const SizedBox(height: 10),
              Text(
                "Your answer: $selectedAnswer",
                style: const TextStyle(
                  color: Colors.yellow,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                "Correct Answer: ${item["answer"] is List ? (item["answer"] as List).join(" OR ") : item["answer"]}",
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
