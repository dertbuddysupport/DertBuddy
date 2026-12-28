import 'package:flutter/material.dart';
import 'package:dertbuddy/Screens/category_drawer.dart';
import 'package:dertbuddy/Screens/theme_controller.dart';
import 'package:dertbuddy/Screens/top_nav_bar.dart';

class MatchCandidate {
  final String id;
  final String nickname;
  final String topic;
  final String moodNote;
  final String matchRate;

  const MatchCandidate({
    required this.id,
    required this.nickname,
    required this.topic,
    required this.moodNote,
    required this.matchRate,
  });
}

class MatchPage extends StatefulWidget {
  final VoidCallback? onOpenDrawer;

  const MatchPage({super.key, this.onOpenDrawer});

  @override
  State<MatchPage> createState() => _MatchPageState();
}

class _MatchPageState extends State<MatchPage> {
  final Set<String> _connectedIds = {};
  String? _selectedTopic;

  final List<MatchCandidate> _candidates = const [
    MatchCandidate(
      id: 'm1',
      nickname: 'Sessiz Liman',
      topic: 'İş Stresi',
      moodNote: 'Bugün biraz dinlenmeye ve anlaşılmaya ihtiyacım var.',
      matchRate: '%92 uyum',
    ),
    MatchCandidate(
      id: 'm2',
      nickname: 'Gece Lambası',
      topic: 'Gelecek Kaygısı',
      moodNote: 'Aynı kafadaki biriyle sakin sakin dertleşmek iyi gelir.',
      matchRate: '%88 uyum',
    ),
    MatchCandidate(
      id: 'm3',
      nickname: 'Ilık Çay',
      topic: 'Küçük Şeyler',
      moodNote: 'Büyük çözümler değil, samimi bir "yanındayım" arıyorum.',
      matchRate: '%85 uyum',
    ),
  ];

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
        final Color cardSurface = isDark
            ? const Color(0xFF1E1C2A)
            : Colors.white;
        final Color borderColor = isDark
            ? const Color(0xFF34304A)
            : DertBuddyColors.cardBorder;
        final Color pillBg = isDark
            ? const Color(0xFF2A273B)
            : DertBuddyColors.cardBg;
        final Color titleColor = isDark
            ? const Color(0xFFBDB8E8)
            : const Color(0xFF4A4478);
        final Color primaryText = isDark
            ? const Color(0xFFF3F2F8)
            : const Color(0xFF23222B);
        final Color secondaryText = isDark
            ? const Color(0xFFACA7C4)
            : const Color(0xFF7B788E);
        final Color bodyText = isDark
            ? const Color(0xFFD6D2E6)
            : const Color(0xFF3A3945);
        final Color badgeAccentText = isDark
            ? const Color(0xFFC7C2E0)
            : DertBuddyColors.icon;

        final visibleCandidates = _selectedTopic == null
            ? _candidates
            : _candidates
                  .where(
                    (c) =>
                        c.topic.toLowerCase() == _selectedTopic!.toLowerCase(),
                  )
                  .toList();

        return Scaffold(
          backgroundColor: pageBg,
          drawer: CategoryDrawer(
            selectedSubCategory: _selectedTopic,
            onSelectSubCategory: (sub) {
              setState(() {
                _selectedTopic = sub;
              });
            },
            onClearFilter: () {
              setState(() {
                _selectedTopic = null;
              });
            },
          ),
          body: Column(
            children: [
              TopNavBar(
                activeTab: ActiveNavTab.match,
                onOpenDrawer: widget.onOpenDrawer,
              ),

              // Orta Eşleşme Alanı
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        Text(
                          'Eşleş Dertleş !',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            color: titleColor,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Benzer duyguları paylaşan kişilerle saygı çerçevesinde bağ kur.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: secondaryText,
                          ),
                        ),
                        if (_selectedTopic != null) ...[
                          const SizedBox(height: 12),
                          Center(
                            child: Chip(
                              label: Text(
                                _selectedTopic!,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: badgeAccentText,
                                ),
                              ),
                              backgroundColor: pillBg,
                              deleteIcon: const Icon(Icons.close, size: 16),
                              onDeleted: () {
                                setState(() {
                                  _selectedTopic = null;
                                });
                              },
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        if (visibleCandidates.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: cardSurface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: borderColor),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  'Bu konuda şu an aktif eşleşme adayı görünmüyor.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: secondaryText,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      _selectedTopic = null;
                                    });
                                  },
                                  child: Text(
                                    'Tüm Adayları Göster',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: badgeAccentText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ...visibleCandidates.map((candidate) {
                            final isConnected = _connectedIds.contains(
                              candidate.id,
                            );
                            return Container(
                              margin: const EdgeInsets.only(bottom: 14),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: cardSurface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: borderColor),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 20,
                                            backgroundColor: pillBg,
                                            child: Text(
                                              candidate.nickname.substring(
                                                0,
                                                1,
                                              ),
                                              style: TextStyle(
                                                color: badgeAccentText,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                candidate.nickname,
                                                style: TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w700,
                                                  color: primaryText,
                                                ),
                                              ),
                                              Text(
                                                candidate.topic,
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  color: badgeAccentText,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: pillBg,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Text(
                                          candidate.matchRate,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: badgeAccentText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    candidate.moodNote,
                                    style: TextStyle(
                                      fontSize: 14,
                                      height: 1.4,
                                      color: bodyText,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: ElevatedButton.icon(
                                      onPressed: () {
                                        setState(() {
                                          if (isConnected) {
                                            _connectedIds.remove(candidate.id);
                                          } else {
                                            _connectedIds.add(candidate.id);
                                          }
                                        });
                                      },
                                      icon: Icon(
                                        isConnected
                                            ? Icons.check_circle_outline
                                            : Icons.handshake_outlined,
                                        size: 17,
                                      ),
                                      label: Text(
                                        isConnected
                                            ? 'İstek Gönderildi'
                                            : 'Dertleş',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: isConnected
                                            ? pillBg
                                            : DertBuddyColors.banner,
                                        foregroundColor: isConnected
                                            ? badgeAccentText
                                            : Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
