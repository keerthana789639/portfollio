// ------------------------------ PART 1 ------------------------------
// FULLY FIXED main.dart — PART 1 (Imports, main(), helpers)

import 'dart:async';
import 'dart:html' as html; // For Flutter Web URL opening
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

// Use uploaded resume path (developer-guided)
const String resumeUrl =
    'https://drive.google.com/file/d/1zAeHzPkHVNdYyiada8tCQoSm4WEsWF06/view?usp=drivesdk';

void main() {
  runApp(const PortfolioApp());
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Keerthana | Portfolio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        textTheme: const TextTheme(bodyMedium: TextStyle(fontFamily: 'Roboto')),
      ),
      home: const PortfolioHome(),
    );
  }
}

// -------------------------- FADE-IN ANIMATION --------------------------
// No 'delay:' errors — this works on all Flutter versions

Widget fadeInSection({required Widget child, int delayMs = 0}) {
  return FutureBuilder(
    future: Future.delayed(Duration(milliseconds: delayMs)),
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const SizedBox.shrink();
      }

      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOut,
        builder: (context, value, widget) {
          return Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, (1 - value) * 20), // slide-up effect
              child: widget,
            ),
          );
        },
        child: child,
      );
    },
  );
}

// ------------------------- PORTFOLIO HOME PAGE -------------------------

class PortfolioHome extends StatefulWidget {
  const PortfolioHome({super.key});

  @override
  State<PortfolioHome> createState() => _PortfolioHomeState();
}

class _PortfolioHomeState extends State<PortfolioHome> {
  final ScrollController _scrollController = ScrollController();

  // Section keys for scroll-to-section
  final _homeKey = GlobalKey();
  final _aboutKey = GlobalKey();
  final _experienceKey = GlobalKey();
  final _skillsKey = GlobalKey();
  final _projectsKey = GlobalKey();
  final _contactKey = GlobalKey();

