import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:lingo_x/Data/basic_data.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BasicsPage extends StatefulWidget {
  const BasicsPage({super.key, required Map<String, dynamic> basicsData});

  @override
  State<BasicsPage> createState() => _BasicsPageState();
}

class _BasicsPageState extends State<BasicsPage> {
  final FlutterTts flutterTts = FlutterTts();
  int _currentSectionIndex = 0;
  int _currentItemIndex = 0;
  late List<String> _sections;
  final user = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _sections = basicsData.keys.toList();
    _loadProgress();
  }

  Future<void> _updateProgress() async {
    final section = _sections[_currentSectionIndex];
    final sectionProgress =
        (_currentItemIndex + 1) / basicsData[section].length;

    if (user != null) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user!.uid)
            .collection('progress')
            .doc('basics')
            .set({section: sectionProgress}, SetOptions(merge: true));
      } catch (e) {
        print("Error updating Firestore progress: $e");
      }
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('basics_section', _currentSectionIndex);
    await prefs.setInt('basics_item', _currentItemIndex);
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();

    final savedSection = prefs.getInt('basics_section') ?? 0;
    final savedItem = prefs.getInt('basics_item') ?? 0;

    if (mounted) {
      setState(() {
        _currentSectionIndex = savedSection.clamp(0, _sections.length - 1);
        _currentItemIndex = savedItem;
      });
    }

    if (user != null) {
      try {
        final snapshot = await FirebaseFirestore.instance
            .collection('users')
            .doc(user!.uid)
            .collection('progress')
            .doc('basics')
            .get();

        if (snapshot.exists) {
          final data = snapshot.data()!;
          for (int i = 0; i < _sections.length; i++) {
            final section = _sections[i];
            if (data[section] != null) {
              final firestoreItem =
                  (data[section] * basicsData[section].length).toInt() - 1;
              if (firestoreItem > _currentItemIndex) {
                if (mounted) {
                  setState(() {
                    _currentSectionIndex = i;
                    _currentItemIndex = firestoreItem;
                  });
                }
              }
            }
          }
        }
      } catch (e) {
        print("Error loading Firestore progress: $e");
      }
    }
  }

  Future<void> _speak(String text) async {
    await flutterTts.stop();
    await flutterTts.setLanguage("en-US");
    await flutterTts.setPitch(1.0);
    await flutterTts.speak(text);
  }

  void _goToNext() {
    final currentSection = _sections[_currentSectionIndex];
    final items = basicsData[currentSection];

    setState(() {
      if (_currentItemIndex < items.length - 1) {
        _currentItemIndex++;
      } else if (_currentSectionIndex < _sections.length - 1) {
        _currentSectionIndex++;
        _currentItemIndex = 0;
      } else {
        Navigator.pop(context);
      }
    });

    _updateProgress();
  }

  double _getFontSize(
    String english,
    String urdu,
    double maxSize,
    double minSize,
  ) {
    int maxLength = english.length > urdu.length ? english.length : urdu.length;
    if (maxLength <= 5) return maxSize;
    if (maxLength <= 12) return maxSize - 10;
    if (maxLength <= 20) return maxSize - 20;
    return minSize;
  }

  @override
  Widget build(BuildContext context) {
    String currentSection = _sections[_currentSectionIndex];
    List<dynamic> items = basicsData[currentSection];
    final item = items[_currentItemIndex];

    String englishText = "";
    String urduText = "";

    if (currentSection == "alphabet") {
      englishText = item["letter"];
      urduText = "${item["urdu"]} • ${item["pronunciation"]}";
    } else if (currentSection == "numbers") {
      englishText = item["number"];
      urduText = "${item["english"]} • ${item["urdu"]}";
    } else {
      englishText = item["english"];
      urduText = item["urdu"];
    }

    double baseFontSize = _getFontSize(englishText, urduText, 70, 30);
    double englishFontSize = baseFontSize;
    double urduFontSize = baseFontSize * 0.5;

    double sectionProgress = (_currentItemIndex + 1) / items.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: Text(
          "Basics - ${currentSection[0].toUpperCase()}${currentSection.substring(1)}",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color.fromARGB(255, 250, 251, 252),
          ),
        ),
        backgroundColor: const Color(0xFF6D28D9),
        elevation: 2,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 55,
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _sections.length,
                itemBuilder: (context, index) {
                  bool isSelected = index == _currentSectionIndex;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _currentSectionIndex = index;
                        _currentItemIndex = 0;
                      });
                      _updateProgress();
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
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
                              : Colors.grey.shade400,
                          width: 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.15),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ]
                            : [],
                      ),
                      child: Center(
                        child: Text(
                          _sections[index][0].toUpperCase() +
                              _sections[index].substring(1),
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
                      value: sectionProgress,
                      backgroundColor: Colors.grey.shade300,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF3B82F6),
                      ),
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Progress: ${_currentItemIndex + 1} / ${items.length}",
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
                    margin: const EdgeInsets.all(26),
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
                                color: Colors.white70,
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
          _currentSectionIndex == _sections.length - 1 &&
                  _currentItemIndex == items.length - 1
              ? "🎉 Finish Basics"
              : "Next →",
          style: const TextStyle(fontSize: 18, color: Colors.white),
        ),
      ),
    );
  }
}
