import 'package:flutter/material.dart';
import 'package:dertbuddy/Screens/dert_coin.dart';
import 'package:dertbuddy/Screens/dert_coin_tracker.dart';
import 'package:dertbuddy/Screens/match_page.dart';
import 'package:dertbuddy/Screens/message_page.dart';
import 'package:dertbuddy/Screens/profile_screen.dart';

enum ActiveNavTab { home, match, messages, profile, dertCoin }

class DertBuddyColors {
  static const Color banner = Color(0xFF9EA2D8);
  static const Color cardBg = Color(0xFFF3EFFA);
  static const Color cardBorder = Color(0xFFE3DDF0);
  static const Color icon = Color(0xFF7B82C4);
  static const Color feedBg = Color(0xFFFAFAFC);
  static const Color divider = Color(0xFFEAE8F0);
}

class TopNavBar extends StatelessWidget {
  final ActiveNavTab activeTab;
  final VoidCallback? onOpenDrawer;

  const TopNavBar({super.key, required this.activeTab, this.onOpenDrawer});

  Widget? _buildTargetPage(
    ActiveNavTab target, {
    int coinActiveDays = 1,
    int coinBalance = 1,
  }) {
    switch (target) {
      case ActiveNavTab.home:
        return null;
      case ActiveNavTab.match:
        return const MatchPage(onOpenDrawer: null);
      case ActiveNavTab.messages:
        return const MessagesPage(onOpenDrawer: null);
      case ActiveNavTab.profile:
        return ProfileScreen(onOpenDrawer: null);
      case ActiveNavTab.dertCoin:
        return DertCoinPage(
          activeDays: coinActiveDays,
          coinBalance: coinBalance,
        );
    }
  }

  Future<void> _navigateTo(BuildContext context, ActiveNavTab target) async {
    if (target == activeTab) return;

    if (target == ActiveNavTab.home) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }

    int activeDays = 1;
    int coinBalance = 1;

    if (target == ActiveNavTab.dertCoin) {
      final stats = await DertCoinTracker.getStats();
      if (!context.mounted) return;
      activeDays = stats.activeDays;
      coinBalance = stats.coinBalance;
    }

    final Widget? page = _buildTargetPage(
      target,
      coinActiveDays: activeDays,
      coinBalance: coinBalance,
    );
    if (page == null || !context.mounted) return;

    if (activeTab == ActiveNavTab.home) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    } else {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => page));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      width: double.infinity,
      color: DertBuddyColors.banner,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tabsRow = Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildTabItem(
                context,
                label: 'Ana Sayfa',
                tab: ActiveNavTab.home,
              ),
              const SizedBox(width: 10),
              _buildTabItem(context, label: 'Eşleşme', tab: ActiveNavTab.match),
              const SizedBox(width: 10),
              _buildTabItem(
                context,
                label: 'Mesajlar',
                tab: ActiveNavTab.messages,
              ),
              const SizedBox(width: 10),
              _buildTabItem(
                context,
                label: 'Profil',
                tab: ActiveNavTab.profile,
              ),
              const SizedBox(width: 10),
              _buildTabItem(
                context,
                label: 'DertCoin',
                tab: ActiveNavTab.dertCoin,
              ),
            ],
          );

          final drawerButton = Builder(
            builder: (drawerContext) {
              return TextButton.icon(
                onPressed:
                    onOpenDrawer ??
                    () => Scaffold.maybeOf(drawerContext)?.openDrawer(),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                icon: const Icon(Icons.menu, size: 18),
                label: const Text(
                  'Kategoriler',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              );
            },
          );

          // Geniş ekranda 680px orta akış + 24px boşluk + 290px sağ panel ile birebir hizalar
          if (constraints.maxWidth >= 1040 && activeTab == ActiveNavTab.home) {
            return Stack(
              alignment: Alignment.center,
              children: [
                Align(alignment: Alignment.centerLeft, child: drawerButton),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(width: 680, child: Center(child: tabsRow)),
                    const SizedBox(width: 24),
                    const SizedBox(width: 290),
                  ],
                ),
              ],
            );
          }

          if (constraints.maxWidth >= 860) {
            return Stack(
              alignment: Alignment.center,
              children: [
                Align(alignment: Alignment.centerLeft, child: drawerButton),
                Center(child: tabsRow),
              ],
            );
          }

          return Row(
            children: [
              drawerButton,
              const SizedBox(width: 8),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: tabsRow,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTabItem(
    BuildContext context, {
    required String label,
    required ActiveNavTab tab,
  }) {
    final bool isActive = activeTab == tab;

    if (isActive) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.22),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return TextButton(
      onPressed: () => _navigateTo(context, tab),
      style: TextButton.styleFrom(
        foregroundColor: Colors.white.withValues(alpha: 0.88),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600),
      ),
    );
  }
}
