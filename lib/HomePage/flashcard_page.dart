import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FlashcardsPage extends StatefulWidget {
  const FlashcardsPage({super.key});

  @override
  State<FlashcardsPage> createState() => _FlashcardsPageState();
}

class _FlashcardsPageState extends State<FlashcardsPage>
    with SingleTickerProviderStateMixin {
  List<dynamic> flashcards = [];
  int currentIndex = 0;
  final FlutterTts flutterTts = FlutterTts();
  bool isSpeaking = false;

  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    loadFlashcards();
    initTTS();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  Future<void> loadFlashcards() async {
    final String response = await rootBundle.loadString(
      "assets/library/english_library.json",
    );
    final data = json.decode(response);

    final prefs = await SharedPreferences.getInstance();
    int savedIndex = prefs.getInt("flashcard_index") ?? 0;

    setState(() {
      flashcards = data["categories"]["vocabulary"];
      currentIndex = savedIndex.clamp(0, flashcards.length - 1);
    });
  }

  Future<void> initTTS() async {
    await flutterTts.setLanguage("en-US");
    await flutterTts.setSpeechRate(0.4);
    await flutterTts.setPitch(1.0);

    flutterTts.setStartHandler(() {
      setState(() => isSpeaking = true);
    });

    flutterTts.setCompletionHandler(() {
      setState(() => isSpeaking = false);
    });

    flutterTts.setErrorHandler((msg) {
      setState(() => isSpeaking = false);
    });
  }

  Future<void> speakWord(String text) async {
    if (text.isEmpty) return;
    try {
      await flutterTts.stop();
      await flutterTts.speak(text);
    } catch (e) {
      debugPrint("TTS Error: $e");
    }
  }

  Future<void> saveIndex() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt("flashcard_index", currentIndex);
  }

  void nextCard() {
    setState(() {
      currentIndex = (currentIndex + 1) % flashcards.length;
    });
    saveIndex();
  }

  void previousCard() {
    setState(() {
      currentIndex = (currentIndex - 1 + flashcards.length) % flashcards.length;
    });
    saveIndex();
  }

  @override
  void dispose() {
    flutterTts.stop();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6D28D9),
        title: Text(
          "Flashcards: Vocabulary",
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: flashcards.isEmpty
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF3B82F6)),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Center(
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.85,
                      height: 300,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF6D28D9),
                            Color(0xFF3B82F6),
                          ], // Deep Purple + Indigo
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF6D28D9).withOpacity(0.3),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            flashcards[currentIndex]["word"],
                            style: GoogleFonts.poppins(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            flashcards[currentIndex]["translation"],
                            style: GoogleFonts.montserrat(
                              fontSize: 22,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "[ ${flashcards[currentIndex]["pronunciation"]} ]",
                            style: GoogleFonts.montserrat(
                              fontSize: 16,
                              fontStyle: FontStyle.italic,
                              color: Colors.white60,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: previousCard,
                        icon: const Icon(Icons.arrow_back_ios),
                        color: const Color(0xFF1F2937),
                        iconSize: 28,
                      ),
                      const SizedBox(width: 20),

                      GestureDetector(
                        onTap: () =>
                            speakWord(flashcards[currentIndex]["word"]),
                        child: AnimatedBuilder(
                          animation: _animationController,
                          builder: (context, child) {
                            return Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFF59E0B),
                                    Color(0xFF3B82F6),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: isSpeaking
                                    ? [
                                        BoxShadow(
                                          color: const Color(
                                            0xFFF59E0B,
                                          ).withOpacity(0.6),
                                          blurRadius:
                                              20 * _animationController.value,
                                          spreadRadius:
                                              5 * _animationController.value,
                                        ),
                                      ]
                                    : [],
                              ),
                              child: Icon(
                                Icons.volume_up,
                                color: Colors.white,
                                size: isSpeaking ? 36 : 30,
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(width: 20),
                      IconButton(
                        onPressed: nextCard,
                        icon: const Icon(Icons.arrow_forward_ios),
                        color: const Color(0xFF1F2937),
                        iconSize: 28,
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Text(
                    "${currentIndex + 1} / ${flashcards.length}",
                    style: GoogleFonts.montserrat(
                      color: const Color(0xFF1F2937),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
