import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bcsv_flutter_project/presentation/navigation/tabs/home_tab.dart';
import 'package:bcsv_flutter_project/presentation/navigation/tabs/word_tab.dart';
import 'package:bcsv_flutter_project/presentation/navigation/tabs/news_tab.dart';
import 'package:bcsv_flutter_project/presentation/navigation/tabs/more_tab.dart';
import 'package:bcsv_flutter_project/presentation/shared/theme/glass_tokens.dart';
import 'package:bcsv_flutter_project/l10n/app_localizations.dart';
import 'package:bcsv_flutter_project/presentation/providers/user_name_provider.dart';
import 'package:bcsv_flutter_project/presentation/screens/name_onboarding_screen.dart';

final shellTabIndexProvider = StateProvider<int>((ref) => 0);

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  static const _tabs = [
    HomeTab(),
    WordTab(),
    NewsTab(),
    MoreTab(),
  ];

  bool _onboardingShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkOnboarding();
    });
  }

  void _checkOnboarding() {
    if (_onboardingShown) return;
    final needsOnboarding = ref.read(needsOnboardingProvider);
    if (needsOnboarding) {
      _onboardingShown = true;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const NameOnboardingScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final currentIndex = ref.watch(shellTabIndexProvider);
    final glass = Theme.of(context).extension<GlassTokens>();
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: _tabs,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          ref.read(shellTabIndexProvider.notifier).state = index;
        },
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primary.withValues(alpha: 0.12),
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.home_outlined, color: glass?.navInactive),
            selectedIcon: Icon(Icons.home_rounded, color: scheme.primary),
            label: l10n.tabHome,
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined, color: glass?.navInactive),
            selectedIcon: Icon(Icons.menu_book_rounded, color: scheme.primary),
            label: l10n.tabWord,
          ),
          NavigationDestination(
            icon: Icon(Icons.campaign_outlined, color: glass?.navInactive),
            selectedIcon: Icon(Icons.campaign_rounded, color: scheme.primary),
            label: l10n.tabNews,
          ),
          NavigationDestination(
            icon: Icon(Icons.more_horiz_outlined, color: glass?.navInactive),
            selectedIcon: Icon(Icons.more_horiz_rounded, color: scheme.primary),
            label: l10n.tabMore,
          ),
        ],
      ),
    );
  }
}
