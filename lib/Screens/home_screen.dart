import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dertbuddy/Screens/top_nav_bar.dart';
import 'package:dertbuddy/Screens/category_drawer.dart';

import 'package:dertbuddy/Screens/avatar_controller.dart';
import 'package:dertbuddy/Screens/dert_post.dart';
import 'package:dertbuddy/Screens/theme_controller.dart';
import 'package:dertbuddy/Screens/user_session.dart';

class _FallbackColors {
  static const feedBg = Color(0xFFF6F5FA);
  static const cardBg = Color(0xFFEDEAF7);
  static const divider = Color(0xFFE5E2F0);
  static const icon = Color(0xFF5D568C);
  static const banner = Color(0xFF6B63A6);
}

class PostApiService {
  static const String baseUrl = 'http://localhost:5005';

  static Future<List<DertPost>> fetchPosts({String? category}) async {
    final uri = Uri.parse('$baseUrl/api/posts').replace(
      queryParameters: (category != null && category.trim().isNotEmpty)
          ? {'category': category.trim()}
          : null,
    );

    final response = await http.get(
      uri,
      headers: {'Accept': 'application/json'},
    );
    if (response.statusCode != 200) {
      throw Exception('Gönderiler alınamadı (${response.statusCode})');
    }

    final decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded.map((item) {
      final map = item as Map<String, dynamic>;
      final authorName = (map['authorName'] as String?)?.trim();
      final cleanAuthor = (authorName == null || authorName.isEmpty)
          ? 'Kullanıcı'
          : authorName;
      final isAnonymous = map['isAnonymous'] == true;
      final handle = isAnonymous
          ? '@anonim'
          : '@${cleanAuthor.toLowerCase().replaceAll(RegExp(r'[^a-z0-9ğüşıöç]'), '')}';

      final createdAtRaw = map['createdAt'] as String?;
      final createdAt = createdAtRaw != null
          ? DateTime.tryParse(createdAtRaw)?.toLocal()
          : null;

      return DertPost(
        id: (map['id'] ?? '').toString(),
        author: cleanAuthor,
        handle: handle == '@' ? '@dertbuddy' : handle,
        category: (map['category'] as String?)?.trim().isNotEmpty == true
            ? (map['category'] as String).trim()
            : 'Genel',
        timeAgo: _formatTimeAgo(createdAt),
        content: (map['content'] as String?) ?? '',
        supportCount: 0,
        respectCount: 0,
        neutralCount: 0,
        commentCount: 0,
      );
    }).toList();
  }

