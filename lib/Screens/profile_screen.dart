import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:dertbuddy/Screens/avatar_controller.dart';
import 'package:dertbuddy/Screens/dert_coin.dart';
import 'package:dertbuddy/Screens/law_page.dart' show LawPage;
import 'login_screen.dart';
import 'package:dertbuddy/Screens/theme_controller.dart';
import 'package:dertbuddy/Screens/top_nav_bar.dart';
import 'package:dertbuddy/Screens/trust_score_model.dart';
import 'package:dertbuddy/Screens/user_session.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onOpenDrawer;

  const ProfileScreen({super.key, this.onOpenDrawer});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const List<({String label, String assetPath})> _profileGalleryOptions =
      [
        (label: 'Vera', assetPath: 'assets/Images/avatar_stw.png'),
        (label: 'Giray', assetPath: 'assets/Images/avatar_stm.png'),
        (label: 'Deniz', assetPath: 'assets/Images/avatar_nbw.png'),
        (label: 'Berke', assetPath: 'assets/Images/avatar_nbm.png'),
        (label: 'Nora', assetPath: 'assets/Images/avatar_ystw.jpeg'),
      ];

  @override
  void initState() {
    super.initState();
    _syncAvatarState();
  }

  Future<void> _syncAvatarState() async {
    final existingSessionPath = UserSession.avatarPath.value?.trim();
    await AppAvatarController.loadSavedAvatar();
    if (existingSessionPath != null &&
        existingSessionPath.isNotEmpty &&
        (existingSessionPath.startsWith('assets/') ||
            existingSessionPath.contains('/'))) {
      UserSession.avatarPath.value = existingSessionPath;
    }
    if (mounted) setState(() {});
  }

  Future<void> _persistAvatarToServer(String avatarValue) async {
    final userId = UserSession.userId.value;
    if (userId == null || avatarValue.trim().isEmpty) return;

    try {
      final uri = Uri.parse('http://localhost:5005/api/users/$userId/avatar');
      final response = await http
          .put(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'avatarPath': avatarValue.trim()}),
          )
          .timeout(const Duration(seconds: 6));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        debugPrint('AVATAR SYNC FAILED: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('AVATAR SYNC ERROR: $e');
    }
  }

  String? _currentAvatarIdOrPath() {
    final path = UserSession.avatarPath.value?.trim();
    if (path != null && path.isNotEmpty) return path;
    return AppAvatarController.selectedAvatar.value.id;
  }

  Future<void> _showLargeAvatarPreview({
    required String label,
    String? assetPath,
    AvatarOption? avatarOption,
  }) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 28,
          ),
          child: GestureDetector(
            onTap: () => Navigator.of(dialogContext).pop(),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 420,
                      maxHeight: 440,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: assetPath != null
                          ? Image.asset(
                              assetPath,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            )
                          : avatarOption != null
                          ? SizedBox(
                              width: 260,
                              height: 260,
                              child: Center(
                                child: UserAvatarBadge(
                                  radius: 120,
                                  avatar: avatarOption,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _editName() async {
    final current = UserSession.userName.value;
    final controller = TextEditingController(text: current);

    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Kullanıcı adını düzenle'),
          content: TextField(
            controller: controller,
            autofocus: true,
            maxLength: 24,
            decoration: const InputDecoration(hintText: 'Yeni adın'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Vazgeç'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(controller.text.trim()),
              child: const Text('Kaydet'),
            ),
          ],
        );
      },
    );
    controller.dispose();

    if (newName == null || newName.isEmpty) return;

    UserSession.updateProfile(
      name: newName,
      selectedAvatarPath: _currentAvatarIdOrPath(),
    );
  }

  Future<void> _openRatePeerDialog(TrustRecord record) async {
    int selectedScore = record.givenScore ?? 5;

    final int? chosen = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text('${record.peerName} için Güven Puanı'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    '3 günü aşan sohbet deneyimine göre 1 ile 5 arasında güven puanı verebilirsin.',
                    style: TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final scoreValue = index + 1;
                      final isFilled = scoreValue <= selectedScore;
                      return IconButton(
                        onPressed: () {
                          setDialogState(() {
                            selectedScore = scoreValue;
                          });
                        },
                        icon: Icon(
                          isFilled
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: isFilled
                              ? const Color(0xFFF5A623)
                              : Colors.grey,
                          size: 32,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Seçilen Puan: +$selectedScore',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('İptal'),
                ),
                ElevatedButton(
                  onPressed: () =>
                      Navigator.of(dialogContext).pop(selectedScore),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3F4270),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Puanı Kaydet'),
                ),
              ],
            );
          },
        );
      },
    );

    if (chosen != null) {
      setState(() {
        TrustScoreStore.instance.ratePeer(record.peerName, chosen);
      });
    }
  }

  Future<void> _confirmLogout() async {
    final bool? shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Çıkış Yap'),
          content: const Text('Hesabından çıkış yapmak istediğine emin misin?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Vazgeç'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Çıkış Yap'),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true && mounted) {
      UserSession.clearSession();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  String _formatRemainingDuration(Duration d) {
    final days = d.inDays;
    final hours = d.inHours % 24;
    if (days > 0) return '$days gün $hours saat kaldı';
    return '$hours saat kaldı';
  }

  Widget _buildHeader({
    required Color cardSurface,
    required Color borderColor,
    required Color primaryText,
    required Color accentColor,
  }) {
    final trustScore = TrustScoreStore.instance.totalTrustScore;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          const UserAvatarBadge(radius: 46),
          const SizedBox(height: 14),
          ValueListenableBuilder<String>(
            valueListenable: UserSession.userName,
            builder: (context, name, _) {
              final text = name.trim().isEmpty ? 'Misafir' : name;
              return Text(
                text,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: primaryText,
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.verified_user_rounded,
                  size: 16,
                  color: Color(0xFF6BA38A),
                ),
                const SizedBox(width: 6),
                Text(
                  'Güven Puanı: $trustScore',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: primaryText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _editName,
            icon: Icon(Icons.edit_outlined, size: 18, color: accentColor),
            label: Text('Adı düzenle', style: TextStyle(color: accentColor)),
          ),
        ],
      ),
    );
  }

  Widget _buildTrustAndRatingCard({
    required Color cardSurface,
    required Color innerSurface,
    required Color borderColor,
    required Color primaryText,
    required Color secondaryText,
  }) {
    final store = TrustScoreStore.instance;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Güven Puanı & Değerlendirme',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: primaryText,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF6BA38A).withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${store.totalTrustScore} Puan',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF6BA38A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Temel puanın (${store.baseTrustScore}), aldığın ve verdiğin güven puanlarıyla güncellenir.',
            style: TextStyle(fontSize: 12.5, color: secondaryText),
          ),
          const SizedBox(height: 14),
          ...store.records.map((record) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: innerSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record.peerName,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: primaryText,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Sohbet: ${record.chatDuration.inDays} gün • Sana verilen: +${record.receivedScore}',
                          style: TextStyle(fontSize: 12, color: secondaryText),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (record.canRate)
                    ElevatedButton.icon(
                      onPressed: () => _openRatePeerDialog(record),
                      icon: const Icon(Icons.star_rounded, size: 16),
                      label: Text(
                        record.givenScore == null
                            ? 'Puan Ver'
                            : 'Puanın: +${record.givenScore}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3F4270),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _formatRemainingDuration(record.remainingTime),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: secondaryText,
                        ),
                      ),
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildAvatarPicker({
    required Color cardSurface,
    required Color borderColor,
    required Color primaryText,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Profil Görseli & Avatarın',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: primaryText,
            ),
          ),
          const SizedBox(height: 16),
          ValueListenableBuilder<String?>(
            valueListenable: UserSession.avatarPath,
            builder: (context, sessionPath, _) {
              final normalizedSessionPath = sessionPath?.trim();
              final bool hasCustomAsset =
                  normalizedSessionPath != null &&
                  normalizedSessionPath.isNotEmpty &&
                  (normalizedSessionPath.startsWith('assets/') ||
                      normalizedSessionPath.contains('/'));

              return ValueListenableBuilder<AvatarOption>(
                valueListenable: AppAvatarController.selectedAvatar,
                builder: (context, selected, _) {
                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      ..._profileGalleryOptions.map((item) {
                        final bool isSelected =
                            normalizedSessionPath == item.assetPath;
                        return GestureDetector(
                          onTap: () async {
                            UserSession.updateProfile(
                              name: UserSession.userName.value,
                              selectedAvatarPath: item.assetPath,
                            );
                            await _persistAvatarToServer(item.assetPath);
                            if (!mounted) return;
                            await _showLargeAvatarPreview(
                              label: item.label,
                              assetPath: item.assetPath,
                            );
                          },
                          child: SizedBox(
                            width: 124,
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected
                                          ? const Color(0xFF7B82C4)
                                          : Colors.transparent,
                                      width: 3,
                                    ),
                                  ),
                                  child: CircleAvatar(
                                    radius: 46,
                                    backgroundColor: const Color(
                                      0xFF7B82C4,
                                    ).withValues(alpha: 0.18),
                                    child: ClipOval(
                                      child: Image.asset(
                                        item.assetPath,
                                        width: 92,
                                        height: 92,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                              return const Icon(
                                                Icons.person_outline,
                                                size: 34,
                                              );
                                            },
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  item.label,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: primaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      ...AppAvatarController.options.map((option) {
                        final bool isSelected =
                            !hasCustomAsset && option.id == selected.id;
                        return GestureDetector(
                          onTap: () async {
                            UserSession.updateProfile(
                              name: UserSession.userName.value,
                              selectedAvatarPath: option.id,
                            );
                            AppAvatarController.selectAvatar(option);
                            await _persistAvatarToServer(option.id);
                            if (!mounted) return;
                            await _showLargeAvatarPreview(
                              label: option.label,
                              avatarOption: option,
                            );
                          },
                          child: SizedBox(
                            width: 124,
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected
                                          ? option.badgeColor
                                          : Colors.transparent,
                                      width: 3,
                                    ),
                                  ),
                                  child: UserAvatarBadge(
                                    radius: 46,
                                    avatar: option,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  option.label,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: primaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard({
    required bool isDark,
    required Color cardSurface,
    required Color borderColor,
    required Color dividerColor,
    required Color primaryText,
    required Color secondaryText,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
            child: Text(
              'Hesap ve Uygulama Ayarları',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: primaryText,
              ),
            ),
          ),
          SwitchListTile(
            value: isDark,
            onChanged: (val) => AppThemeController.toggleDarkMode(
              val,
              userId: UserSession.userId.value,
            ),
            title: Text(
              'Karanlık Mod',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: primaryText,
              ),
            ),
            subtitle: Text(
              isDark ? 'Göz yormayan koyu tema aktif' : 'Açık tema aktif',
              style: TextStyle(fontSize: 12, color: secondaryText),
            ),
          ),
          Divider(height: 1, color: dividerColor),
          ListTile(
            onTap: () {
              final activeUserId = UserSession.userId.value;
              debugPrint('Profile userId: $activeUserId');
              if (activeUserId == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Lütfen önce giriş yapın.')),
                );
                return;
              }
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DertCoinPage(userId: activeUserId),
                ),
              );
            },
            leading: const Icon(
              Icons.monetization_on_rounded,
              color: Color(0xFF7B82C4),
            ),
            title: Text(
              'DertCoin Cüzdanım',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: primaryText,
              ),
            ),
            subtitle: Text(
              'Aktif gün sayını ve DertCoin bakiyeni görüntüle',
              style: TextStyle(fontSize: 12, color: secondaryText),
            ),
            trailing: Icon(Icons.chevron_right_rounded, color: secondaryText),
          ),
          Divider(height: 1, color: dividerColor),
          ListTile(
            onTap: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const LawPage()));
            },
            leading: const Icon(Icons.gavel_rounded, color: Color(0xFF7B82C4)),
            title: Text(
              'KVKK ve Kullanım Koşulları',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: primaryText,
              ),
            ),
            trailing: Icon(Icons.chevron_right_rounded, color: secondaryText),
          ),
          Divider(height: 1, color: dividerColor),
          ListTile(
            onTap: _confirmLogout,
            leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            title: const Text(
              'Çıkış Yap',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: Colors.redAccent,
              ),
            ),
            subtitle: Text(
              'Oturumu kapat ve giriş ekranına dön',
              style: TextStyle(fontSize: 12, color: secondaryText),
            ),
          ),
        ],
      ),
    );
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
        final Color innerSurface = isDark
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
            : const Color(0xFF3F4270);
        final Color secondaryText = isDark
            ? const Color(0xFFACA7C4)
            : const Color(0xFF7B788E);
        final Color accentColor = isDark
            ? const Color(0xFFC7C2E0)
            : DertBuddyColors.icon;

        return Scaffold(
          backgroundColor: pageBg,
          body: SafeArea(
            child: Column(
              children: [
                TopNavBar(
                  activeTab: ActiveNavTab.profile,
                  onOpenDrawer: widget.onOpenDrawer,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 680),
                        child: Column(
                          children: [
                            _buildHeader(
                              cardSurface: cardSurface,
                              borderColor: borderColor,
                              primaryText: primaryText,
                              accentColor: accentColor,
                            ),
                            const SizedBox(height: 16),
                            _buildTrustAndRatingCard(
                              cardSurface: cardSurface,
                              innerSurface: innerSurface,
                              borderColor: borderColor,
                              primaryText: primaryText,
                              secondaryText: secondaryText,
                            ),
                            const SizedBox(height: 16),
                            _buildAvatarPicker(
                              cardSurface: cardSurface,
                              borderColor: borderColor,
                              primaryText: primaryText,
                            ),
                            const SizedBox(height: 16),
                            _buildSettingsCard(
                              isDark: isDark,
                              cardSurface: cardSurface,
                              borderColor: borderColor,
                              dividerColor: dividerColor,
                              primaryText: primaryText,
                              secondaryText: secondaryText,
                            ),
                          ],
                        ),
                      ),
                    ),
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
