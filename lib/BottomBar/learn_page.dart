import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'learnpage_data.dart';

class LearnPage extends StatefulWidget {
  const LearnPage({super.key});

  @override
  State<LearnPage> createState() => _LearnPageState();
}

class _LearnPageState extends State<LearnPage> {
  int _selectedCategoryIndex = 0;
  int _selectedLessonIndex = 0;

  @override
  Widget build(BuildContext context) {
    String selectedCategory = LearnPageData.categories[_selectedCategoryIndex];
    List lessons = LearnPageData.lessons[selectedCategory] ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6D28D9),
        title: Text(
          "Learn English",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        elevation: 4,
      ),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF6D28D9)),
              child: Center(
                child: Text(
                  "Choose Category",
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            ...List.generate(LearnPageData.categories.length, (index) {
              final isSelected = _selectedCategoryIndex == index;
              return ListTile(
                leading: Icon(
                  Icons.bookmark,
                  color: isSelected
                      ? const Color(0xFF6D28D9)
                      : Colors.grey.shade400,
                ),
                title: Text(
                  LearnPageData.categories[index],
                  style: GoogleFonts.poppins(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected
                        ? const Color.fromARGB(255, 107, 42, 212)
                        : const Color.fromARGB(255, 252, 251, 251),
                  ),
                ),
                onTap: () {
                  setState(() {
                    _selectedCategoryIndex = index;
                    _selectedLessonIndex = 0;
                  });
                  Navigator.pop(context);
                },
              );
            }),
          ],
        ),
      ),

      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category Title
            Container(
              padding: const EdgeInsets.all(12),
              child: Text(
                selectedCategory,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1F2937),
                ),
              ),
            ),

            // Horizontal Lessons
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: lessons.length,
                itemBuilder: (context, index) {
                  final isActive = _selectedLessonIndex == index;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedLessonIndex = index;
                      });
                    },
                    child: Container(
                      width: 140,
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isActive
                            ? const Color(0xFF3B82F6)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            lessons[index]["title"],
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              color: isActive
                                  ? Colors.white
                                  : const Color(0xFF1F2937),
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Lesson Details (Scrollable)
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  child: _buildLessonDetail(
                    selectedCategory,
                    lessons,
                    _selectedLessonIndex,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Lesson Details Builder
  Widget _buildLessonDetail(
    String category,
    List lessons,
    int selectedLessonIndex,
  ) {
    if (lessons.isEmpty) {
      return const Center(child: Text("No lessons available."));
    }

    final lesson = lessons[selectedLessonIndex];

    switch (category) {
      case "Vocabulary":
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Words", style: _sectionTitle()),
            const SizedBox(height: 10),
            ...lesson["words"].map<Widget>((word) {
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 2,
                child: ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  leading: const Icon(
                    Icons.check_circle,
                    color: Color(0xFF6D28D9),
                  ),
                  title: Text(
                    "${word["en"]} - ${word["ur"]}",
                    style: GoogleFonts.poppins(color: const Color(0xFF1F2937)),
                  ),
                  subtitle: Text(
                    "[${word["pronunciation"]}]",
                    style: GoogleFonts.inter(color: Colors.grey.shade600),
                  ),
                ),
              );
            }).toList(),

            const SizedBox(height: 16),

            // 🔹 Closing Note
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                "📌 These are only a few example words. There are a lot more! Try learning more by yourself to improve your English vocabulary.",
                style: GoogleFonts.poppins(
                  color: Colors.grey.shade700,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        );

      case "Pronunciation":
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Tips", style: _sectionTitle()),
            const SizedBox(height: 8),
            ...lesson["tips"].map<Widget>((tip) {
              return ListTile(
                dense: true,
                leading: const Icon(
                  Icons.record_voice_over,
                  color: Color(0xFFF59E0B),
                ),
                title: Text(
                  tip,
                  style: GoogleFonts.poppins(color: const Color(0xFF1F2937)),
                ),
              );
            }).toList(),

            // 🔹 Add encouragement note
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb, color: Color(0xFF6D28D9)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "💡 Work on these sounds daily. The more you practice, the easier it becomes to speak English clearly and confidently!",
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: const Color(0xFF374151),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );

      case "Exercises":
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Questions", style: _sectionTitle()),
            const SizedBox(height: 8),
            ...lesson["questions"].map<Widget>((q) {
              return ListTile(
                dense: true,
                leading: const Icon(
                  Icons.quiz_outlined,
                  color: Color(0xFF3B82F6),
                ),
                title: Text(
                  q["q"],
                  style: GoogleFonts.poppins(color: const Color(0xFF1F2937)),
                ),
                subtitle: Text(
                  "Answer: ${q["a"]}",
                  style: GoogleFonts.inter(color: Colors.grey.shade600),
                ),
              );
            }).toList(),

            // 🔹 Add a friendly reminder
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb, color: Color(0xFFF59E0B)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "💡 These are just examples of how you can practice.\nTry creating more sentences and exercises by yourself to improve faster!",
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: const Color(0xFF374151),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );

      case "Stories":
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lesson["title"], style: _sectionTitle()),
            const SizedBox(height: 12),
            Text(
              lesson["text"],
              style: GoogleFonts.inter(
                fontSize: 16,
                color: const Color(0xFF1F2937),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "💡 Note: This is just an example story. Try to read more English stories and practice daily to improve faster.",
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.grey.shade700,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        );

      case "Tips":
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lesson["title"], style: _sectionTitle()),
            const SizedBox(height: 12),
            Text(
              lesson["text"],
              style: GoogleFonts.inter(
                fontSize: 16,
                color: const Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "💡 Note: These are example tips. Keep practicing English speaking and listening regularly for better results.",
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.grey.shade700,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        );

      default:
        return const Center(child: Text("Content not available."));
    }
  }

  TextStyle _sectionTitle() {
    return GoogleFonts.poppins(
      fontSize: 18,
      fontWeight: FontWeight.bold,
      color: const Color(0xFF6D28D9),
    );
  }
}
