import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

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
            "Privacy Policy",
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
          child: Scrollbar(
            thumbVisibility: true,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Text(
                    "Your Privacy Matters",
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "We at LingoX are committed to protecting your personal information. "
                    "This Privacy Policy explains how we collect, use, and safeguard your data "
                    "when you use our app.",
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: Colors.grey[800],
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),

                  _buildSection(
                    title: "1. Information We Collect",
                    content:
                        "We collect information you provide directly to us, such as account details, "
                        "and information automatically collected through app usage, including "
                        "device data and app activity.",
                  ),
                  const SizedBox(height: 16),
                  _buildSection(
                    title: "2. Use of Information",
                    content:
                        "Your data is used to improve app functionality, personalize your experience, "
                        "send important updates, and provide customer support.",
                  ),
                  const SizedBox(height: 16),
                  _buildSection(
                    title: "3. Data Sharing",
                    content:
                        "We do not sell or rent your personal information. We may share data with "
                        "trusted partners to provide app services, comply with legal obligations, "
                        "or protect our rights.",
                  ),
                  const SizedBox(height: 16),
                  _buildSection(
                    title: "4. Data Security",
                    content:
                        "We implement industry-standard measures to protect your data. However, "
                        "no method of electronic storage is 100% secure.",
                  ),
                  const SizedBox(height: 16),
                  _buildSection(
                    title: "5. User Rights",
                    content:
                        "You have the right to access, correct, or delete your personal data. "
                        "You may also withdraw consent for certain uses at any time.",
                  ),
                  const SizedBox(height: 16),
                  _buildSection(
                    title: "6. Third-Party Services",
                    content:
                        "Our app may contain links to third-party services. We are not responsible "
                        "for their privacy practices.",
                  ),
                  const SizedBox(height: 16),
                  _buildSection(
                    title: "7. Policy Updates",
                    content:
                        "We may update this Privacy Policy periodically. Continued use of the app "
                        "indicates your acceptance of any changes.",
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: Text(
                      "Thank you for trusting LingoX with your privacy.",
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
