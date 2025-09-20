import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PhrasesPage extends StatefulWidget {
  final Map<String, List<Map<String, String>>> phrasesData;

  const PhrasesPage({super.key, required this.phrasesData});

  @override
  State<PhrasesPage> createState() => _PhrasesPageState();
}

class _PhrasesPageState extends State<PhrasesPage> {
  final FlutterTts flutterTts = FlutterTts();
  final user = FirebaseAuth.instance.currentUser;

  int _currentLevelIndex = 0;
  int _currentPhraseIndex = 0;
  late List<String> _levels;

  @override
  void initState() {
    super.initState();
    _levels = widget.phrasesData.keys.toList();
    _loadProgress();
  }

  Future<void> _saveProgress() async {
    if (user == null) return;

    final level = _levels[_currentLevelIndex];
    final phrases = widget.phrasesData[level]!;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .collection('progress')
          .doc('phrases')
          .set({
            level: (_currentPhraseIndex + 1) / phrases.length,
          }, SetOptions(merge: true));
    } catch (e) {
      print("Error saving phrases progress: $e");
    }
  }

  // 🔹 Load progress from Firestore
  Future<void> _loadProgress() async {
    if (user == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('progress')
        .doc('phrases')
        .get();

    if (snapshot.exists) {
      final data = snapshot.data()!;
      setState(() {
        for (int i = 0; i < _levels.length; i++) {
          final level = _levels[i];
          if (data[level] != null) {
            final phrases = widget.phrasesData[level]!;
            _currentPhraseIndex = (data[level]! * phrases.length).toInt() - 1;
            if (_currentPhraseIndex < 0) _currentPhraseIndex = 0;
            _currentLevelIndex = i;
          }
        }
      });
    }
  }

  Future<void> _speak(String text) async {
    await flutterTts.stop();
    await flutterTts.setLanguage("en-US");
    await flutterTts.setPitch(1.0);
    await flutterTts.speak(text);
  }

  void _goToNext() async {
    final currentLevel = _levels[_currentLevelIndex];
    final phrases = widget.phrasesData[currentLevel]!;

    setState(() {
      if (_currentPhraseIndex < phrases.length - 1) {
        _currentPhraseIndex++;
      } else if (_currentLevelIndex < _levels.length - 1) {
        _currentLevelIndex++;
        _currentPhraseIndex = 0;
      } else {
        _currentLevelIndex = 0;
        _currentPhraseIndex = 0;
        Navigator.pop(context);
      }
    });

    await _saveProgress();
  }

  double _getFontSize(
    String english,
    String urdu,
    double maxSize,
    double minSize,
  ) {
    int maxLength = english.length > urdu.length ? english.length : urdu.length;
    if (maxLength <= 5) return maxSize;
    if (maxLength <= 15) return maxSize - 8;
    if (maxLength <= 25) return maxSize - 16;
    return minSize;
  }

  @override
  Widget build(BuildContext context) {
    String currentLevel = _levels[_currentLevelIndex];
    List<Map<String, String>> phrases = widget.phrasesData[currentLevel]!;
    final phrase = phrases[_currentPhraseIndex];

    String englishText = phrase["english"]!;
    String urduText = phrase["urdu"]!;

    double baseFontSize = _getFontSize(englishText, urduText, 60, 22);
    double englishFontSize = baseFontSize;
    double urduFontSize = baseFontSize * 0.6;

    double progress = (_currentPhraseIndex + 1) / phrases.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: Text(
          "Phrases - ${currentLevel[0].toUpperCase()}${currentLevel.substring(1)}",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFFF3F4F6),
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF6D28D9),
        elevation: 2,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 50,
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _levels.length,
                itemBuilder: (context, index) {
                  bool isSelected = index == _currentLevelIndex;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _currentLevelIndex = index;
                        _currentPhraseIndex = 0;
                      });
                      _saveProgress();
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? const LinearGradient(
                                colors: [Color(0xFF6D28D9), Color(0xFF3B82F6)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : null,
                        color: isSelected ? null : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? Colors.transparent
                              : const Color(0xFF6D28D9),
                          width: 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: const Color(
                                    0xFF6D28D9,
                                  ).withOpacity(0.3),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ]
                            : [],
                      ),
                      child: Center(
                        child: Text(
                          _levels[index][0].toUpperCase() +
                              _levels[index].substring(1),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF1F2937),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.grey.shade300,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF3B82F6),
                      ),
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Progress: ${_currentPhraseIndex + 1} / ${phrases.length}",
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: GestureDetector(
                onTap: () => _speak(englishText),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  transitionBuilder: (child, anim) =>
                      ScaleTransition(scale: anim, child: child),
                  child: Card(
                    key: ValueKey(englishText),
                    margin: const EdgeInsets.all(24),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 10,
                    child: Container(
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6D28D9), Color(0xFF3B82F6)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              englishText,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: englishFontSize,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              urduText,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: urduFontSize,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFFF59E0B),
                              ),
                            ),
                            const SizedBox(height: 30),
                            const Text(
                              "🔊 Tap to Listen",
                              style: TextStyle(
                                fontSize: 16,
                                fontStyle: FontStyle.italic,
                                color: Color.fromARGB(179, 228, 221, 221),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 100),
          ],
        ),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: ElevatedButton(
        onPressed: _goToNext,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFF59E0B),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 6,
        ),
        child: Text(
          _currentLevelIndex == _levels.length - 1 &&
                  _currentPhraseIndex ==
                      widget.phrasesData[_levels[_currentLevelIndex]]!.length -
                          1
              ? "🎉 Finish Phrases"
              : "Next →",
          style: const TextStyle(fontSize: 18, color: Colors.white),
        ),
      ),
    );
  }
}
