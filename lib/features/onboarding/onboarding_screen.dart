import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SlideData {
  final String emoji;
  final String title;
  final String subtitle;
  final List<Color> gradientColors;
  final Color dotColor;

  const _SlideData({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.gradientColors,
    required this.dotColor,
  });
}

const _slides = [
  _SlideData(
    emoji: '🔍',
    title: 'Βρες Δουλειά Γρήγορα',
    subtitle:
        'Εκατοντάδες αγγελίες από εργοδότες σε όλη την Ελλάδα. Φίλτρα κατά πόλη, κλάδο και τρόπο εργασίας.',
    gradientColors: [Color(0xFFC8524A), Color(0xFFD4665F)],
    dotColor: Color(0xFFC8524A),
  ),
  _SlideData(
    emoji: '🤝',
    title: 'Βρες το Κατάλληλο Άτομο',
    subtitle:
        'Δες προφίλ εργαζομένων, τις δεξιότητές τους και επικοινώνησε άμεσα.',
    gradientColors: [Color(0xFF7C3AED), Color(0xFF9333EA)],
    dotColor: Color(0xFF7C3AED),
  ),
  _SlideData(
    emoji: '💬',
    title: 'Επικοινώνησε Άμεσα',
    subtitle:
        'Chat σε πραγματικό χρόνο, χωρίς ενδιάμεσους. Η δουλειά που ψάχνεις είναι εδώ.',
    gradientColors: [Color(0xFF16A34A), Color(0xFF22C55E)],
    dotColor: Color(0xFF16A34A),
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _checkIfAlreadySeen();
  }

  Future<void> _checkIfAlreadySeen() async {
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getBool('onboarding_seen') ?? false;
    if (seen && mounted) {
      Navigator.pushReplacementNamed(context, '/role-select');
    }
  }

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_seen', true);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/role-select');
  }

  void _nextPage() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _finish();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_currentPage];
    final isLast = _currentPage == _slides.length - 1;

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: slide.gradientColors,
          ),
        ),
        child: Column(
          children: [
            // Top safe area spacer
            SafeArea(bottom: false, child: const SizedBox(height: 16)),

            // PageView takes the space above the bottom card
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) {
                  final s = _slides[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Big emoji
                        Text(
                          s.emoji,
                          style: const TextStyle(fontSize: 80),
                        ),
                        const SizedBox(height: 24),
                        // Title
                        Text(
                          s.title,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.sora(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Subtitle
                        Text(
                          s.subtitle,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.dmSans(
                            fontSize: 15,
                            color: Colors.white.withValues(alpha: 0.85),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Dot indicators
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_slides.length, (index) {
                final isActive = index == _currentPage;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: isActive ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: isActive
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),

            // Next / Start button
            Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                0,
                24,
                MediaQuery.of(context).padding.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _nextPage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: slide.gradientColors.first,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        isLast ? 'Ξεκινάμε! 🚀' : 'Επόμενο',
                        style: GoogleFonts.sora(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: slide.gradientColors.first,
                        ),
                      ),
                    ),
                  ),
                  if (!isLast) ...[
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _finish,
                      child: Text(
                        'Παράλειψη',
                        style: GoogleFonts.dmSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.75),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
