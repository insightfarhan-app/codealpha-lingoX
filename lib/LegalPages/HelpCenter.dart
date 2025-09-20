import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HelpCenterPage extends StatefulWidget {
  const HelpCenterPage({super.key});

  @override
  State<HelpCenterPage> createState() => _HelpCenterPageState();
}

class _HelpCenterPageState extends State<HelpCenterPage> {
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, String>> faqs = [
    {
      "question": "How do I reset my password?",
      "answer":
          "Go to Profile -> Settings -> Change Password. Follow the instructions to reset your password.",
    },
    {
      "question": "How can I track my learning progress?",
      "answer":
          "Your progress is automatically tracked. Check your profile page to see your streaks and completed lessons.",
    },
    {
      "question": "How do I contact support?",
      "answer":
          "You can contact our support team via the Help Center or email farhanappdev@gmail.com.",
    },
    {
      "question": "Can I use LingoX offline?",
      "answer":
          "Some features are available offline, but to access new lessons and sync your progress, an internet connection is required.",
    },
    {
      "question": "What is a streak?",
      "answer":
          "A streak counts the number of consecutive days you use the app. Keep learning daily to maintain your streak.",
    },
    {
      "question": "What happens if I miss a day?",
      "answer":
          "If you miss a day, your streak will be broken. Don’t worry, you can start a new streak the next day.",
    },
    {
      "question": "How do flashcards work?",
      "answer":
          "Flashcards help you memorize words and phrases. Tap each card to reveal the translation and practice daily.",
    },
    {
      "question": "How can I improve my streak?",
      "answer":
          "Use the app daily and complete at least one lesson each day to keep your streak alive.",
    },

    {
      "question": "Does LingoX support multiple languages?",
      "answer": "No, for now LingoX only support English",
    },

    {
      "question": "Can I sync my progress across devices?",
      "answer":
          "Yes, make sure you are signed in with the same account on all devices to automatically sync progress.",
    },
    {
      "question": "Are there quizzes?",
      "answer":
          "Yes, each lesson ends with a quiz to test your knowledge and reinforce learning.",
    },

    {
      "question": "Does LingoX track my privacy?",
      "answer":
          "Absolutely. We only collect necessary data to improve your experience. Check Privacy Policy for details.",
    },
    {
      "question": "Can I use LingoX on tablets?",
      "answer": "Yes, the app is optimized for both phones and tablets.",
    },

    {
      "question": "What if my streak is incorrect?",
      "answer":
          "Check that your device's date and time are correct. Contact support if the issue persists.",
    },
  ];

  List<Map<String, String>> _filteredFaqs = [];

  @override
  void initState() {
    super.initState();
    _filteredFaqs = faqs;
  }

  void _searchFaqs(String query) {
    final results = faqs.where((faq) {
      final question = faq['question']!.toLowerCase();
      final answer = faq['answer']!.toLowerCase();
      final searchQuery = query.toLowerCase();
      return question.contains(searchQuery) || answer.contains(searchQuery);
    }).toList();

    setState(() {
      _filteredFaqs = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 2,
        centerTitle: true,
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFF6D28D9), Color(0xFF3B82F6)],
          ).createShader(bounds),
          child: Text(
            "Help Center",
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                onChanged: _searchFaqs,
                decoration: InputDecoration(
                  hintText: "Search help topics...",
                  hintStyle: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFF6D28D9),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 16,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Expanded(
                child: _filteredFaqs.isEmpty
                    ? Center(
                        child: Text(
                          "No results found.",
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: Colors.grey[700],
                          ),
                        ),
                      )
                    : ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        itemCount: _filteredFaqs.length,
                        itemBuilder: (context, index) {
                          final faq = _filteredFaqs[index];
                          return _buildFaqCard(
                            faq['question']!,
                            faq['answer']!,
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFaqCard(String question, String answer) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      shadowColor: Colors.grey.withOpacity(0.3),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ExpansionTile(
        iconColor: const Color(0xFF6D28D9),
        collapsedIconColor: const Color(0xFF6D28D9),
        title: Text(
          question,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1F2937),
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Text(
              answer,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.grey[800],
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
