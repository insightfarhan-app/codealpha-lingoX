import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:lingo_x/BottomBar/learn_page.dart';
import 'package:lingo_x/BottomBar/profile_page.dart';
import 'package:lingo_x/BottomBar/quiz_start.dart';
import 'package:lingo_x/Data/basic_data.dart';
import 'package:lingo_x/Data/phrases_data.dart';
import 'package:lingo_x/HomePage/basic_page.dart';
import 'package:lingo_x/HomePage/flashcard_page.dart';
import 'package:lingo_x/HomePage/grammer_page.dart';
import 'package:lingo_x/HomePage/phrases_page.dart';
import 'package:lingo_x/HomePage/practice_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, dynamic> englishData = {};
  bool isLoading = true;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    loadEnglishData();
  }

  Future<void> loadEnglishData() async {
    try {
      final String response = await rootBundle.loadString(
        'assets/englishlibrary.json',
      );
      final data = json.decode(response);

      setState(() {
        englishData = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print("Error loading English data: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: _selectedIndex == 0
          ? AppBar(
              centerTitle: false,
              backgroundColor: Colors.white,
              elevation: 2,
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [Color(0xFF6D28D9), Color(0xFF3B82F6)],
                    ).createShader(bounds),
                    child: Text(
                      "LingoX",
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                StreamBuilder<DocumentSnapshot>(
                  stream: FirebaseAuth.instance.currentUser != null
                      ? FirebaseFirestore.instance
                            .collection('users')
                            .doc(FirebaseAuth.instance.currentUser!.uid)
                            .collection('progress')
                            .doc('streak')
                            .snapshots()
                      : const Stream.empty(),
                  builder: (context, snapshot) {
                    int streakCount = 0;
                    String lastDateStr = "";

                    if (snapshot.hasData && snapshot.data!.exists) {
                      final data =
                          snapshot.data!.data() as Map<String, dynamic>;
                      streakCount = data['streak'] ?? 0;
                      lastDateStr = data['lastDate'] ?? "";
                    }

                    return Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.local_fire_department,
                            color: Colors.orange,
                          ),
                          tooltip: "Keep your streak going!",
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text("Keep it up! 🔥"),
                                content: Text(
                                  "You have opened this app for $streakCount consecutive day(s). Keep learning and exploring!",
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text("Thanks!"),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 12.0),
                          child: Text(
                            streakCount.toString(),
                            style: GoogleFonts.montserrat(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            )
          : null,
      body: _getPage(_selectedIndex),
      bottomNavigationBar: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        child: BottomNavigationBar(
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF6D28D9),
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          elevation: 8,
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
            BottomNavigationBarItem(icon: Icon(Icons.book), label: "Learn"),
            BottomNavigationBarItem(icon: Icon(Icons.quiz), label: "Quiz"),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
          ],
        ),
      ),
    );
  }

  Widget _getPage(int index) {
    switch (index) {
      case 0:
        return _homeContent();
      case 1:
        return const LearnPage();
      case 2:
        return const QuizStartPage();
      case 3:
        return const ProfilePage();
      default:
        return _homeContent();
    }
  }

  Widget _homeContent() {
    final user = FirebaseAuth.instance.currentUser;
    final dailyRef = user != null
        ? FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .collection('progress')
              .doc('daily')
        : null;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            child: Text(
              "Your daily journey to fluency starts here 🚀",
              style: GoogleFonts.montserrat(
                color: Colors.black87,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  if (dailyRef != null)
                    StreamBuilder<DocumentSnapshot>(
                      stream: dailyRef.snapshots(),
                      builder: (context, snapshot) {
                        double progress = 0;
                        if (snapshot.hasData && snapshot.data!.exists) {
                          final data =
                              snapshot.data!.data() as Map<String, dynamic>;
                          progress = (data['progress'] ?? 0.0).toDouble();
                        }
                        return _glassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Daily Progress",
                                style: GoogleFonts.montserrat(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1F2937),
                                ),
                              ),
                              const SizedBox(height: 14),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 10,
                                  backgroundColor: Colors.grey.shade300,
                                  valueColor: const AlwaysStoppedAnimation(
                                    Color(0xFF6D28D9),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "${(progress * 100).toInt()}% completed",
                                style: GoogleFonts.montserrat(
                                  color: Colors.black54,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  const SizedBox(height: 10),

                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 4,
                    ),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const FlashcardsPage(),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 16,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: Colors.purple.shade200,
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.style,
                              color: const Color(0xFF6D28D9),
                              size: 20,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              "Flashcards",
                              style: GoogleFonts.montserrat(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF6D28D9),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),

                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    children: [
                      _categoryCard(context, "Basics", Icons.school),
                      _categoryCard(context, "Phrases", Icons.chat),
                      _categoryCard(context, "Grammar", Icons.translate),
                      _categoryCard(context, "Practice", Icons.flash_on),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glassCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.9),
            Colors.white.withOpacity(0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _categoryCard(BuildContext context, String title, IconData icon) {
    final user = FirebaseAuth.instance.currentUser;

    Stream<double> progressStream() {
      if (user == null) return Stream.value(0.0);

      if (title == "Basics") {
        return FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('progress')
            .doc('basics')
            .snapshots()
            .map((snapshot) {
              if (!snapshot.exists) return 0.0;
              final data = snapshot.data()!;
              double completed = 0;
              double totalItems = 0;

              basicsData.forEach((section, items) {
                final itemList = items as List;
                final sectionProgress = (data[section] ?? 0.0).toDouble();
                completed += sectionProgress * itemList.length;
                totalItems += itemList.length;
              });

              return totalItems > 0
                  ? (completed / totalItems).clamp(0.0, 1.0)
                  : 0.0;
            });
      } else if (title == "Phrases") {
        return FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('progress')
            .doc('phrases')
            .snapshots()
            .map((snapshot) {
              if (!snapshot.exists) return 0.0;
              final data = snapshot.data()!;
              double completed = 0;
              double totalItems = 0;

              phrasesData.forEach((level, items) {
                final itemList = items as List;
                final levelProgress = (data[level] ?? 0.0).toDouble();
                completed += levelProgress * itemList.length;
                totalItems += itemList.length;
              });

              return totalItems > 0
                  ? (completed / totalItems).clamp(0.0, 1.0)
                  : 0.0;
            });
      } else {
        return Stream.value(0.0);
      }
    }

    return StreamBuilder<double>(
      stream: progressStream(),
      initialData: 0.0,
      builder: (context, snapshot) {
        final progress = snapshot.data ?? 0.0;

        return GestureDetector(
          onTap: () {
            if (title == "Basics") {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BasicsPage(basicsData: basicsData),
                ),
              );
            } else if (title == "Phrases") {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PhrasesPage(phrasesData: phrasesData),
                ),
              );
            } else if (title == "Grammar") {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const GrammarPage(phrasesData: {}),
                ),
              );
            } else if (title == "Practice") {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PracticePage()),
              );
            }
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6D28D9), Color(0xFF3B82F6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 10,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: Colors.white, size: 38),
                    const SizedBox(height: 10),
                    Text(
                      title,
                      style: GoogleFonts.montserrat(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                if (title == "Basics" || title == "Phrases")
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 12,
                        color: const Color.fromARGB(255, 47, 255, 0),
                        backgroundColor: Colors.white24,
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
}
