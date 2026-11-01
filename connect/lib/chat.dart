import 'dart:async';

import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import 'theme/theme_scope.dart';
import 'widgets/ambient_background.dart';
import 'widgets/member_avatar.dart';
import 'widgets/theme_toggle.dart';

/// A single message in a group conversation.
class ChatMessage {
  ChatMessage({
    required this.id,
    required this.author,
    required this.text,
    required this.time,
    this.fileName,
    required this.isYou,
  });

  final String id;
  final String author;
  final String text;
  final String time;
  final String? fileName;
  final bool isYou;
}

/// Standalone group chat room with a member sidebar and rich composer.
class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.groupName,
    required this.groupSubject,
    required this.groupId,
    required this.members,
    required this.currentUser,
  });

  final String groupName;
  final String groupSubject;
  final String groupId;
  final List<String> members;
  final String currentUser;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _showEmojiPicker = false;
  String? _attachedFileName;
  String? _typingUser;
  Timer? _typingTimer;
  Timer? _simulationTimer;

  late List<ChatMessage> _messages;

  static const List<String> _emojis = [
    '😀',
    '😄',
    '😁',
    '😂',
    '😊',
    '🙂',
    '😉',
    '😍',
    '🤓',
    '😎',
    '🥳',
    '🤝',
    '👍',
    '🙌',
    '👏',
    '🔥',
    '✨',
    '💯',
    '📚',
    '💡',
    '📝',
    '💻',
    '🚀',
    '🎉',
    '❤️',
    '⭐',
    '🎯',
    '⚡',
    '☕',
    '🧠',
    '🎓',
    '📌',
  ];

  @override
  void initState() {
    super.initState();
    _initMockMessages();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _typingTimer?.cancel();
    _simulationTimer?.cancel();
    super.dispose();
  }

  Color _memberColor(String name) {
    final index = widget.members.indexOf(name);
    const gradients = AppGradients.memberAvatars;
    if (index != -1) return gradients[index % gradients.length].colors.first;
    final hash = name.codeUnits.fold<int>(0, (sum, unit) => sum + unit);
    return gradients[hash % gradients.length].colors.first;
  }

  void _initMockMessages() {
    _messages = [
      ChatMessage(
        id: 'm1',
        author: 'Sara Khan',
        text: 'Hey everyone! Welcome to the study group chat for '
            '${widget.groupName}.',
        time: '10:15 AM',
        isYou: false,
      ),
      ChatMessage(
        id: 'm2',
        author: 'Bilal Ahmed',
        text: 'Hi Sara! Has anyone started reviewing chapter 4 past paper '
            'questions?',
        time: '10:18 AM',
        isYou: false,
      ),
      ChatMessage(
        id: 'm3',
        author: widget.currentUser,
        text: 'Yes, I uploaded the summary notes for usability heuristics '
            'earlier.',
        time: '10:22 AM',
        fileName: 'HCI_Usability_Heuristics_Summary.pdf',
        isYou: true,
      ),
      ChatMessage(
        id: 'm4',
        author: 'Sara Khan',
        text: "Awesome! Thanks for sharing. Let's discuss the heuristics "
            'assignment at 4 PM today.',
        time: '10:25 AM',
        isYou: false,
      ),
    ];
  }

  String _clockNow() {
    final now = DateTime.now();
    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    return '$hour:${now.minute.toString().padLeft(2, '0')} '
        '${now.hour >= 12 ? 'PM' : 'AM'}';
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty && _attachedFileName == null) return;

    setState(() {
      _messages.add(
        ChatMessage(
          id: 'm_${DateTime.now().millisecondsSinceEpoch}',
          author: widget.currentUser,
          text: text,
          time: _clockNow(),
          fileName: _attachedFileName,
          isYou: true,
        ),
      );
      _messageController.clear();
      _attachedFileName = null;
      _showEmojiPicker = false;
    });

    _scrollToBottom();
    _simulatePeerReply();
  }

  void _simulatePeerReply() {
    _simulationTimer?.cancel();
    _typingTimer?.cancel();

    final peerName = widget.members.firstWhere(
      (member) => member != widget.currentUser,
      orElse: () => 'Sara Khan',
    );

    _simulationTimer = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      setState(() => _typingUser = peerName);
      _scrollToBottom();

      _typingTimer = Timer(const Duration(milliseconds: 2400), () {
        if (!mounted) return;
        setState(() {
          _typingUser = null;
          _messages.add(
            ChatMessage(
              id: 'm_reply_${DateTime.now().millisecondsSinceEpoch}',
              author: peerName,
              text: 'Got it! See you at the session 👍',
              time: _clockNow(),
              isYou: false,
            ),
          );
        });
        _scrollToBottom();
      });
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _attachFile() {
    setState(() {
      _attachedFileName = 'Study_Notes_${DateTime.now().second}.pdf';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Attached $_attachedFileName')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = ThemeScope.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AmbientBackground(
        intensity: 0.7,
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1000),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final wide = constraints.maxWidth > 820;

                        return Row(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  Expanded(child: _buildMessages(context)),
                                  if (_typingUser != null)
                                    _TypingIndicator(
                                      name: _typingUser!,
                                      color: _memberColor(_typingUser!),
                                    ),
                                  if (_attachedFileName != null)
                                    _buildAttachmentBanner(context),
                                  if (_showEmojiPicker)
                                    _buildEmojiPicker(context),
                                  _buildComposer(context),
                                ],
                              ),
                            ),
                            if (wide)
                              _MemberSidebar(
                                members: widget.members,
                                currentUser: widget.currentUser,
                                colorFor: _memberColor,
                                memberCount: widget.members.length,
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: MediaQuery.sizeOf(context).width <= 820
          ? FloatingActionButton.small(
              backgroundColor: context.cardColor,
              foregroundColor: context.brandColor,
              elevation: 0,
              tooltip: 'Group members',
              onPressed: () => _showMembersSheet(
                context,
                controller.isDark,
              ),
              child: const Icon(Icons.people_alt_rounded),
            )
          : null,
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: context.cardColor.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: context.borderColor),
        boxShadow: AppShadows.soft(context),
      ),
      child: Row(
        children: [
          _CircleButton(
            icon: Icons.arrow_back_rounded,
            tooltip: 'Back to dashboard',
            onTap: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 10),
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: AppGradients.brand,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.forum_rounded,
              size: 20,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.groupName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        '${widget.groupSubject}  ·  ${widget.members.length} members',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: context.mutedText,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const ThemeToggle(compact: true),
        ],
      ),
    );
  }

  Widget _buildMessages(BuildContext context) {
    if (_messages.isEmpty) {
      return Center(
        child: Text(
          'No messages yet — start the conversation.',
          style: TextStyle(color: context.mutedText, fontSize: 13),
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      itemCount: _messages.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) return const _DayDivider(label: 'Today');
        return _buildMessageBubble(context, _messages[index - 1]);
      },
    );
  }

  Widget _buildMessageBubble(BuildContext context, ChatMessage message) {
    final color = _memberColor(message.author);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment:
            message.isYou ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!message.isYou) ...[
                MemberAvatar(name: message.author, size: 22),
                const SizedBox(width: 7),
              ],
              Text(
                message.isYou ? 'You' : message.author,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: message.isYou ? context.brandColor : color,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                message.time,
                style: TextStyle(fontSize: 9.5, color: context.mutedText),
              ),
            ],
          ),
          const SizedBox(height: 5),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.72,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                gradient: message.isYou ? AppGradients.brand : null,
                color: message.isYou ? null : context.cardColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(message.isYou ? 16 : 4),
                  topRight: Radius.circular(message.isYou ? 4 : 16),
                  bottomLeft: const Radius.circular(16),
                  bottomRight: const Radius.circular(16),
                ),
                border: message.isYou
                    ? null
                    : Border.all(color: context.borderColor),
                boxShadow: message.isYou
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.20),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (message.text.isNotEmpty)
                    Text(
                      message.text,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color:
                            message.isYou ? Colors.white : context.titleColor,
                      ),
                    ),
                  if (message.fileName != null) ...[
                    if (message.text.isNotEmpty) const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: message.isYou
                            ? Colors.white.withValues(alpha: 0.16)
                            : color.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(AppRadii.sm),
                        border: Border.all(
                          color: message.isYou
                              ? Colors.white.withValues(alpha: 0.28)
                              : color.withValues(alpha: 0.24),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.picture_as_pdf_rounded,
                            size: 16,
                            color: message.isYou ? Colors.white : color,
                          ),
                          const SizedBox(width: 7),
                          Flexible(
                            child: Text(
                              message.fileName!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: message.isYou ? Colors.white : color,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttachmentBanner(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: context.brandColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(
          color: context.brandColor.withValues(alpha: 0.24),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.picture_as_pdf_rounded,
            size: 18,
            color: context.brandColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _attachedFileName!,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(99),
            onTap: () => setState(() => _attachedFileName = null),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(
                Icons.close_rounded,
                size: 16,
                color: AppColors.danger,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmojiPicker(BuildContext context) {
    return Container(
      height: 170,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: context.borderColor),
      ),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 8,
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
        ),
        itemCount: _emojis.length,
        itemBuilder: (context, index) {
          final emoji = _emojis[index];
          return InkWell(
            borderRadius: BorderRadius.circular(AppRadii.sm),
            onTap: () => setState(() {
              _messageController.text += emoji;
              _messageController.selection = TextSelection.fromPosition(
                TextPosition(offset: _messageController.text.length),
              );
            }),
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 20)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildComposer(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 14),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: context.borderColor),
        boxShadow: AppShadows.soft(context),
      ),
      child: Row(
        children: [
          _CircleButton(
            icon: _showEmojiPicker
                ? Icons.keyboard_rounded
                : Icons.sentiment_satisfied_alt_rounded,
            tooltip: 'Emoji',
            onTap: () => setState(() => _showEmojiPicker = !_showEmojiPicker),
          ),
          const SizedBox(width: 4),
          _CircleButton(
            icon: Icons.attach_file_rounded,
            tooltip: 'Attach file',
            onTap: _attachFile,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: TextField(
              controller: _messageController,
              onSubmitted: (_) => _sendMessage(),
              textCapitalization: TextCapitalization.sentences,
              style: const TextStyle(fontSize: 13.5),
              decoration: InputDecoration(
                hintText: 'Message ${widget.groupName.split(' ').first}…',
                filled: true,
                fillColor: context.subtleFill.withValues(alpha: 0.6),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  borderSide: BorderSide(color: context.borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  borderSide: BorderSide(
                    color: context.brandColor,
                    width: 1.4,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            borderRadius: BorderRadius.circular(99),
            onTap: _sendMessage,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                gradient: AppGradients.brand,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Icon(
                Icons.send_rounded,
                size: 18,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showMembersSheet(BuildContext context, bool isDark) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: context.borderColor,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                Text(
                  '${widget.members.length} members',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                for (final member in widget.members)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: MemberAvatar(
                      name: member,
                      size: 38,
                      showOnlineDot: true,
                    ),
                    title: Text(
                      member == widget.currentUser ? '$member (You)' : member,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      member == widget.currentUser ? 'Online now' : 'Active',
                      style: TextStyle(
                        fontSize: 11,
                        color: context.mutedText,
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

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: context.subtleFill,
            shape: BoxShape.circle,
            border: Border.all(color: context.borderColor),
          ),
          child: Icon(icon, size: 18, color: context.mutedText),
        ),
      ),
    );
  }
}

class _DayDivider extends StatelessWidget {
  const _DayDivider({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Expanded(child: Divider(color: context.borderColor)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              label.toUpperCase(),
              style: TextStyle(
                fontSize: 9.5,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w700,
                color: context.mutedText,
              ),
            ),
          ),
          Expanded(child: Divider(color: context.borderColor)),
        ],
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator({required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(22, 0, 22, 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _TypingDots(color: color),
          const SizedBox(width: 8),
          Text(
            '$name is typing',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingDots extends StatefulWidget {
  const _TypingDots({required this.color});

  final Color color;

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            final phase = (_controller.value * 3 - index).clamp(0.0, 1.0);
            final opacity =
                0.3 + 0.7 * (phase < 0.5 ? phase * 2 : (1 - phase) * 2);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1.5),
              child: Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: opacity),
                  shape: BoxShape.circle,
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

class _MemberSidebar extends StatelessWidget {
  const _MemberSidebar({
    required this.members,
    required this.currentUser,
    required this.colorFor,
    required this.memberCount,
  });

  final List<String> members;
  final String currentUser;
  final Color Function(String) colorFor;
  final int memberCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 254,
      margin: const EdgeInsets.fromLTRB(0, 8, 16, 14),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.cardColor.withValues(alpha: 0.85),
        borderRadius: AppRadii.card,
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.people_alt_rounded,
                size: 17,
                color: context.brandColor,
              ),
              const SizedBox(width: 7),
              const Text(
                'In this circle',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                '$memberCount',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: context.mutedText,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Divider(color: context.borderColor),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: ListView.builder(
              itemCount: members.length,
              itemBuilder: (context, index) {
                final member = members[index];
                final isYou = member == currentUser;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    children: [
                      MemberAvatar(
                        name: member,
                        size: 32,
                        showOnlineDot: true,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              member,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: colorFor(member),
                              ),
                            ),
                            Text(
                              isYou ? 'You · online' : 'Active now',
                              style: TextStyle(
                                fontSize: 10,
                                color: context.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Divider(color: context.borderColor),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Messages are demo data and stay on this device.',
            style: TextStyle(
              fontSize: 10,
              height: 1.45,
              color: context.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}
