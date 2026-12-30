import 'package:flutter/material.dart';
import 'package:dertbuddy/Screens/category_drawer.dart';
import 'package:dertbuddy/Screens/theme_controller.dart';
import 'package:dertbuddy/Screens/top_nav_bar.dart';

class MatchSubTopic {
  final String id;
  final String label;

  const MatchSubTopic({required this.id, required this.label});
}

class MatchCategoryGroup {
  final String id;
  final String title;
  final IconData icon;
  final List<MatchSubTopic> subTopics;

  const MatchCategoryGroup({
    required this.id,
    required this.title,
    required this.icon,
    required this.subTopics,
  });
}

class MatchCandidate {
  final String id;
  final String nickname;
  final String category;
  final String topic;
  final String moodNote;
  final String matchRate;

  const MatchCandidate({
    required this.id,
    required this.nickname,
    required this.category,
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
  final ScrollController _subTopicController = ScrollController();

  String? _selectedTopic; // Drawer'dan gelen eski filtreyle uyumlu
  String? _selectedCategoryId; // null = Tümü
  String? _selectedSubTopicLabel; // Alt başlık seçimi

  static const List<MatchCategoryGroup> _categoryGroups = [
    MatchCategoryGroup(
      id: 'work',
      title: 'İş & Kariyer',
      icon: Icons.work_outline_rounded,
      subTopics: [
        MatchSubTopic(id: 'w1', label: 'İş Stresi'),
        MatchSubTopic(id: 'w2', label: 'Tükenmişlik'),
        MatchSubTopic(id: 'w3', label: 'Yön Arayışı'),
        MatchSubTopic(id: 'w4', label: 'Ekip Baskısı'),
      ],
    ),
    MatchCategoryGroup(
      id: 'relationships',
      title: 'İlişkiler',
      icon: Icons.favorite_border_rounded,
      subTopics: [
        MatchSubTopic(id: 'r1', label: 'İletişimsizlik'),
        MatchSubTopic(id: 'r2', label: 'Ayrılık Acısı'),
        MatchSubTopic(id: 'r3', label: 'Güven'),
        MatchSubTopic(id: 'r4', label: 'Sınır Koymak'),
      ],
    ),
    MatchCategoryGroup(
      id: 'family',
      title: 'Aile',
      icon: Icons.home_outlined,
      subTopics: [
        MatchSubTopic(id: 'f1', label: 'Anlaşılmamak'),
        MatchSubTopic(id: 'f2', label: 'Beklentiler'),
        MatchSubTopic(id: 'f3', label: 'Mesafe'),
        MatchSubTopic(id: 'f4', label: 'Sorumluluk'),
      ],
    ),
    MatchCategoryGroup(
      id: 'inner',
      title: 'İç Dünya',
      icon: Icons.self_improvement_rounded,
      subTopics: [
        MatchSubTopic(id: 'i1', label: 'Gelecek Kaygısı'),
        MatchSubTopic(id: 'i2', label: 'Küçük Şeyler'),
        MatchSubTopic(id: 'i3', label: 'Yalnızlık'),
        MatchSubTopic(id: 'i4', label: 'Uykusuzluk'),
      ],
    ),
  ];

  final List<MatchCandidate> _candidates = const [
    MatchCandidate(
      id: 'm1',
      nickname: 'Sessiz Liman',
      category: 'İş & Kariyer',
      topic: 'İş Stresi',
      moodNote: 'Bugün biraz dinlenmeye ve anlaşılmaya ihtiyacım var.',
      matchRate: '%92 uyum',
    ),
    MatchCandidate(
      id: 'm2',
      nickname: 'Gece Lambası',
      category: 'İç Dünya',
      topic: 'Gelecek Kaygısı',
      moodNote: 'Aynı kafadaki biriyle sakin sakin dertleşmek iyi gelir.',
      matchRate: '%88 uyum',
    ),
    MatchCandidate(
      id: 'm3',
      nickname: 'Ilık Çay',
      category: 'İç Dünya',
      topic: 'Küçük Şeyler',
      moodNote: 'Büyük çözümler değil, samimi bir "yanındayım" arıyorum.',
      matchRate: '%85 uyum',
    ),
    MatchCandidate(
      id: 'm4',
      nickname: 'Kıyı Rüzgarı',
      category: 'İlişkiler',
      topic: 'İletişimsizlik',
      moodNote: 'Aynı cümlelerde birbirimizi kaçırdığımızı hissediyorum.',
      matchRate: '%90 uyum',
    ),
    MatchCandidate(
      id: 'm5',
      nickname: 'Sakin Pusula',
      category: 'İlişkiler',
      topic: 'Sınır Koymak',
      moodNote: 'Kırmadan "hayır" diyebilmenin dengesini konuşmak isterim.',
      matchRate: '%86 uyum',
    ),
    MatchCandidate(
      id: 'm6',
      nickname: 'Pencere Kenarı',
      category: 'Aile',
      topic: 'Anlaşılmamak',
      moodNote: 'Ev içindeki beklentilerle kendi halim arasında sıkıştım.',
      matchRate: '%89 uyum',
    ),
    MatchCandidate(
      id: 'm7',
      nickname: 'Akşam Kahvesi',
      category: 'Aile',
      topic: 'Sorumluluk',
      moodNote:
          'Her yükü tek başıma sırtlamamak gerektiğini duymaya ihtiyacım var.',
      matchRate: '%84 uyum',
    ),
  ];
  @override
  void dispose() {
    _subTopicController.dispose();
    super.dispose();
  }

  void _clearAllFilters() {
    setState(() {
      _selectedCategoryId = null;
      _selectedSubTopicLabel = null;
      _selectedTopic = null;
    });
  }

  List<MatchCandidate> _filterCandidates() {
    return _candidates.where((c) {
      if (_selectedTopic != null &&
          c.topic.toLowerCase() != _selectedTopic!.toLowerCase()) {
        return false;
      }
      if (_selectedSubTopicLabel != null &&
          c.topic.toLowerCase() != _selectedSubTopicLabel!.toLowerCase()) {
        return false;
      }
      if (_selectedCategoryId != null && _selectedSubTopicLabel == null) {
        final group = _categoryGroups.firstWhere(
          (g) => g.id == _selectedCategoryId,
          orElse: () => _categoryGroups.first,
        );
        if (c.category.toLowerCase() != group.title.toLowerCase()) {
          return false;
        }
      }
      return true;
    }).toList();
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

        final visibleCandidates = _filterCandidates();
        final MatchCategoryGroup? activeGroup = _selectedCategoryId == null
            ? null
            : _categoryGroups.firstWhere(
                (g) => g.id == _selectedCategoryId,
                orElse: () => _categoryGroups.first,
              );

        return Scaffold(
          backgroundColor: pageBg,
          drawer: CategoryDrawer(
            selectedSubCategory: _selectedTopic ?? _selectedSubTopicLabel,
            onSelectSubCategory: (sub) {
              setState(() {
                _selectedTopic = sub;
                _selectedSubTopicLabel = null;
                _selectedCategoryId = null;
              });
            },
            onClearFilter: _clearAllFilters,
          ),
          body: Column(
            children: [
              TopNavBar(
                activeTab: ActiveNavTab.match,
                onOpenDrawer: widget.onOpenDrawer,
              ),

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
                          'Bugün hangi konuda dertleşmek istiyorsan seç, sana uygun kişilerle bağ kur.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: secondaryText,
                          ),
                        ),
                        const SizedBox(height: 18),

                        // 1) Ana Kategori Kartları
                        SizedBox(
                          height: 52,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _categoryGroups.length + 1,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              if (index == 0) {
                                final isAll =
                                    _selectedCategoryId == null &&
                                    _selectedTopic == null;
                                return _CategoryCardChip(
                                  label: 'Tümü',
                                  icon: Icons.auto_awesome_outlined,
                                  isSelected: isAll,
                                  cardSurface: cardSurface,
                                  borderColor: borderColor,
                                  primaryText: primaryText,
                                  accentColor: badgeAccentText,
                                  onTap: _clearAllFilters,
                                );
                              }
                              final group = _categoryGroups[index - 1];
                              final isSelected =
                                  _selectedCategoryId == group.id;
                              return _CategoryCardChip(
                                label: group.title,
                                icon: group.icon,
                                isSelected: isSelected,
                                cardSurface: cardSurface,
                                borderColor: borderColor,
                                primaryText: primaryText,
                                accentColor: badgeAccentText,
                                onTap: () {
                                  setState(() {
                                    _selectedTopic = null;
                                    if (isSelected) {
                                      _selectedCategoryId = null;
                                      _selectedSubTopicLabel = null;
                                    } else {
                                      _selectedCategoryId = group.id;
                                      _selectedSubTopicLabel = null;
                                    }
                                  });
                                  if (_subTopicController.hasClients) {
                                    _subTopicController.jumpTo(0);
                                  }
                                },
                              );
                            },
                          ),
                        ),

                        // 2) Seçili Kategoriye Ait Sağa-Sola Kaydırılabilir Alt Başlıklar
                        if (activeGroup != null) ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Text(
                                'Alt başlıklar',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: secondaryText,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.swipe_rounded,
                                size: 14,
                                color: secondaryText,
                              ),
                            ],
                          ),

