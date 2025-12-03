import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thogai/features/onboarding/bloc/onboadring_event.dart';
import 'package:thogai/features/onboarding/bloc/onboarding_bloc.dart';
import 'package:thogai/features/onboarding/bloc/onboarding_state.dart';
import '../../../routes/app_routes.dart';
import '../../../core/utils/preference_helper.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OnboardingBloc(),
      child: const OnboardingView(),
    );
  }
}

class OnboardingView extends StatelessWidget {
  const OnboardingView({super.key});

  Future<void> _completeOnboarding(BuildContext context) async {
    context.read<OnboardingBloc>().add(OnboardingFinished());
    
    // Check if user info exists
    bool hasUserInfo = await PreferencesHelper.hasUserInfo();
    
    if (!hasUserInfo) {
      Navigator.pushReplacementNamed(context, AppRoutes.userinfo);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
    }
  }

  @override
  Widget build(BuildContext context) {
    final PageController pageController = PageController();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: pageController,
                onPageChanged: (index) {
                  context.read<OnboardingBloc>().add(PageChanged(index));
                },
                children: [
                  _buildOnboardingPage(
                    color: const Color(0xFF1A7B7B),
                    illustration: _buildExpenseIllustration(),
                    title: "Welcome to Thogai",
                    subtitle: "Track your daily expenses easily with Thogai",
                  ),
                  _buildOnboardingPage(
                    color: const Color(0xFFFFB89D),
                    illustration: _buildBudgetIllustration(),
                    title: "Set your monthly budgets and goals with Thogai.",
                    subtitle:
                        "Gain control of your finances and reach your goals faster.",
                  ),
                  _buildOnboardingPage(
                    color: const Color(0xFFE8F5F5),
                    illustration: _buildInsightsIllustration(),
                    title: "Gain insights to save smarter with Thogai.",
                    subtitle:
                        "Understand your spending habits and save smarter.",
                  ),
                ],
              ),
            ),
            BlocBuilder<OnboardingBloc, OnboardingState>(
              builder: (context, state) {
                return Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          3,
                          (index) => Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: state.currentPage == index ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: state.currentPage == index
                                  ? const Color(0xFF00BFA5)
                                  : Colors.grey[300],
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      state.isLastPage
                          ? SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: () => _completeOnboarding(context),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF00BFA5),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  elevation: 0,
                                ),
                                child: Text(
                                  "Get Started",
                                  style: GoogleFonts.urbanist(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                            )
                          : Column(
                              children: [
                                SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      pageController.nextPage(
                                        duration:
                                            const Duration(milliseconds: 300),
                                        curve: Curves.easeInOut,
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF00BFA5),
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      elevation: 0,
                                    ),
                                    child: Text(
                                      "Next",
                                      style: GoogleFonts.urbanist(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextButton(
                                  onPressed: () => _completeOnboarding(context),
                                  child: Text(
                                    "Skip for now",
                                    style: GoogleFonts.urbanist(
                                        fontSize: 14,
                                        color: Color(0xFF00BFA5),
                                        fontWeight: FontWeight.w500),
                                  ),
                                ),
                              ],
                            )
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOnboardingPage({
    required Color color,
    required Widget illustration,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(16),
            ),
            child: illustration,
          ),
          const SizedBox(height: 40),
          Text(
            title,
            style: GoogleFonts.urbanist(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            subtitle,
            style: GoogleFonts.urbanist(
              fontSize: 14,
              color: Colors.grey[600],
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseIllustration() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.asset(
        'assets/onboarding/image_1.png',
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _buildBudgetIllustration() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.asset(
        'assets/onboarding/image_2.png',
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _buildInsightsIllustration() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.asset(
        'assets/onboarding/image_3.png',
        fit: BoxFit.cover,
      ),
    );
  }
}