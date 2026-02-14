import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pyventure/core/services/hive_service.dart';
import 'package:pyventure/core/services/providers.dart';
import 'package:pyventure/core/theme/app_theme.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _nameController = TextEditingController();
  final _pageController = PageController();
  int _page = 0;

  @override
  void dispose() {
    _nameController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    final name = _nameController.text.trim();
    if (name.isNotEmpty) {
      ref.read(playerProvider.notifier).updateName(name);
    }
    await HiveService.completeOnboarding();
    if (mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const Spacer(flex: 1),
              Expanded(
                flex: 5,
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (i) => setState(() => _page = i),
                  children: [
                    _page1(),
                    _page2(),
                    _page3(),
                  ],
                ),
              ),
              // dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: _page == i ? 20 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: _page == i ? AppTheme.accent : AppTheme.card,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _next,
                  child: Text(_page < 2 ? 'Continue' : 'Let\'s go'),
                ),
              ),
              if (_page < 2)
                TextButton(
                  onPressed: _finish,
                  child: const Text(
                    'Skip',
                    style: TextStyle(color: AppTheme.textM),
                  ),
                )
              else
                const SizedBox(height: 48),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _page1() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: AppTheme.accent.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(Icons.bolt_rounded, size: 36, color: AppTheme.accent),
        ),
        const SizedBox(height: 32),
        const Text(
          'PyVenture',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: AppTheme.textH,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Learn Python by writing real code.\nNo fluff, just practice.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppTheme.textM,
            fontSize: 15,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _page2() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: AppTheme.warm.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(Icons.local_fire_department_rounded,
              size: 36, color: AppTheme.warm),
        ),
        const SizedBox(height: 32),
        const Text(
          'How it works',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppTheme.textH,
          ),
        ),
        const SizedBox(height: 20),
        _step('1', 'Read a short lesson'),
        const SizedBox(height: 12),
        _step('2', 'Write code to solve the challenge'),
        const SizedBox(height: 12),
        _step('3', 'Earn XP and unlock new chapters'),
      ],
    );
  }

  Widget _step(String num, String text) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            num,
            style: const TextStyle(
              color: AppTheme.accent,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(text, style: const TextStyle(color: AppTheme.textB, fontSize: 15)),
      ],
    );
  }

  Widget _page3() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: AppTheme.mint.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(Icons.person_rounded, size: 36, color: AppTheme.mint),
        ),
        const SizedBox(height: 32),
        const Text(
          'What should we call you?',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppTheme.textH,
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _nameController,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppTheme.textH, fontSize: 17),
          decoration: const InputDecoration(
            hintText: 'Your name',
            hintStyle: TextStyle(color: AppTheme.textM),
          ),
        ),
      ],
    );
  }
}
