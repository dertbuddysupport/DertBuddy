import 'package:flutter/material.dart';
import 'package:dertbuddy/Screens/category_drawer.dart';
import 'package:dertbuddy/Screens/theme_controller.dart';
import 'package:dertbuddy/Screens/top_nav_bar.dart';

class ChatThread {
  final String id;
  final String partnerName;
  final String handle;
  final String topic;
  final String lastTime;
  final List<ChatMessageItem> messages;

  ChatThread({
    required this.id,
    required this.partnerName,
    required this.handle,
    required this.topic,
    required this.lastTime,
    required this.messages,
  });
}

class ChatMessageItem {
  final String sender;
  final String text;
  final String time;
  final bool isMe;

  const ChatMessageItem({
    required this.sender,
    required this.text,
    required this.time,
    required this.isMe,
  });
}

class MessagesPage extends StatefulWidget {
  final VoidCallback? onOpenDrawer;

  const MessagesPage({super.key, this.onOpenDrawer});

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  final TextEditingController _messageController = TextEditingController();
  String? _selectedTopic;
  String? _activeThreadId;

  final List<ChatThread> _threads = [
    ChatThread(
      id: 'c1',
      partnerName: 'Sessiz Liman',
      handle: '@sessizliman',
      topic: 'İş Stresi',
      lastTime: '14:20',
      messages: [
        const ChatMessageItem(
          sender: 'Sessiz Liman',
          text:
              'Selam, bugün paylaşımda yazdıklarını görünce yazmak istedim. Ben de benzer bir yoğunluktan geçiyorum.',
          time: '14:18',
          isMe: false,
        ),
        const ChatMessageItem(
          sender: 'Yasemin',
          text:
              'Selam, çok teşekkür ederim. Paylaşmak bile biraz hafifletti açıkçası.',
          time: '14:20',
          isMe: true,
        ),
      ],
    ),
    ChatThread(
      id: 'c2',
      partnerName: 'Gece Lambası',
      handle: '@gecelambasi',
      topic: 'Gelecek Kaygısı',
      lastTime: 'Dün',
      messages: [
        const ChatMessageItem(
          sender: 'Gece Lambası',
          text:
              'Her şeyi bir anda çözmek zorunda değiliz gibi geliyor bazen, ne dersin?',
          time: 'Dün',
          isMe: false,
        ),
      ],
    ),
    ChatThread(
      id: 'c3',
      partnerName: 'Ilık Çay',
      handle: '@ilikcay',
      topic: 'Küçük Şeyler',
      lastTime: '2g',
      messages: [
        const ChatMessageItem(
          sender: 'Ilık Çay',
          text:
              'Kırılan bardak için üzgünüm, yenisi mutlaka daha güzel bir anıya eşlik eder :)',
          time: '2g',
          isMe: false,
        ),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    if (_threads.isNotEmpty) {
      _activeThreadId = _threads.first.id;
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage(ChatThread activeThread) {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      activeThread.messages.add(
        ChatMessageItem(
          sender: 'Yasemin',
          text: text,
          time: 'Şimdi',
          isMe: true,
        ),
      );
      _messageController.clear();
    });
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
        final Color inputSurface = isDark
            ? const Color(0xFF262336)
            : DertBuddyColors.feedBg;
        final Color borderColor = isDark
            ? const Color(0xFF34304A)
            : DertBuddyColors.cardBorder;
        final Color dividerColor = isDark
            ? const Color(0xFF2E2B42)
            : DertBuddyColors.divider;
        final Color pillBg = isDark
            ? const Color(0xFF2A273B)
            : DertBuddyColors.cardBg;
        final Color peerBubbleBg = isDark
            ? const Color(0xFF2B283D)
            : DertBuddyColors.cardBg;
        final Color primaryText = isDark
            ? const Color(0xFFF3F2F8)
            : const Color(0xFF23222B);
        final Color secondaryText = isDark
            ? const Color(0xFFACA7C4)
            : const Color(0xFF6E6B7E);
        final Color mutedText = isDark
            ? const Color(0xFF8C87A6)
            : const Color(0xFF8C899E);
        final Color hintText = isDark
            ? const Color(0xFF7C7796)
            : const Color(0xFFA29FB3);
        final Color badgeAccentText = isDark
            ? const Color(0xFFC7C2E0)
            : DertBuddyColors.icon;

        final visibleThreads = _selectedTopic == null
            ? _threads
            : _threads
                  .where(
                    (t) =>
                        t.topic.toLowerCase() == _selectedTopic!.toLowerCase(),
                  )
                  .toList();

        ChatThread? activeThread;
        if (visibleThreads.isNotEmpty) {
          activeThread = visibleThreads.firstWhere(
            (t) => t.id == _activeThreadId,
            orElse: () => visibleThreads.first,
          );
        }

        final isWide = MediaQuery.of(context).size.width >= 760;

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
                activeTab: ActiveNavTab.messages,
                onOpenDrawer: widget.onOpenDrawer,
              ),

              // Orta Mesajlar Alanı
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 920),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: isWide
                          ? Row(
                              children: [
                                SizedBox(
                                  width: 300,
                                  child: _buildThreadListCard(
                                    visibleThreads,
                                    activeThread?.id,
                                    cardSurface: cardSurface,
                                    borderColor: borderColor,
                                    dividerColor: dividerColor,
                                    pillBg: pillBg,
                                    primaryText: primaryText,
                                    secondaryText: secondaryText,
                                    mutedText: mutedText,
                                    badgeAccentText: badgeAccentText,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildChatWindowCard(
                                    activeThread,
                                    cardSurface: cardSurface,
                                    inputSurface: inputSurface,
                                    borderColor: borderColor,
                                    dividerColor: dividerColor,
                                    pillBg: pillBg,
                                    peerBubbleBg: peerBubbleBg,
                                    primaryText: primaryText,
                                    secondaryText: secondaryText,
                                    mutedText: mutedText,
                                    hintText: hintText,
                                    badgeAccentText: badgeAccentText,
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              children: [
                                SizedBox(
                                  height: 150,
                                  child: _buildThreadListCard(
                                    visibleThreads,
                                    activeThread?.id,
                                    cardSurface: cardSurface,
                                    borderColor: borderColor,
                                    dividerColor: dividerColor,
                                    pillBg: pillBg,
                                    primaryText: primaryText,
                                    secondaryText: secondaryText,
                                    mutedText: mutedText,
                                    badgeAccentText: badgeAccentText,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Expanded(
                                  child: _buildChatWindowCard(
                                    activeThread,
                                    cardSurface: cardSurface,
                                    inputSurface: inputSurface,
                                    borderColor: borderColor,
                                    dividerColor: dividerColor,
                                    pillBg: pillBg,
                                    peerBubbleBg: peerBubbleBg,
                                    primaryText: primaryText,
                                    secondaryText: secondaryText,
                                    mutedText: mutedText,
                                    hintText: hintText,
                                    badgeAccentText: badgeAccentText,
                                  ),
                                ),
                              ],
                            ),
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

  Widget _buildThreadListCard(
    List<ChatThread> threads,
    String? selectedId, {
    required Color cardSurface,
    required Color borderColor,
    required Color dividerColor,
    required Color pillBg,
    required Color primaryText,
    required Color secondaryText,
    required Color mutedText,
    required Color badgeAccentText,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Sohbetler',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: primaryText,
                  ),
                ),
                if (_selectedTopic != null)
                  InkWell(
                    onTap: () {
                      setState(() {
                        _selectedTopic = null;
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: pillBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _selectedTopic!,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: badgeAccentText,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.close, size: 13, color: badgeAccentText),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Divider(height: 1, color: dividerColor),
          Expanded(
            child: threads.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Bu konuda aktif sohbet yok.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: mutedText),
                      ),
                    ),
                  )
                : ListView.separated(
                    itemCount: threads.length,
                    separatorBuilder: (_, _) =>
                        Divider(height: 1, color: dividerColor),
                    itemBuilder: (context, index) {
                      final thread = threads[index];
                      final isSelected = thread.id == selectedId;
                      final lastMsg = thread.messages.isNotEmpty
                          ? thread.messages.last.text
                          : 'Henüz mesaj yok';

                      return ListTile(
                        selected: isSelected,
                        selectedTileColor: pillBg.withValues(alpha: 0.7),
                        onTap: () {
                          setState(() {
                            _activeThreadId = thread.id;
                          });
                        },
                        leading: CircleAvatar(
                          backgroundColor: pillBg,
                          child: Text(
                            thread.partnerName.substring(0, 1),
                            style: TextStyle(
                              color: badgeAccentText,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        title: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              thread.partnerName,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: primaryText,
                              ),
                            ),
                            Text(
                              thread.lastTime,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: mutedText,
                              ),
                            ),
                          ],
                        ),
                        subtitle: Text(
                          lastMsg,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: secondaryText,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatWindowCard(
    ChatThread? activeThread, {
    required Color cardSurface,
    required Color inputSurface,
    required Color borderColor,
    required Color dividerColor,
    required Color pillBg,
    required Color peerBubbleBg,
    required Color primaryText,
    required Color secondaryText,
    required Color mutedText,
    required Color hintText,
    required Color badgeAccentText,
  }) {
    if (activeThread == null) {
      return Container(
        decoration: BoxDecoration(
          color: cardSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        child: Center(
          child: Text(
            'Görüntülenecek bir sohbet seçilmedi.',
            style: TextStyle(fontSize: 13.5, color: mutedText),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          // Sohbet Başlığı
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: pillBg,
                  child: Text(
                    activeThread.partnerName.substring(0, 1),
                    style: TextStyle(
                      color: badgeAccentText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activeThread.partnerName,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: primaryText,
                      ),
                    ),
                    Text(
                      '${activeThread.handle} · ${activeThread.topic}',
                      style: TextStyle(fontSize: 12, color: mutedText),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Divider(height: 1, color: dividerColor),

          // Mesaj Balonları
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: activeThread.messages.length,
              itemBuilder: (context, index) {
                final msg = activeThread.messages[index];
                return Align(
                  alignment: msg.isMe
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    constraints: const BoxConstraints(maxWidth: 420),
                    decoration: BoxDecoration(
                      color: msg.isMe ? DertBuddyColors.banner : peerBubbleBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          msg.text,
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.4,
                            color: msg.isMe ? Colors.white : primaryText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          msg.time,
                          style: TextStyle(
                            fontSize: 10.5,
                            color: msg.isMe
                                ? Colors.white.withValues(alpha: 0.8)
                                : secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          Divider(height: 1, color: dividerColor),

          // Mesaj Gönderme Kutusu
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    style: TextStyle(color: primaryText),
                    onSubmitted: (_) => _sendMessage(activeThread),
                    decoration: InputDecoration(
                      hintText: 'Saygı çerçevesinde bir mesaj yaz...',
                      hintStyle: TextStyle(fontSize: 13.5, color: hintText),
                      filled: true,
                      fillColor: inputSurface,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: borderColor),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: borderColor),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(
                          color: DertBuddyColors.icon,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: DertBuddyColors.banner,
                  child: IconButton(
                    onPressed: () => _sendMessage(activeThread),
                    icon: const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