  static Future<void> createPost({
    required int userId,
    required String content,
    required String category,
    bool isAnonymous = false,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/posts'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'userId': userId,
        'content': content,
        'category': category,
        'isAnonymous': isAnonymous,
      }),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Gönderi paylaşılamadı (${response.statusCode})');
    }
  }

  static Future<Map<String, dynamic>> updatePost({
    required int postId,
    required int userId,
    required String content,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/posts/$postId'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({'userId': userId, 'content': content}),
    );

    if (response.statusCode != 200) {
      throw Exception('Gönderi güncellenemedi (${response.statusCode})');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<void> deletePost({
    required int postId,
    required int userId,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/api/posts/$postId',
    ).replace(queryParameters: {'userId': userId.toString()});

    final response = await http.delete(
      uri,
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Gönderi silinemedi (${response.statusCode})');
    }
  }

  static String _formatTimeAgo(DateTime? dt) {
    if (dt == null) return 'Şimdi';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Şimdi';
    if (diff.inMinutes < 60) return '${diff.inMinutes}d';
    if (diff.inHours < 24) return '${diff.inHours}s';
    return '${diff.inDays}g';
  }
}

class HomeScreen extends StatefulWidget {
  final bool showTourOnStart;

  const HomeScreen({super.key, this.showTourOnStart = false});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const String _tourSeenKey = 'has_seen_intro_tour';

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _postController = TextEditingController();

  static const List<String> _availableCategories = [
    'Genel',
    'İş Stresi',
    'Gelecek Kaygısı',
    'Küçük Şeyler',
    'Borç & Bütçe',
    'İlişkiler',
    'Aile',
    'Yalnızlık',
    'Uyku & Sağlık',
    'Kariyer',
    'Eğitim',
    'Kimlik & Benlik',
  ];

  String? _selectedSubCategory;
  String _newPostCategory = 'Genel';
  bool _isTypingPost = false;
  bool _isLoadingPosts = false;
  bool _isPublishingPost = false;
  String? _postsError;

  final List<DertPost> _posts = [];

  @override
  void initState() {
    super.initState();
    if (widget.showTourOnStart) {
      _markTourSeen();
    }
    _loadPosts();
  }

  Future<void> _markTourSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_tourSeenKey, true);
  }

  Future<void> _loadPosts() async {
    setState(() {
      _isLoadingPosts = true;
      _postsError = null;
    });

    try {
      final posts = await PostApiService.fetchPosts(
        category: _selectedSubCategory,
      );
      if (!mounted) return;
      setState(() {
        _posts
          ..clear()
          ..addAll(posts);
        _isLoadingPosts = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingPosts = false;
        _postsError = 'Akış yüklenemedi: $e';
      });
    }
  }

  @override
  void dispose() {
    _postController.dispose();
    super.dispose();
  }

  String _formatHashtag(String raw) {
    final cleaned = raw.trim().replaceAll('#', '');
    if (cleaned.isEmpty) return '';
    final words = cleaned
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty && w != '&')
        .map((word) {
          final lower = word.toLowerCase();
          return lower[0].toUpperCase() + lower.substring(1);
        })
        .join();
    return '#$words';
  }

  int _resolveCurrentUserId() {
    final dynamic session = UserSession;
    try {
      final raw = session.userId;
      final value = raw is ValueNotifier ? raw.value : raw;
      if (value is int && value > 0) return value;
      if (value is String) {
        final parsed = int.tryParse(value);
        if (parsed != null && parsed > 0) return parsed;
      }
    } catch (_) {}
    return 2;
  }

  Future<void> _publishPost() async {
    if (_isPublishingPost) return;
    final text = _postController.text.trim();
    if (text.isEmpty) return;

    setState(() => _isPublishingPost = true);

    try {
      await PostApiService.createPost(
        userId: _resolveCurrentUserId(),
        content: text,
        category: _selectedSubCategory ?? _newPostCategory,
        isAnonymous: false,
      );
      if (!mounted) return;
      _postController.clear();
      setState(() {
        _isTypingPost = false;
        _isPublishingPost = false;
      });
      await _loadPosts();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isPublishingPost = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Paylaşım başarısız: $e')));
    }
  }

  Future<void> _editPost(DertPost post) async {
    final controller = TextEditingController(text: post.content);
    final newContent = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Gönderiyi Düzenle'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (newContent == null || newContent.isEmpty) return;

    try {
      final updated = await PostApiService.updatePost(
        postId: int.parse(post.id),
        userId: _resolveCurrentUserId(),
        content: newContent,
      );
      if (!mounted) return;
      setState(() {
        post.content = (updated['content'] ?? newContent).toString();
        post.isEdited = true;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Düzenleme başarısız: $e')));
    }
  }

  Future<void> _deletePost(DertPost post) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Gönderiyi Sil'),
        content: const Text('Bu gönderiyi silmek istediğine emin misin?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await PostApiService.deletePost(
        postId: int.parse(post.id),
        userId: _resolveCurrentUserId(),
      );
      if (!mounted) return;
      setState(() => _posts.removeWhere((p) => p.id == post.id));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Silme başarısız: $e')));
    }
  }

  void _clearReactions(DertPost post) {
    if (post.isSupported) {
      post.isSupported = false;
      post.supportCount = (post.supportCount - 1).clamp(0, 999999);
    }
    if (post.isRespected) {
      post.isRespected = false;
      post.respectCount = (post.respectCount - 1).clamp(0, 999999);
    }
    if (post.isNeutral) {
      post.isNeutral = false;
      post.neutralCount = (post.neutralCount - 1).clamp(0, 999999);
    }
  }

  void _onSelectSupport(DertPost post) {
    if (post.isSupported) return;
    setState(() {
      _clearReactions(post);
      post.isSupported = true;
      post.supportCount += 1;
    });
  }

  void _onSelectRespect(DertPost post) {
    if (post.isRespected) return;
    setState(() {
      _clearReactions(post);
      post.isRespected = true;
      post.respectCount += 1;
    });
  }

  void _onSelectNeutral(DertPost post) {
    if (post.isNeutral) return;
    setState(() {
      _clearReactions(post);
      post.isNeutral = true;
      post.neutralCount += 1;
    });
  }

  Widget _buildPostMenu(DertPost post, Color iconColor) {
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_horiz_rounded, color: iconColor),
      onSelected: (value) {
        if (value == 'edit') _editPost(post);
        if (value == 'delete') _deletePost(post);
      },
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'edit', child: Text('Düzenle')),
        PopupMenuItem(value: 'delete', child: Text('Sil')),
      ],
    );
  }

  Widget _buildPostCard(
    DertPost post, {
    required bool isDark,
    required Color cardSurface,
    required Color pillBg,
    required Color dividerColor,
    required Color primaryText,
    required Color secondaryText,
    required Color mutedText,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: cardSurface,
        border: Border(bottom: BorderSide(color: dividerColor)),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const UserAvatarBadge(radius: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        children: [
                          Text(
                            post.author,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: primaryText,
                            ),
                          ),
                          Text(
                            '${post.handle} · ${post.timeAgo}',
                            style: TextStyle(fontSize: 12.5, color: mutedText),
                          ),
                          if (post.isEdited)
                            Text(
                              '(düzenlendi)',
                              style: TextStyle(
                                fontSize: 12,
                                fontStyle: FontStyle.italic,
                                color: secondaryText,
                              ),
                            ),
                        ],
                      ),
                    ),
                    _buildPostMenu(post, mutedText),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  post.content,
                  style: TextStyle(
                    fontSize: 14.5,
                    height: 1.45,
                    color: primaryText,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: pillBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    _formatHashtag(post.category),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? const Color(0xFFC7C2E0)
                          : _FallbackColors.icon,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    ActionChip(
                      avatar: const Icon(Icons.favorite_border, size: 16),
                      label: Text('Yanındayım ${post.supportCount}'),
                      onPressed: () => _onSelectSupport(post),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.thumb_up_outlined, size: 16),
                      label: Text('Saygı Duyuyorum ${post.respectCount}'),
                      onPressed: () => _onSelectRespect(post),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.sentiment_neutral, size: 16),
                      label: Text('Ne Nalına Ne Mıhına ${post.neutralCount}'),
                      onPressed: () => _onSelectNeutral(post),
                    ),
                  ],
                ),
              ],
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
            : _FallbackColors.feedBg;
        final Color feedSurface = isDark
            ? const Color(0xFF1B1926)
            : Colors.white;
        final Color cardSurface = isDark
            ? const Color(0xFF1E1C2A)
            : Colors.white;
        final Color pillBg = isDark
            ? const Color(0xFF2A273B)
            : _FallbackColors.cardBg;
        final Color dividerColor = isDark
            ? const Color(0xFF2E2B42)
            : _FallbackColors.divider;
        final Color titleColor = isDark
            ? const Color(0xFFBDB8E8)
            : const Color(0xFF4A4478);
        final Color primaryText = isDark
            ? const Color(0xFFF3F2F8)
            : const Color(0xFF23222B);
        final Color secondaryText = isDark
            ? const Color(0xFFACA7C4)
            : const Color(0xFF7B788E);
        final Color mutedText = isDark
            ? const Color(0xFF8C87A6)
            : const Color(0xFF8C899E);
        final Color hintText = isDark
            ? const Color(0xFF7C7796)
            : const Color(0xFFA29FB3);

        final visiblePosts = _selectedSubCategory == null
            ? _posts
            : _posts.where((p) => p.category == _selectedSubCategory).toList();

        final activeComposerCategory = _selectedSubCategory ?? _newPostCategory;
        final categoryOptions = <String>{
          ..._availableCategories,
          ?_selectedSubCategory,
          _newPostCategory,
        }.toList();

        final centerFeed = ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Container(
            decoration: BoxDecoration(
              color: feedSurface,
              border: Border.symmetric(
                vertical: BorderSide(color: dividerColor),
              ),
            ),
            child: RefreshIndicator(
              onRefresh: _loadPosts,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                    child: Column(
                      children: [
                        Text(
                          'Dertler Derya Olmuş :)',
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
                          'Saygı çerçevesinde içini dök, yalnız olmadığını hisset.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: secondaryText,
                          ),
                        ),
                        if (_selectedSubCategory != null) ...[
                          const SizedBox(height: 10),
                          Chip(
                            label: Text(_selectedSubCategory!),
                            backgroundColor: pillBg,
                            deleteIcon: const Icon(Icons.close, size: 16),
                            onDeleted: () {
                              setState(() => _selectedSubCategory = null);
                              _loadPosts();
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  Divider(height: 1, color: dividerColor),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const UserAvatarBadge(radius: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextField(
                                controller: _postController,
                                maxLines: 3,
                                minLines: 2,
                                maxLength: 280,
                                style: TextStyle(color: primaryText),
                                onChanged: (value) {
                                  final hasText = value.trim().isNotEmpty;
                                  if (hasText != _isTypingPost) {
                                    setState(() => _isTypingPost = hasText);
                                  }
                                },
                                decoration: InputDecoration(
                                  hintText:
                                      'Aklından neler geçiyor? Saygı çerçevesinde paylaş...',
                                  hintStyle: TextStyle(
                                    color: hintText,
                                    fontSize: 14.5,
                                  ),
                                  border: InputBorder.none,
                                  counterStyle: TextStyle(
                                    fontSize: 11,
                                    color: hintText,
                                  ),
                                ),
                              ),
                              if (_isTypingPost)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 6,
                                    bottom: 10,
                                  ),
                                  child: DropdownButton<String>(
                                    value: activeComposerCategory,
                                    isExpanded: true,
                                    dropdownColor: cardSurface,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: primaryText,
                                    ),
                                    items: categoryOptions
                                        .map(
                                          (cat) => DropdownMenuItem<String>(
                                            value: cat,
                                            child: Text(cat),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (selected) {
                                      if (selected == null) return;
                                      final shouldReload =
                                          _selectedSubCategory != null;
                                      setState(() {
                                        _newPostCategory = selected;
                                        if (shouldReload) {
                                          _selectedSubCategory = selected;
                                        }
                                      });
                                      if (shouldReload) _loadPosts();
                                    },
                                  ),
                                ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _formatHashtag(activeComposerCategory),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? const Color(0xFFC7C2E0)
                                          : _FallbackColors.icon,
                                    ),
                                  ),
                                  ElevatedButton(
                                    onPressed: _isPublishingPost
                                        ? null
                                        : _publishPost,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _FallbackColors.banner,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                    ),
                                    child: _isPublishingPost
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Text('Paylaş'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: dividerColor),
                  if (_isLoadingPosts)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_postsError != null)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Text(
                            _postsError!,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: secondaryText),
                          ),
                          TextButton(
                            onPressed: _loadPosts,
                            child: const Text('Tekrar dene'),
                          ),
                        ],
                      ),
                    )
                  else if (visiblePosts.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        'Henüz gönderi yok.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: secondaryText),
                      ),
                    )
                  else
                    ...visiblePosts.map(
                      (post) => _buildPostCard(
                        post,
                        isDark: isDark,
                        cardSurface: cardSurface,
                        pillBg: pillBg,
                        dividerColor: dividerColor,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        mutedText: mutedText,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: pageBg,
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(56),
            child: TopNavBar(
              activeTab: ActiveNavTab.home,
              onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer(),
            ),
          ),
          drawer: const CategoryDrawer(),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final Map<String, int> categoryCounts = {};
                for (final post in _posts) {
                  categoryCounts[post.category] =
                      (categoryCounts[post.category] ?? 0) + 1;
                }
                final topCategories = categoryCounts.entries.toList()
                  ..sort((a, b) => b.value.compareTo(a.value));

                final trendingSidebar = Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: dividerColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'En Çok Konuşulanlar',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: primaryText,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: pillBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'TOP 10',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Kategorilere göre en aktif başlıklar',
                        style: TextStyle(fontSize: 12, color: secondaryText),
                      ),
                      const SizedBox(height: 14),
                      if (topCategories.isEmpty)
                        Text(
                          'Henüz başlık verisi yok.',
                          style: TextStyle(fontSize: 12.5, color: mutedText),
                        )
                      else
                        ...topCategories.take(10).toList().asMap().entries.map((
                          entry,
                        ) {
                          final idx = entry.key + 1;
                          final cat = entry.value.key;
                          final count = entry.value.value;
                          final tag = _formatHashtag(cat);
                          return InkWell(
                            onTap: () {
                              setState(() => _selectedSubCategory = cat);
                              _loadPosts();
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 22,
                                    child: Text(
                                      '$idx',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: mutedText,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          tag,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: primaryText,
                                          ),
                                        ),
                                        Text(
                                          '$count paylaşım',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: secondaryText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right,
                                    size: 18,
                                    color: mutedText,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                );

                if (constraints.maxWidth < 1040) {
                  return Align(
                    alignment: Alignment.topCenter,
                    child: centerFeed,
                  );
                }

                final double feedHeight = (constraints.maxHeight - 40).clamp(
                  240.0,
                  double.infinity,
                );

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: SizedBox(
                          width: 680,
                          height: feedHeight,
                          child: centerFeed,
                        ),
                      ),
                      const SizedBox(width: 24),
                      SizedBox(
                        width: 290,
                        height: feedHeight,
                        child: SingleChildScrollView(child: trendingSidebar),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