  // Smooth scroll
  Future<void> _scrollTo(GlobalKey key) async {
    final ctx = key.currentContext;
    if (ctx == null) return;

    await Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeInOut,
    );
  }

  // Snackbar helper
  void _showSnack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // Open a URL (web version uses html.window)
  void _openUrl(String url) {
    if (kIsWeb) {
      html.window.open(url, '_blank');
    } else {
      _showSnack("Would open URL: $url (add url_launcher for mobile).");
    }
  }

  // Open resume
  void _openResume() => _openUrl(
    'https://drive.google.com/file/d/1zAeHzPkHVNdYyiada8tCQoSm4WEsWF06/view?usp=drivesdk',
  );

  // Send email
  // void _sendEmail() {
  //   final uri = Uri(
  //     scheme: 'mailto',
  //     path: 'keerthana90802@gmail.com',
  //     queryParameters: {'subject': 'Opportunity / Collaboration'},
  //   );
  //   _openUrl(uri.toString());
  // }
  void _sendEmail() async {
    final emailUri = Uri(
      scheme: 'mailto',
      path: 'keerthana90802@gmail.com',
      queryParameters: {'subject': 'Opportunity / Collaboration'},
    );

    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      debugPrint("Could not open email app");
    }
  }

  // Copy email to clipboard
  Future<void> _copyEmail() async {
    await Clipboard.setData(
      const ClipboardData(text: 'keerthana90802@gmail.com'),
    );
    _showSnack("Email copied");
  }

  // GitHub & LinkedIn placeholders
  void _openGitHub() => _openUrl("https://github.com/keerthana789639");
  // void _openLinkedIn() => _openUrl("www.linkedin.com/in/keerthana-s-33a7ab212");
  void _openLinkedIn() =>
      _openUrl("https://www.linkedin.com/in/keerthana-s-33a7ab212/");

  // Project modal
  void _showProjectDetail(Project p) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: const Color(0xFF0B1220),
        insetPadding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(p.role, style: const TextStyle(color: Colors.white60)),
              const SizedBox(height: 12),
              Text(
                p.description,
                style: const TextStyle(color: Colors.white70, height: 1.5),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: p.technologies
                    .map(
                      (t) => Chip(
                        label: Text(
                          t,
                          style: const TextStyle(color: Colors.white),
                        ),
                        backgroundColor: Colors.white10,
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 18),
              Align(
                alignment: Alignment.bottomRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Close"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------ END OF PART 1 ------------------------------
  // ------------------------------ PART 2 ------------------------------
  // NAVBAR + PAGE STRUCTURE + HERO SECTION WRAPPER
  // (continue inside _PortfolioHomeState build method)

  @override
  Widget build(BuildContext context) {
    // Define the project list
    final projects = [
      Project(
        title: 'Shoppie E-Commerce App',
        role: 'Flutter Developer',
        description:
            'Fully responsive e-commerce app with modular architecture, REST API integration, cart system and offline storage.',
        technologies: ['Flutter', 'REST API', 'Provider', 'SQFlite'],
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ---------------------- NAVBAR ----------------------
                  Row(
                    children: [
                      // Logo circle
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          // gradient: LinearGradient(
                          //   colors: [Color(0xFF22D3EE), Color(0xFFA855F7)],
                          // ),
                          image: DecorationImage(
                            image: NetworkImage(
                              "https://media.licdn.com/dms/image/v2/D5635AQHZK9Nj7oSc5A/profile-framedphoto-shrink_400_400/B56ZoFUU78HIAc-/0/1761025806287?e=1765191600&v=beta&t=pkU046EH2zIIt8lQQVePQGNK6SMzLL8Npp1-qkfpl40",
                            ),
                          ),
                        ),

                        // child: const Icon(
                        //   Icons.flutter_dash,
                        //   color: Colors.white,
                        //   size: 22,
                        // ),
                      ),
                      const SizedBox(width: 12),

                      const Text(
                        'Keerthana S',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),

                      const Spacer(),

                      TextButton(
                        onPressed: () => _scrollTo(_aboutKey),
                        child: const Text(
                          'About',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                      TextButton(
                        onPressed: () => _scrollTo(_experienceKey),
                        child: const Text(
                          'Experience',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                      TextButton(
                        onPressed: () => _scrollTo(_skillsKey),
                        child: const Text(
                          'Skills',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                      TextButton(
                        onPressed: () => _scrollTo(_projectsKey),
                        child: const Text(
                          'Projects',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                      TextButton(
                        onPressed: () => _scrollTo(_contactKey),
                        child: const Text(
                          'Contact',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                      const SizedBox(width: 10),

                      ElevatedButton(
                        onPressed: _openResume,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF38BDF8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        child: const Text(
                          'Resume',
                          style: TextStyle(color: Colors.black),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // ---------------------- HERO SECTION ----------------------
                  Container(
                    key: _homeKey,
                    child: fadeInSection(
                      delayMs: 60,
                      child: Flex(
                        direction: MediaQuery.sizeOf(context).width < 900
                            ? Axis.vertical
                            : Axis.horizontal,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // LEFT — TEXT AREA
                          Expanded(
                            flex: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "👋 Hey, I'm",
                                  style: TextStyle(color: Colors.white70),
                                ),
                                const SizedBox(height: 6),

                                const Text(
                                  "Keerthana S",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                const Text(
                                  "Flutter Developer",
                                  style: TextStyle(
                                    color: Colors.white60,
                                    fontSize: 16,
                                  ),
                                ),

                                const SizedBox(height: 14),

                                const Text(
                                  "Enthusiastic and detail-oriented Flutter Developer with hands-on practice from internships "
                                  "and real-world style projects. I focus on creating clean UI, smooth flows and responsive layouts.",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    height: 1.6,
                                  ),
                                ),

                                const SizedBox(height: 18),

                                Wrap(
                                  spacing: 12,
                                  children: [
                                    ElevatedButton(
                                      onPressed: _sendEmail,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFF38BDF8,
                                        ),
                                      ),
                                      child: const Text(
                                        'Hire Me',
                                        style: TextStyle(color: Colors.black),
                                      ),
                                    ),
                                    OutlinedButton(
                                      onPressed: _openResume,
                                      style: OutlinedButton.styleFrom(
                                        side: const BorderSide(
                                          color: Colors.white24,
                                        ),
                                      ),
                                      child: const Text(
                                        'View Resume',
                                        style: TextStyle(color: Colors.white70),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 12),

                                Row(
                                  children: [
                                    Tooltip(
                                      message: "GitHub",
                                      decoration: BoxDecoration(
                                        color: Colors.black87,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      textStyle: const TextStyle(
                                        color: Colors.white,
                                      ),
                                      child: IconButton(
                                        onPressed: _openGitHub,
                                        icon: const Icon(
                                          Icons.code,
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ),
                                    Tooltip(
                                      message: "LinkedIn",
                                      decoration: BoxDecoration(
                                        color: Colors.black87,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      textStyle: const TextStyle(
                                        color: Colors.white,
                                      ),
                                      child: IconButton(
                                        onPressed: _openLinkedIn,
                                        icon: const Icon(
                                          Icons.work_outline,
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ),
                                    Tooltip(
                                      message: "Email",
                                      decoration: BoxDecoration(
                                        color: Colors.black87,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      textStyle: const TextStyle(
                                        color: Colors.white,
                                      ),
                                      child: IconButton(
                                        onPressed: _copyEmail,
                                        icon: const Icon(
                                          Icons.email_outlined,
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 20, height: 20),

                          // RIGHT — CARD
                          Expanded(
                            flex: 1,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: _GlassCard(
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    CircleAvatar(
                                      radius: 40,
                                      backgroundColor: Colors.white10,
                                      child: Icon(
                                        Icons.person_outline,
                                        color: Colors.white,
                                        size: 36,
                                      ),
                                    ),
                                    SizedBox(height: 12),
                                    Text(
                                      'Flutter Developer Intern',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'ALO Info Tech — Aug 2025 to Nov 2025',
                                      style: TextStyle(
                                        color: Colors.white60,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                  // ------------------------------ PART 3 ------------------------------
                  // ABOUT SECTION + EXPERIENCE SECTION
                  // Continue inside the build() → Column(children:[ ... ])

                  // ---------------------- ABOUT SECTION ----------------------
                  Container(
                    key: _aboutKey,
                    child: fadeInSection(
                      delayMs: 120,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          _SectionTitle('About'),
                          SizedBox(height: 12),

                          _GlassCard(
                            padding: EdgeInsets.all(20),
                            child: Text(
                              "I am an enthusiastic and detail-oriented Flutter Developer with a strong understanding of "
                              "Dart and cross-platform development. I enjoy turning ideas into clean UI, responsive layouts "
                              "and accessible user experiences.\n\n"
                              "During my internship at ALO Info Tech, I gained hands-on experience in Flutter development, "
                              "API integrations, and teamwork. I also have real-world professional experience in Payment "
                              "Automation at Guide House India, which strengthened my workflow discipline and problem-solving skills.",
                              style: TextStyle(
                                color: Colors.white70,
                                height: 1.6,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // ---------------------- EXPERIENCE SECTION ----------------------
                  Container(
                    key: _experienceKey,
                    child: fadeInSection(
                      delayMs: 180,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _SectionTitle('Experience'),
                          const SizedBox(height: 16),

                          // Internship Card
                          const _GlassCard(
                            padding: EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Flutter Developer Intern — ALO Info Tech, Nagercoil",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  "Aug 2025 – Nov 2025",
                                  style: TextStyle(
                                    color: Colors.white60,
                                    fontSize: 12,
                                  ),
                                ),
                                SizedBox(height: 10),
                                Text(
                                  "• Worked closely with the team to implement Flutter-based solutions.\n"
                                  "• Contributed to UI development, API integration and app functionality.\n"
                                  "• Participated in workshops and hands-on development sessions.\n"
                                  "• Improved understanding of scalable architecture and app structure.",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    height: 1.6,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Work Experience Card
                          const _GlassCard(
                            padding: EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Payment Automation — Guide House India Pvt Ltd",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  "3 Years",
                                  style: TextStyle(
                                    color: Colors.white60,
                                    fontSize: 12,
                                  ),
                                ),
                                SizedBox(height: 10),
                                Text(
                                  "• Automated and processed high-volume payment transactions.\n"
                                  "• Ensured accurate and efficient workflow operations.\n"
                                  "• Resolved payment discrepancies and maintained data integrity.\n"
                                  "• Collaborated with cross-functional teams to optimize system performance.\n"
                                  "• Consistently met productivity and accuracy targets.",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    height: 1.6,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // ---------------------- SKILLS SECTION ----------------------
                  fadeInSection(
                    delayMs: 200,
                    child: Container(
                      key: _skillsKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _SectionTitle("Skills"),
                          const SizedBox(height: 16),

                          LayoutBuilder(
                            builder: (context, constraints) {
                              final isMobile = constraints.maxWidth < 900;

                              return Flex(
                                direction: isMobile
                                    ? Axis.vertical
                                    : Axis.horizontal,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: _SkillCard(
                                      title: "Flutter Development",
                                      icon: Icons.phone_android,
                                      chips: [
                                        'Flutter',
                                        'Dart',
                                        'State Management (Provider)',
                                        'REST API',
                                        'JSON Handling',
                                        'Responsive UI',
                                        'Navigation & Routing',
                                        'SQfilte',
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    width: isMobile ? 0 : 16,
                                    height: isMobile ? 16 : 0,
                                  ),
                                  // Expanded(
                                  //   child: _SkillCard(
                                  //     title: "UI / UX",
                                  //     icon: Icons.design_services_outlined,
                                  //     chips: [
                                  //       'Figma (wireframing)',
                                  //       'UI/UX Design',
                                  //       'Color Theory',
                                  //       'Typography',
                                  //       'Component Design',
                                  //       'Prototyping',
                                  //     ],
                                  //   ),
                                  // ),
                                  SizedBox(
                                    width: isMobile ? 0 : 16,
                                    height: isMobile ? 16 : 0,
                                  ),
                                  Expanded(
                                    child: _SkillCard(
                                      title: "Tools & Tech",
                                      icon: Icons.build,
                                      chips: [
                                        'Git & GitHub',
                                        'Android Studio / VS Code',
                                        'Firebase (basic)',
                                        'Debugging Tools',
                                        'Postman',
                                        'Pub.dev Packages',
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // ------------------------------ PART 5 ------------------------------
                  // CONTACT SECTION + FOOTER + SHARED WIDGETS
                  // Continue inside the build() → Column(children: [ ... ])
                  // ---------------------- PROJECTS SECTION ----------------------
                  fadeInSection(
                    delayMs: 300,
                    child: Container(
                      key: _projectsKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _SectionTitle("Projects"),
                          const SizedBox(height: 16),

                          LayoutBuilder(
                            builder: (context, constraints) {
                              final bool isMobile = constraints.maxWidth < 900;

                              return Wrap(
                                spacing: 16,
                                runSpacing: 16,
                                children: [
                                  for (final p in projects)
                                    SizedBox(
                                      width: isMobile
                                          ? double.infinity
                                          : (constraints.maxWidth - 32) / 3,
                                      child: Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                          onTap: () => _showProjectDetail(p),
                                          child: _ProjectCard(project: p),
                                        ),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // ---------------------- CONTACT SECTION ----------------------
                  Container(
                    key: _contactKey,
                    child: fadeInSection(
                      delayMs: 360,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _SectionTitle("Contact"),
                          const SizedBox(height: 16),

                          _GlassCard(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Let’s work together ✉️",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),

                                const Text(
                                  "I'm open to internships, freelance work and collaborations.\n"
                                  "You can reach out anytime via email or LinkedIn.",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    height: 1.6,
                                  ),
                                ),

                                const SizedBox(height: 16),

                                // CONTACT ROW
                                Row(
                                  children: [
                                    IconButton(
                                      onPressed: _sendEmail,
                                      icon: const Icon(
                                        Icons.email_outlined,
                                        color: Colors.white70,
                                      ),
                                    ),

                                    TextButton(
                                      onPressed: _copyEmail,
                                      child: const Text(
                                        "keerthana90802@gmail.com",
                                        style: TextStyle(color: Colors.white70),
                                      ),
                                    ),

                                    const Spacer(),

                                    ElevatedButton(
                                      onPressed: _openResume,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFF38BDF8,
                                        ),
                                      ),
                                      child: const Text(
                                        "Download Resume",
                                        style: TextStyle(color: Colors.black),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 12),

                                Row(
                                  children: [
                                    TextButton.icon(
                                      onPressed: _openGitHub,
                                      icon: const Icon(
                                        Icons.code,
                                        color: Colors.white70,
                                      ),
                                      label: const Text(
                                        "GitHub",
                                        style: TextStyle(color: Colors.white70),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    TextButton.icon(
                                      onPressed: _openLinkedIn,
                                      icon: const Icon(
                                        Icons.work_outline,
                                        color: Colors.white70,
                                      ),
                                      label: const Text(
                                        "LinkedIn",
                                        style: TextStyle(color: Colors.white70),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // ---------------------- FOOTER ----------------------
                  const Center(
                    child: Text(
                      "© 2025 · Built with Flutter by Keerthana",
                      style: TextStyle(color: Colors.white38, fontSize: 12),
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------ SHARED WIDGETS ------------------------------

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _GlassCard({
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.45),
            blurRadius: 20,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

// ------------------------------ SKILL CARD ------------------------------

class _SkillCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<String> chips;

  const _SkillCard({
    required this.title,
    required this.icon,
    required this.chips,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white70),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: chips
                .map(
                  (c) => Chip(
                    label: Text(
                      c,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                        color: Color.fromARGB(255, 0, 0, 0),
                      ),
                    ),
                    backgroundColor: Colors.white10,
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

// ------------------------------ PROJECT CARD ------------------------------

class _ProjectCard extends StatelessWidget {
  final Project project;
  const _ProjectCard({required this.project});

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            project.title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            project.role,
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),

          const SizedBox(height: 10),

          Text(
            project.description,
            style: const TextStyle(
              color: Colors.white70,
              height: 1.5,
              fontSize: 13,
            ),
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
          ),

          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: project.technologies
                .map(
                  (t) => Chip(
                    label: Text(
                      t,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color.fromARGB(255, 0, 0, 0),
                      ),
                    ),
                    backgroundColor: Colors.white10,
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

// ------------------------------ PROJECT MODEL ------------------------------

class Project {
  final String title;
  final String role;
  final String description;
  final List<String> technologies;

  Project({
    required this.title,
    required this.role,
    required this.description,
    required this.technologies,
  });
}