                          const SizedBox(height: 6),
                          SizedBox(
                            height: 40,
                            child: ListView.separated(
                              controller: _subTopicController,
                              scrollDirection: Axis.horizontal,
                              itemCount: activeGroup.subTopics.length + 1,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (context, index) {
                                if (index == 0) {
                                  final isAllSub =
                                      _selectedSubTopicLabel == null;
                                  return ChoiceChip(
                                    label: const Text('Tümü'),
                                    selected: isAllSub,
                                    onSelected: (_) {
                                      setState(() {
                                        _selectedSubTopicLabel = null;
                                      });
                                    },
                                    selectedColor: DertBuddyColors.banner,
                                    backgroundColor: pillBg,
                                    labelStyle: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: isAllSub
                                          ? Colors.white
                                          : badgeAccentText,
                                    ),
                                    side: BorderSide(color: borderColor),
                                  );
                                }
                                final sub = activeGroup.subTopics[index - 1];
                                final isSelected =
                                    _selectedSubTopicLabel == sub.label;
                                return ChoiceChip(
                                  label: Text(sub.label),
                                  selected: isSelected,
                                  onSelected: (_) {
                                    setState(() {
                                      _selectedSubTopicLabel = isSelected
                                          ? null
                                          : sub.label;
                                    });
                                  },
                                  selectedColor: DertBuddyColors.banner,
                                  backgroundColor: pillBg,
                                  labelStyle: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? Colors.white
                                        : badgeAccentText,
                                  ),
                                  side: BorderSide(color: borderColor),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                final targetTopic =
                                    _selectedSubTopicLabel ?? activeGroup.title;
                                final MatchCandidate? matchTarget =
                                    visibleCandidates.isNotEmpty
                                    ? visibleCandidates.first
                                    : null;

                                if (matchTarget == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '"$targetTopic" için şu an uygun aday yok.',
                                      ),
                                    ),
                                  );
                                  return;
                                }

                                setState(() {
                                  _connectedIds.add(matchTarget.id);
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '"$targetTopic" başlığıyla ${matchTarget.nickname} adayına istek gönderildi.',
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.bolt_outlined, size: 17),
                              label: Text(
                                _selectedSubTopicLabel != null
                                    ? '"$_selectedSubTopicLabel" ile Eşleş'
                                    : 'Bu Başlıkla Eşleş',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: badgeAccentText,
                                side: BorderSide(color: borderColor),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            ),
                          ),
                        ],

                        if (_selectedTopic != null ||
                            _selectedSubTopicLabel != null) ...[
                          const SizedBox(height: 12),
                          Center(
                            child: Chip(
                              label: Text(
                                _selectedTopic ?? _selectedSubTopicLabel!,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: badgeAccentText,
                                ),
                              ),
                              backgroundColor: pillBg,
                              deleteIcon: const Icon(Icons.close, size: 16),
                              onDeleted: _clearAllFilters,
                            ),
                          ),
                        ],

                        const SizedBox(height: 20),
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
                                  onPressed: _clearAllFilters,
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
                                                '${candidate.category} · ${candidate.topic}',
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

class _CategoryCardChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final Color cardSurface;
  final Color borderColor;
  final Color primaryText;
  final Color accentColor;
  final VoidCallback onTap;

  const _CategoryCardChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.cardSurface,
    required this.borderColor,
    required this.primaryText,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? DertBuddyColors.banner : cardSurface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? DertBuddyColors.banner : borderColor,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? Colors.white : accentColor,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : primaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
