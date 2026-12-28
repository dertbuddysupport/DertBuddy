import 'package:flutter/material.dart';
import 'package:dertbuddy/Screens/dert_coin_tracker.dart';
import 'package:dertbuddy/Screens/theme_controller.dart';
import 'package:dertbuddy/Screens/top_nav_bar.dart';

class DertCoinPage extends StatefulWidget {
  final int userId;
  final int activeDays;
  final int coinBalance;

  const DertCoinPage({
    super.key,
    this.userId = DertCoinTracker.defaultUserId,
    this.activeDays = 1,
    this.coinBalance = 1,
  });

  @override
  State<DertCoinPage> createState() => _DertCoinPageState();
}

class _DertCoinPageState extends State<DertCoinPage> {
  late int _activeDays;
  late int _coinBalance;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _activeDays = widget.activeDays;
    _coinBalance = widget.coinBalance;
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final stats = await DertCoinTracker.recordDailyVisitAndGetStats(
        userId: widget.userId,
      );
      if (!mounted) return;
      setState(() {
        _activeDays = stats.activeDays;
        _coinBalance = stats.coinBalance;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppThemeController.themeMode,
      builder: (context, themeMode, _) {
        final bool isDark =
            themeMode == ThemeMode.dark ||
            Theme.of(context).brightness == Brightness.dark;

        final Color pageBg = isDark
            ? const Color(0xFF14131C)
            : DertBuddyColors.feedBg;
        final Color appBarBg = isDark ? const Color(0xFF1B1926) : Colors.white;
        final Color cardSurface = isDark
            ? const Color(0xFF1E1C2A)
            : Colors.white;
        final Color statBoxBg = isDark
            ? const Color(0xFF282538)
            : DertBuddyColors.cardBg;
        final Color borderColor = isDark
            ? const Color(0xFF34304A)
            : DertBuddyColors.cardBorder;
        final Color dividerColor = isDark
            ? const Color(0xFF2E2B42)
            : DertBuddyColors.divider;
        final Color primaryText = isDark
            ? const Color(0xFFF3F2F8)
            : const Color(0xFF23222B);
        final Color secondaryText = isDark
            ? const Color(0xFFACA7C4)
            : const Color(0xFF7B788E);
        final Color accentText = isDark
            ? const Color(0xFFC7C2E0)
            : DertBuddyColors.icon;
        final Color activeDaysColor = isDark
            ? const Color(0xFFBDB8E8)
            : const Color(0xFF4A4478);

        return Scaffold(
          backgroundColor: pageBg,
          appBar: AppBar(
            backgroundColor: appBarBg,
            foregroundColor: primaryText,
            elevation: 0,
            title: const Text(
              'DertCoin',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(height: 1, color: dividerColor),
            ),
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 36,
                  ),
                  decoration: BoxDecoration(
                    color: cardSurface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 112,
                        height: 112,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFFB7BBEF),
                              DertBuddyColors.banner,
                              Color(0xFF7B82C4),
                            ],
                          ),
                          border: Border.all(color: statBoxBg, width: 4),
                          boxShadow: [
                            BoxShadow(
                              color: DertBuddyColors.banner.withValues(
                                alpha: 0.25,
                              ),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.monetization_on_rounded,
                          size: 58,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        'DertCoin',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: primaryText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _isLoading
                            ? 'Mevcut DertCoin: ...'
                            : 'Mevcut DertCoin: $_coinBalance',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: accentText,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 18,
                        ),
                        decoration: BoxDecoration(
                          color: statBoxBg,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: borderColor),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Girdiğin Gün Sayısı',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: secondaryText,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _isLoading ? '... Gün' : '$_activeDays Gün',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                color: activeDaysColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'İleride premium ve özel avantajlara bağlanmak için hazır.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12.5, color: secondaryText),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
