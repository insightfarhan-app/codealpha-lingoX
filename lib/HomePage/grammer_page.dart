import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class GrammarPage extends StatefulWidget {
  const GrammarPage({
    super.key,
    required Map<String, List<Map<String, String>>> phrasesData,
  });

  @override
  State<GrammarPage> createState() => _GrammarPageState();
}

class _GrammarPageState extends State<GrammarPage> {
  List<dynamic> grammarLessons = [];

  @override
  void initState() {
    super.initState();
    loadGrammarData();
  }

  Future<void> loadGrammarData() async {
    final String response = await rootBundle.loadString(
      "assets/library/english_library.json",
    );
    final data = json.decode(response);
    setState(() {
      grammarLessons = data["categories"]["grammar"];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6D28D9),
        elevation: 4,
        title: Text(
          "Grammar",
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: const Color(0xFFF3F4F6),
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: grammarLessons.isEmpty
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF3B82F6)),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: grammarLessons.length,
                itemBuilder: (context, index) {
                  final lesson = grammarLessons[index];
                  final String topic = lesson["topic"] ?? "Untitled";

                  return _grammarCard(topic, lesson);
                },
              ),
      ),
    );
  }

  Widget _grammarCard(String title, Map lesson) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => GrammarDetailPage(lesson: lesson)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            colors: [Color(0xFF6D28D9), Color(0xFF3B82F6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 6,
              offset: const Offset(2, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.menu_book_rounded, color: Color(0xFFF59E0B)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.montserrat(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFF3F4F6),
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: Colors.white70,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}

class GrammarDetailPage extends StatelessWidget {
  final Map lesson;

  const GrammarDetailPage({super.key, required this.lesson});

  @override
  Widget build(BuildContext context) {
    final String topic = lesson["topic"] ?? "Grammar Lesson";

    final String explanationEn =
        lesson["explanation_en"] ?? "No English explanation available.";
    final String explanationUr =
        lesson["explanation_ur"] ?? "کوئی وضاحت دستیاب نہیں۔";

    final String structureEn =
        lesson["structure_en"] ?? "No English structure available.";
    final String structureUr =
        lesson["structure_ur"] ?? "کوئی ڈھانچہ دستیاب نہیں۔";

    final List examples = lesson["examples"] ?? [];
    final Map? content = lesson["content"];

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6D28D9),
        elevation: 4,
        title: Text(
          topic,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: const Color(0xFFF3F4F6),
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionCard(
            "Explanation",
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "English: $explanationEn",
                  style: GoogleFonts.montserrat(
                    fontSize: 14,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "اردو: $explanationUr",
                  textDirection: TextDirection.rtl,
                  style: GoogleFonts.notoNastaliqUrdu(
                    fontSize: 16,
                    color: const Color(0xFF1F2937),
                  ),
                ),
              ],
            ),
          ),
          _sectionCard(
            "Structure",
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "English: $structureEn",
                  style: GoogleFonts.montserrat(
                    fontSize: 14,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "اردو: $structureUr",
                  textDirection: TextDirection.rtl,
                  style: GoogleFonts.notoNastaliqUrdu(
                    fontSize: 16,
                    color: const Color(0xFF1F2937),
                  ),
                ),
              ],
            ),
          ),
          if (content != null)
            _sectionCard(
              "Details",
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: content.entries
                    .map(
                      (entry) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          "${entry.key} → ${entry.value}",
                          style: GoogleFonts.montserrat(
                            color: const Color(0xFF1F2937),
                            fontSize: 14,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          if (examples.isNotEmpty)
            _sectionCard(
              "Examples",
              child: Column(
                children: examples
                    .map<Widget>(
                      (ex) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF3B82F6), Color(0xFF6D28D9)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ex["english"] ?? "",
                              style: GoogleFonts.montserrat(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              ex["urdu"] ?? "",
                              textDirection: TextDirection.rtl,
                              style: GoogleFonts.notoNastaliqUrdu(
                                fontSize: 16,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _sectionCard(String title, {Widget? child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF6D28D9), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(2, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF6D28D9),
            ),
          ),
          const SizedBox(height: 12),
          if (child != null) child,
        ],
      ),
    );
  }
}
