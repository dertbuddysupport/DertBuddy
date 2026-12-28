import 'package:flutter/material.dart';
import 'package:dertbuddy/Screens/theme_controller.dart';
import 'package:dertbuddy/Screens/top_nav_bar.dart';

class CategoryEntry {
  final String title;
  final IconData icon;
  final List<String> items;

  const CategoryEntry({
    required this.title,
    required this.icon,
    required this.items,
  });
}

const List<CategoryEntry> kDertBuddyCategories = [
  CategoryEntry(
    title: 'Aile',
    icon: Icons.groups_outlined,
    items: ['Ebeveyn İlişkileri', 'Kardeşler', 'Aile İçi İletişim'],
  ),
  CategoryEntry(
    title: 'Para',
    icon: Icons.payments_outlined,
    items: ['Borç & Bütçe', 'Kariyer Geliri', 'Gelecek Kaygısı'],
  ),
  CategoryEntry(
    title: 'İş',
    icon: Icons.work_outline,
    items: ['İş Stresi', 'Mobbing / Ortam', 'Kariyer Değişimi'],
  ),
  CategoryEntry(
    title: 'İlişki',
    icon: Icons.favorite_border,
    items: ['Ayrılık', 'Güven Sorunu', 'İletişim'],
  ),
  CategoryEntry(
    title: 'Sağlık',
    icon: Icons.health_and_safety_outlined,
    items: ['Uyku & Yorgunluk', 'Kaygı', 'Genel İyi Hissetme'],
  ),
  CategoryEntry(
    title: 'Eğitim',
    icon: Icons.school_outlined,
    items: ['Sınav Stresi', 'Bölüm / Hedef', 'Motivasyon'],
  ),
  CategoryEntry(
    title: 'Derdini Seviyim :)',
    icon: Icons.sentiment_dissatisfied_outlined,
    items: ['Öylesine Dertleşme', 'İç Dökmek', 'Küçük Şeyler'],
  ),
];

class CategoryDrawer extends StatelessWidget {
  final String? selectedSubCategory;
  final ValueChanged<String?>? onSelectSubCategory;
  final VoidCallback? onClearFilter;

  const CategoryDrawer({
    super.key,
    this.selectedSubCategory,
    this.onSelectSubCategory,
    this.onClearFilter,
  });

  void _handleCategoryPick(BuildContext context, String sub) {
    Navigator.of(context).pop();

    if (onSelectSubCategory != null) {
      onSelectSubCategory!(sub);
    } else {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  void _handleClear(BuildContext context) {
    Navigator.of(context).pop();

    if (onClearFilter != null) {
      onClearFilter!();
    } else if (onSelectSubCategory != null) {
      onSelectSubCategory!(null);
    } else {
      Navigator.of(context).popUntil((route) => route.isFirst);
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

        final Color drawerBg = isDark ? const Color(0xFF191724) : Colors.white;
        final Color cardBg = isDark
            ? const Color(0xFF242133)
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
        final Color subItemText = isDark
            ? const Color(0xFFD6D2E6)
            : const Color(0xFF4A4858);
        final Color closeIconColor = isDark
            ? const Color(0xFFACA7C4)
            : const Color(0xFF6E6B7E);
        final Color expandIconColor = isDark
            ? const Color(0xFF9E99B8)
            : const Color(0xFF9C99AD);
        final Color activeItemColor = isDark
            ? const Color(0xFFC7C2E0)
            : DertBuddyColors.icon;

        return Drawer(
          width: 310,
          backgroundColor: drawerBg,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.horizontal(right: Radius.circular(16)),
          ),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Kategoriler',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: primaryText,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close, color: closeIconColor),
                        tooltip: 'Kapat',
                      ),
                    ],
                  ),
                ),
                if (selectedSubCategory != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: OutlinedButton.icon(
                      onPressed: () => _handleClear(context),
                      icon: const Icon(Icons.clear_all, size: 18),
                      label: const Text('Tüm Akışı Göster'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: activeItemColor,
                        side: BorderSide(color: borderColor),
                      ),
                    ),
                  ),
                Divider(height: 1, color: dividerColor),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: kDertBuddyCategories.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final category = kDertBuddyCategories[index];
                      return Container(
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: borderColor),
                        ),
                        child: Theme(
                          data: Theme.of(
                            context,
                          ).copyWith(dividerColor: Colors.transparent),
                          child: ExpansionTile(
                            leading: Icon(
                              category.icon,
                              color: activeItemColor,
                            ),
                            iconColor: expandIconColor,
                            collapsedIconColor: expandIconColor,
                            title: Text(
                              category.title,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: primaryText,
                              ),
                            ),
                            children: category.items.map((sub) {
                              final selected = selectedSubCategory == sub;
                              return ListTile(
                                dense: true,
                                contentPadding: const EdgeInsets.only(
                                  left: 56,
                                  right: 16,
                                ),
                                title: Text(
                                  sub,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w400,
                                    color: selected
                                        ? activeItemColor
                                        : subItemText,
                                  ),
                                ),
                                onTap: () => _handleCategoryPick(context, sub),
                              );
                            }).toList(),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
