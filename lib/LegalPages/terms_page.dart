import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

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
            "Terms & Conditions",
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Scrollbar(
            thumbVisibility: true,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Text(
                    "Welcome to LingoX!",
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Please read these Terms & Conditions carefully before using our app. "
                    "By accessing or using LingoX, you agree to be bound by these terms.",
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: Colors.grey[800],
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),

                  _buildSection(
                    title: "1. Use of App",
                    content:
                        "You agree to use LingoX only for lawful purposes and in a way that does not "
                        "infringe the rights of others. You must not use the app to transmit harmful "
                        "or offensive content.",
                  ),
                  const SizedBox(height: 16),
                  _buildSection(
                    title: "2. User Accounts",
                    content:
                        "To access certain features, you may need to create an account. You are "
                        "responsible for maintaining the confidentiality of your account information "
                        "and for all activity that occurs under your account.",
                  ),
                  const SizedBox(height: 16),
                  _buildSection(
                    title: "3. Privacy",
                    content:
                        "Your privacy is important to us. Please refer to our Privacy Policy for "
                        "information on how we collect, use, and protect your data.",
                  ),
                  const SizedBox(height: 16),
                  _buildSection(
                    title: "4. Intellectual Property",
                    content:
                        "All content in LingoX, including text, graphics, logos, and images, "
                        "are the property of LingoX or its licensors. You may not reproduce or "
                        "distribute content without permission.",
                  ),
                  const SizedBox(height: 16),
                  _buildSection(
                    title: "5. Termination",
                    content:
                        "We may suspend or terminate your access to the app at any time without notice "
                        "if you violate these terms.",
                  ),
                  const SizedBox(height: 16),
                  _buildSection(
                    title: "6. Changes to Terms",
                    content:
                        "We may update these Terms & Conditions from time to time. Continued use of the "
                        "app indicates your acceptance of the updated terms.",
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: Text(
                      "Thank you for using LingoX! Keep learning and exploring.",
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF6D28D9),
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required String content}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      shadowColor: Colors.grey.withOpacity(0.3),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              content,
              style: GoogleFonts.inter(
                fontSize: 15,
                color: Colors.grey[800],
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
