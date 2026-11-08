import 'package:flutter/material.dart';

import 'chat.dart';
import 'login_screen.dart';
import 'models/study_group.dart';
import 'widgets/empty_state.dart';
import 'widgets/fade_slide_in.dart';
import 'widgets/gradient_button.dart';
import 'widgets/group_card.dart';
import 'widgets/member_avatar.dart';
import 'widgets/section_header.dart';
import 'widgets/stats_widgets.dart';
import 'theme/app_theme.dart';
import 'theme/theme_scope.dart';
import 'widgets/ambient_background.dart';
import 'widgets/brand_mark.dart';
import 'widgets/create_group_panel.dart';
import 'widgets/theme_toggle.dart';

void main() {
  runApp(const ConnectApp());
}

/// Root widget for the Connect App
class ConnectApp extends StatefulWidget {
  const ConnectApp({super.key});

  @override
  State<ConnectApp> createState() => _ConnectAppState();
}

class _ConnectAppState extends State<ConnectApp> {
  final ThemeController _themeController = ThemeController();

  @override
  void dispose() {
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
      controller: _themeController,
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: _themeController,
        builder: (context, currentMode, _) {
          return MaterialApp(
            title: 'Connect — Peer Study Groups',
            debugShowCheckedModeBanner: false,
            themeMode: currentMode,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            home: const LoginScreen(),
          );
        },
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// DATA MODELS
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// MAIN DASHBOARD SCREEN (INDEX FRONTEND)
// -----------------------------------------------------------------------------

class IndexDashboardScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  /// When true the dashboard runs in read-only guest mode: groups can be
  /// browsed, but joining, creating and chatting all require a sign-in.
  final bool isGuest;

  const IndexDashboardScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    this.isGuest = false,
  });

  @override
  State<IndexDashboardScreen> createState() => _IndexDashboardScreenState();
}

class _IndexDashboardScreenState extends State<IndexDashboardScreen> {
  // Current logged in user (Mock Frontend State)
  static const String _signedInUser = "Alex Mercer";

  /// Guests browse without an account, so membership checks never match.
  String get currentUser => widget.isGuest ? 'Guest' : _signedInUser;
  int _activeTab =
      0; // 0: Browse, 1: Create, 2: My Groups, 3: Overview, 4: Admin
  String _searchQuery = "";
  String _selectedDepartment = "All";

  // Form Controllers
  final _nameController = TextEditingController();
  final _subjectController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _createFormKey = GlobalKey<FormState>();
  String _formDept = 'Software Engineering';
  int _formMaxMembers = 6;
  DateTime? _formSessionDate;
  DateTime? _formExpiryDate;

  // Departments List
  static const List<String> _departments = [
    "All",
    "Software Engineering",
    "Computer Science",
    "Electrical Engineering",
    "Business Administration",
    "Data Science",
    "Cybersecurity",
    "Other",
  ];

  // In-Memory Mock Study Groups
  late List<StudyGroup> _groups;
  late List<JoinRequest> _joinRequests;

  @override
  void initState() {
    super.initState();
    _initMockData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _subjectController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _initMockData() {
    _groups = [
      StudyGroup(
        id: "g1",
        name: "HCI Final Exam Study Sprint",
        subject: "Human Computer Interaction",
        department: "Software Engineering",
        maxMembers: 6,
        members: ["Alex Mercer", "Sara Khan", "Bilal Ahmed"],
        createdBy: "Alex Mercer",
        sessionDate: "2026-10-15",
        expiryDate: "2026-10-14",
        location: "Central Library Room 3",
        description:
            "Focusing on usability heuristics, design patterns, and exam past papers.",
      ),
      StudyGroup(
        id: "g2",
        name: "Data Structures Algorithms Practice",
        subject: "Data Structures & Algorithms",
        department: "Computer Science",
        maxMembers: 5,
        members: ["Zohaib Hassan", "Usman Ali"],
        createdBy: "Zohaib Hassan",
        sessionDate: "2026-10-18",
        expiryDate: "2026-10-17",
        location: "Discord Voice Channel",
        description:
            "Solving LeetCode medium problems and trees/graphs dynamic programming.",
      ),
      StudyGroup(
        id: "g3",
        name: "Cybersecurity Lab Fundamentals",
        subject: "Network Security & Cryptography",
        department: "Cybersecurity",
        maxMembers: 4,
        members: ["Hamza Tariq", "Alex Mercer", "Ayesha Malik", "Zainab Shah"],
        createdBy: "Hamza Tariq",
        sessionDate: "2026-10-20",
        expiryDate: "2026-10-19",
        location: "CS Lab 2",
        description:
            "Hands-on packet analysis with Wireshark and symmetric encryption tasks.",
      ),
    ];

    _joinRequests = [
      JoinRequest(
        id: "req1",
        groupId: "g1",
        groupName: "HCI Final Exam Study Sprint",
        userName: "Omer Farooq",
        userEmail: "omer@example.com",
      ),
    ];
  }

  void _showToast(
    String message, {
    IconData icon = Icons.check_circle_rounded,
    Color? color,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, size: 18, color: color ?? AppColors.success),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }

  void _toggleJoinGroup(StudyGroup group) {
    if (widget.isGuest) {
      _promptSignIn(group);
      return;
    }

    if (group.isMember(currentUser)) {
      _leaveGroup(group);
      return;
    }

    setState(() {
      if (group.members.length < group.maxMembers) {
        group.members.add(currentUser);
        _showToast(
          'Joined ${group.name} — say hi in the chat!',
          icon: Icons.celebration_rounded,
        );
      } else {
        _showToast(
          'This circle is already full',
          icon: Icons.lock_outline_rounded,
          color: AppColors.warning,
        );
      }
    });
  }

  /// Leaving is for members only: whoever started the circle deletes it
  /// instead. If the leader ever is the one removed, the member who joined
  /// next takes over so the circle is never left without an owner.
  void _leaveGroup(StudyGroup group) {
    if (widget.isGuest) {
      _promptSignIn(group);
      return;
    }

    if (group.isCreator(currentUser)) {
      _showToast(
        'You lead this circle — delete it instead of leaving.',
        icon: Icons.info_outline_rounded,
        color: AppColors.warning,
      );
      return;
    }

    setState(() {
      final successor = group.removeMember(currentUser);
      if (successor != null) {
        _showToast(
          'Left ${group.name} — $successor is now the admin.',
          icon: Icons.logout_rounded,
          color: AppColors.warning,
        );
      } else {
        _showToast(
          'Left ${group.name}',
          icon: Icons.logout_rounded,
          color: AppColors.warning,
        );
      }
    });
  }

  void _createGroup() {
    if (!(_createFormKey.currentState?.validate() ?? false)) {
      _showToast('Please fill in the required fields');
      return;
    }

    final newGroup = StudyGroup(
      id: "g_${DateTime.now().millisecondsSinceEpoch}",
      name: _nameController.text.trim(),
      subject: _subjectController.text.trim(),
      department: _formDept,
      maxMembers: _formMaxMembers,
      members: [currentUser],
      createdBy: currentUser,
      sessionDate: _formSessionDate != null
          ? "${_formSessionDate!.year}-${_formSessionDate!.month.toString().padLeft(2, '0')}-${_formSessionDate!.day.toString().padLeft(2, '0')}"
          : "TBD",
      expiryDate: _formExpiryDate != null
          ? "${_formExpiryDate!.year}-${_formExpiryDate!.month.toString().padLeft(2, '0')}-${_formExpiryDate!.day.toString().padLeft(2, '0')}"
          : "N/A",
      location: _locationController.text.trim().isEmpty
          ? "Online"
          : _locationController.text.trim(),
      description: _descriptionController.text.trim(),
    );

    setState(() {
      _groups.insert(0, newGroup);
      _activeTab = 0; // Switch to Browse
    });

    _clearForm();
    _showToast(
      '“${newGroup.name}” is live — share it to fill the seats.',
      icon: Icons.rocket_launch_rounded,
    );
  }

  void _clearForm() {
    _nameController.clear();
    _subjectController.clear();
    _locationController.clear();
    _descriptionController.clear();
    _createFormKey.currentState?.reset();
    setState(() {
      _formDept = 'Software Engineering';
      _formMaxMembers = 6;
      _formSessionDate = null;
      _formExpiryDate = null;
    });
  }

  String _prettyDate(DateTime? date) {
    if (date == null) return 'Pick a date';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _pickDate({required bool session}) async {
    final now = DateTime.now();
    final initial = session
        ? (_formSessionDate ?? now.add(const Duration(days: 3)))
        : (_formExpiryDate ?? now.add(const Duration(days: 2)));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      helpText: session ? 'Session date' : 'Join deadline',
    );
    if (picked == null) return;
    setState(() {
      if (session) {
        _formSessionDate = picked;
      } else {
        _formExpiryDate = picked;
      }
    });
  }

  Future<void> _deleteGroup(StudyGroup group) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.danger.withValues(alpha: 0.10),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.delete_forever_rounded,
            color: AppColors.danger,
            size: 24,
          ),
        ),
        title: const Text('Delete study circle?'),
        content: Text(
          '“${group.name}” and its chat will be removed for all '
          '${group.members.length} member${group.members.length == 1 ? '' : 's'}. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep group'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete group'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _groups.removeWhere((item) => item.id == group.id);
      _joinRequests.removeWhere((request) => request.groupId == group.id);
      if (_activeTab == 2 &&
          !_groups.any((g) => g.members.contains(currentUser))) {
        _activeTab = 0;
      }
    });

    _showToast(
      '“${group.name}” deleted',
      icon: Icons.delete_outline_rounded,
      color: AppColors.danger,
    );
  }

  Widget _buildActiveTab() {
    if (widget.isGuest && _activeTab != 0) return _buildSignInGate();

    switch (_activeTab) {
      case 1:
        return _buildCreateTab();
      case 2:
        return _buildMyGroupsTab();
      case 3:
        return _buildOverviewTab();
      case 4:
        return _buildAdminTab();
      case 0:
      default:
        return _buildBrowseTab();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AmbientBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1040),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FadeSlideIn(child: _buildHeader(isDark)),
                    const SizedBox(height: 20),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 80),
                      child: _buildGreetingHero(isDark),
                    ),
                    const SizedBox(height: 22),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 150),
                      child: _buildCategoryNav(isDark),
                    ),
                    const SizedBox(height: 24),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 220),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        switchInCurve: Curves.easeOut,
                        switchOutCurve: Curves.easeIn,
                        transitionBuilder: (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.02),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                        child: KeyedSubtree(
                          key: ValueKey<int>(_activeTab),
                          child: _buildActiveTab(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // HEADER & GREETING
  // ---------------------------------------------------------------------------

  Widget _buildHeader(bool isDark) {
    if (widget.isGuest) return _buildGuestHeader();

    final showName = MediaQuery.sizeOf(context).width > 520;

    return Row(
      children: [
        const Expanded(
          child: BrandMark(
            size: 40,
            showWordmark: true,
            tagline: 'Study circles, connected',
          ),
        ),
        const ThemeToggle(compact: true),
        const SizedBox(width: 10),
        if (showName) ...[
          Container(
            padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
            decoration: BoxDecoration(
              color: context.cardColor,
              borderRadius: BorderRadius.circular(AppRadii.pill),
              border: Border.all(color: context.borderColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: AppGradients.brand,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    currentUser.substring(0, 1),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  currentUser.split(' ').first,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
        ],
        Tooltip(
          message: 'Sign out',
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            onTap: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: context.subtleFill,
                shape: BoxShape.circle,
                border: Border.all(color: context.borderColor),
              ),
              child: const Icon(
                Icons.logout_rounded,
                size: 18,
                color: AppColors.danger,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGuestHeader() {
    final showLabel = MediaQuery.sizeOf(context).width > 520;

    return Row(
      children: [
        const Expanded(
          child: BrandMark(
            size: 40,
            showWordmark: true,
            tagline: 'Browsing as a guest',
          ),
        ),
        const ThemeToggle(compact: true),
        const SizedBox(width: 10),
        if (showLabel) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppRadii.pill),
              border: Border.all(
                color: AppColors.warning.withValues(alpha: 0.26),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.visibility_outlined,
                  size: 14,
                  color: AppColors.warning,
                ),
                SizedBox(width: 6),
                Text(
                  'Read-only preview',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.warning,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
        ],
        GradientButton(
          label: 'Sign in',
          icon: Icons.login_rounded,
          height: 40,
          expand: false,
          onPressed: _goToSignIn,
        ),
      ],
    );
  }

  void _goToSignIn() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Widget _buildGreetingHero(bool isDark) {
    final totalMembers =
        _groups.fold<int>(0, (sum, group) => sum + group.members.length);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppGradients.hero,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDeep.withValues(alpha: 0.32),
            blurRadius: 32,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -40,
            top: -60,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.14),
                    Colors.white.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: 110,
            bottom: -50,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.08),
                    Colors.white.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth > 640;
              final copy = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Text(
                      widget.isGuest
                          ? 'Browsing as a guest'
                          : '$_greeting, ${currentUser.split(' ').first}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.92),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Ready for the next\nstudy sprint?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      height: 1.16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.isGuest
                        ? '${_groups.length} study circles are open right now. Look around freely — '
                            'sign in when you want to claim a seat, start your own or open the chat.'
                        : 'You have ${_groups.length} circles, $totalMembers classmates and '
                            '${_joinRequests.length} request${_joinRequests.length == 1 ? '' : 's'} waiting for you.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.74),
                      fontSize: 13.5,
                      height: 1.5,
                    ),
                  ),
                ],
              );

              final stats = Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: wide ? WrapAlignment.end : WrapAlignment.start,
                children: [
                  _heroStat(
                      Icons.groups_2_rounded, '${_groups.length}', 'Groups'),
                  _heroStat(
                      Icons.people_alt_rounded, '$totalMembers', 'Members'),
                  _heroStat(
                    Icons.pending_actions_rounded,
                    '${_joinRequests.length}',
                    'Requests',
                  ),
                ],
              );

              if (!wide) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [copy, const SizedBox(height: 18), stats],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: copy),
                  const SizedBox(width: 20),
                  stats,
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _heroStat(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white.withValues(alpha: 0.82)),
          const SizedBox(width: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.68),
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // CATEGORY NAVIGATION
  // ---------------------------------------------------------------------------

  Widget _buildCategoryNav(bool isDark) {
    const categories = [
      (Icons.search_rounded, 'Browse Groups'),
      (Icons.add_circle_outline_rounded, 'Create Group'),
      (Icons.bookmark_rounded, 'My Groups'),
      (Icons.insights_rounded, 'Overview'),
      (Icons.admin_panel_settings_rounded, 'Admin Panel'),
    ];

    final myGroups =
        _groups.where((g) => g.members.contains(currentUser)).length;
    final badges = [null, null, '$myGroups', null, '${_joinRequests.length}'];

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;

        final tabs = List.generate(categories.length, (index) {
          final (icon, label) = categories[index];
          final isActive = _activeTab == index;
          final locked = widget.isGuest && index != 0;
          final badge = badges[index];

          return _NavTab(
            icon: icon,
            label: label,
            badge: locked ? null : badge,
            locked: locked,
            isActive: isActive,
            expanded: wide,
            onTap: () => setState(() => _activeTab = index),
          );
        });

        if (!wide) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  for (var i = 0; i < tabs.length; i++) ...[
                    tabs[i],
                    if (i != tabs.length - 1) const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          );
        }

        return Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: context.cardColor.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(color: context.borderColor),
            boxShadow: AppShadows.soft(context),
          ),
          child: Row(
            children: [
              for (var i = 0; i < tabs.length; i++) ...[
                Expanded(child: tabs[i]),
                if (i != tabs.length - 1) const SizedBox(width: 4),
              ],
            ],
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // GUEST GATE
  // ---------------------------------------------------------------------------

  Widget _buildSignInGate() {
    final (icon, label, description) = switch (_activeTab) {
      1 => (
          Icons.add_circle_outline_rounded,
          'Sign in to start a circle',
          'Creating a group needs a student account so members know who is leading the session.',
        ),
      2 => (
          Icons.bookmark_rounded,
          'Sign in to see your circles',
          'Your joined and led groups, their schedule and their chats live behind your account.',
        ),
      3 => (
          Icons.insights_rounded,
          'Sign in to track your activity',
          'Your personal stats, department mix and upcoming sessions appear once you join.',
        ),
      _ => (
          Icons.admin_panel_settings_rounded,
          'Sign in to manage requests',
          'Join requests for the circles you lead can only be reviewed by their owner.',
        ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: AppRadii.card,
        border: Border.all(color: context.borderColor),
        boxShadow: AppShadows.soft(context),
      ),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: AppGradients.brand,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, size: 26, color: Colors.white),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.55,
                color: context.mutedText,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              GradientButton(
                label: 'Sign in',
                icon: Icons.login_rounded,
                height: 46,
                expand: false,
                onPressed: _goToSignIn,
              ),
              OutlinedButton.icon(
                onPressed: () => setState(() => _activeTab = 0),
                icon: const Icon(Icons.arrow_back_rounded, size: 17),
                label: const Text('Back to browsing'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Browsing, searching and filtering stay open to everyone.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: context.mutedText),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 1: BROWSE GROUPS
  // ---------------------------------------------------------------------------

  Widget _buildBrowseTab() {
    final filtered = _groups.where((g) {
      final matchesDept =
          _selectedDepartment == 'All' || g.department == _selectedDepartment;
      final query = _searchQuery.toLowerCase();
      final matchesSearch = query.isEmpty ||
          g.name.toLowerCase().contains(query) ||
          g.subject.toLowerCase().contains(query) ||
          g.department.toLowerCase().contains(query);
      return matchesDept && matchesSearch;
    }).toList();

    final hasFilters =
        _selectedDepartment != 'All' || _searchQuery.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          icon: Icons.explore_rounded,
          title: 'Discover study circles',
          subtitle: widget.isGuest
              ? 'Preview any circle below. Sign in when you are ready to claim a seat.'
              : 'Join a group that matches your course and schedule.',
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              color: context.brandColor.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(AppRadii.pill),
              border: Border.all(
                color: context.brandColor.withValues(alpha: 0.18),
              ),
            ),
            child: Text(
              '${filtered.length} result${filtered.length == 1 ? '' : 's'}',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: context.brandColor,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          onChanged: (value) => setState(() => _searchQuery = value),
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText: 'Search subject, topic or department…',
            prefixIcon: const Icon(Icons.search_rounded, size: 20),
            suffixIcon: _searchQuery.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: () => setState(() => _searchQuery = ''),
                  ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              for (var i = 0; i < _departments.length; i++) ...[
                _DeptFilter(
                  label: _departments[i],
                  count: _departments[i] == 'All'
                      ? _groups.length
                      : _groups
                          .where((g) => g.department == _departments[i])
                          .length,
                  selected: _selectedDepartment == _departments[i],
                  onTap: () => setState(
                    () => _selectedDepartment = _departments[i],
                  ),
                ),
                if (i != _departments.length - 1) const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (hasFilters)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Text(
                  _selectedDepartment == 'All'
                      ? 'Search results'
                      : '$_selectedDepartment groups',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: context.mutedText,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => setState(() {
                    _selectedDepartment = 'All';
                    _searchQuery = '';
                  }),
                  icon: const Icon(Icons.restart_alt_rounded, size: 16),
                  label: const Text('Reset filters'),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
          ),
        if (filtered.isEmpty)
          EmptyState(
            icon: Icons.search_off_rounded,
            title: 'No circles match yet',
            message: _searchQuery.isNotEmpty
                ? 'Nothing matches “$_searchQuery”. Try a different subject or clear your filters.'
                : 'No groups in $_selectedDepartment yet. Be the first to start one.',
            actionLabel: 'Create a group',
            onAction: () => setState(() => _activeTab = 1),
          )
        else
          _groupLayout(filtered),
      ],
    );
  }

  Widget _groupLayout(List<StudyGroup> groups) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 860) {
          return Column(
            children: [for (final group in groups) _groupCard(group)],
          );
        }

        final width = (constraints.maxWidth - 14) / 2;
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            for (final group in groups)
              SizedBox(width: width, child: _groupCard(group)),
          ],
        );
      },
    );
  }

  Widget _groupCard(StudyGroup group) {
    return GroupCard(
      group: group,
      currentUser: currentUser,
      isGuest: widget.isGuest,
      onRequireSignIn: () => _promptSignIn(group),
      onJoinToggle: () => _toggleJoinGroup(group),
      onChat: () => _openChat(group),
      onDelete: () => _deleteGroup(group),
    );
  }

  /// Guests may browse freely; anything that touches membership needs an
  /// account, so we explain why and offer a direct path to the sign-in screen.
  Future<void> _promptSignIn(
    StudyGroup group, {
    String needsAccount = 'joining this circle',
  }) async {
    final wantsToSignIn = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: context.brandColor.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.lock_outline_rounded,
            color: context.brandColor,
            size: 24,
          ),
        ),
        title: const Text('Sign in to continue'),
        content: Text(
          'You are browsing as a guest. Browsing and searching are open to '
          'everyone, but $needsAccount needs a student account.\n\n'
          '“${group.name}” will still be here when you get back.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep browsing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sign in'),
          ),
        ],
      ),
    );

    if (wantsToSignIn == true && mounted) _goToSignIn();
  }

  void _openChat(StudyGroup group) {
    if (widget.isGuest) {
      _promptSignIn(group, needsAccount: 'the group chat');
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          groupName: group.name,
          groupSubject: group.subject,
          groupId: group.id,
          members: group.members,
          currentUser: currentUser,
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 2: CREATE GROUP
  // ---------------------------------------------------------------------------

  Widget _buildCreateTab() {
    return CreateGroupPanel(
      formKey: _createFormKey,
      nameController: _nameController,
      subjectController: _subjectController,
      locationController: _locationController,
      descriptionController: _descriptionController,
      departments:
          _departments.where((department) => department != 'All').toList(),
      department: _formDept,
      onDepartmentChanged: (value) => setState(() => _formDept = value),
      maxMembers: _formMaxMembers,
      onMaxMembersChanged: (value) => setState(() => _formMaxMembers = value),
      sessionDateLabel: _prettyDate(_formSessionDate),
      expiryDateLabel: _prettyDate(_formExpiryDate),
      onPickSessionDate: () => _pickDate(session: true),
      onPickExpiryDate: () => _pickDate(session: false),
      onCreate: _createGroup,
      onClear: _clearForm,
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 3: MY GROUPS
  // ---------------------------------------------------------------------------

  Widget _buildMyGroupsTab() {
    final myGroups =
        _groups.where((g) => g.members.contains(currentUser)).toList();
    final leading = myGroups.where((g) => g.isCreator(currentUser)).length;
    final participated = myGroups.length - leading;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          icon: Icons.bookmark_rounded,
          title: 'Your study circles',
          subtitle: myGroups.isEmpty
              ? 'Groups you lead or join will show up here.'
              : 'You lead $leading and participate in $participated.',
          trailing: OutlinedButton.icon(
            onPressed: () => setState(() => _activeTab = 1),
            icon: const Icon(Icons.add_rounded, size: 17),
            label: const Text('New circle'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (myGroups.isEmpty)
          EmptyState(
            icon: Icons.groups_2_outlined,
            title: 'No circles yet',
            message:
                'Join a group from Browse or start your own circle. Your schedule, members and chat will live here.',
            actionLabel: 'Browse study groups',
            onAction: () => setState(() => _activeTab = 0),
          )
        else ...[
          _MyGroupsSummary(
            leading: leading,
            participated: participated,
            seatsOpen: myGroups.fold<int>(
              0,
              (sum, group) => sum + group.spotsLeft,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _groupLayout(myGroups),
        ],
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 4: OVERVIEW / STATS
  // ---------------------------------------------------------------------------

  Widget _buildOverviewTab() {
    final totalMembers =
        _groups.fold<int>(0, (sum, group) => sum + group.members.length);
    final openSpots =
        _groups.fold<int>(0, (sum, group) => sum + group.spotsLeft);
    final departmentCounts = {
      for (final department in _departments.where((d) => d != 'All'))
        department:
            _groups.where((group) => group.department == department).length,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          icon: Icons.insights_rounded,
          title: 'Your activity snapshot',
          subtitle: 'See how your study network is growing this semester.',
        ),
        const SizedBox(height: AppSpacing.lg),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 840
                ? 4
                : constraints.maxWidth >= 520
                    ? 2
                    : 1;
            const spacing = AppSpacing.md;
            final width =
                (constraints.maxWidth - spacing * (columns - 1)) / columns;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                SizedBox(
                  width: width,
                  child: StatTile(
                    icon: Icons.groups_2_rounded,
                    label: 'Study groups',
                    value: _groups.length,
                    accent: context.brandColor,
                    caption:
                        'Across ${departmentCounts.values.where((c) => c > 0).length} departments',
                  ),
                ),
                SizedBox(
                  width: width,
                  child: StatTile(
                    icon: Icons.people_alt_rounded,
                    label: 'Total members',
                    value: totalMembers,
                    accent: AppColors.violet,
                    caption: 'Classmates connected',
                  ),
                ),
                SizedBox(
                  width: width,
                  child: StatTile(
                    icon: Icons.event_seat_outlined,
                    label: 'Open seats',
                    value: openSpots,
                    accent: AppColors.success,
                    caption: 'Room for more voices',
                  ),
                ),
                SizedBox(
                  width: width,
                  child: StatTile(
                    icon: Icons.pending_actions_rounded,
                    label: 'Pending requests',
                    value: _joinRequests.length,
                    accent: AppColors.warning,
                    caption: _joinRequests.isEmpty
                        ? 'Queue is clear'
                        : 'Waiting for your review',
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 860;
            final mix = DepartmentMix(
              entries: departmentCounts,
              total: _groups.length,
            );
            final sessions = UpcomingSessions(groups: _groups);

            if (!wide) {
              return Column(
                children: [
                  mix,
                  const SizedBox(height: AppSpacing.md),
                  sessions,
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: mix),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: sessions),
              ],
            );
          },
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 5: ADMIN PANEL
  // ---------------------------------------------------------------------------

  Widget _buildAdminTab() {
    final pending = _joinRequests.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          icon: Icons.admin_panel_settings_rounded,
          title: 'Join requests',
          subtitle: pending == 0
              ? 'You are all caught up — new requests will appear here.'
              : '$pending classmate${pending == 1 ? '' : 's'} waiting for your decision.',
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              color: (pending == 0 ? AppColors.success : AppColors.warning)
                  .withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppRadii.pill),
              border: Border.all(
                color: (pending == 0 ? AppColors.success : AppColors.warning)
                    .withValues(alpha: 0.24),
              ),
            ),
            child: Text(
              pending == 0 ? 'Queue clear' : '$pending pending',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: pending == 0 ? AppColors.success : AppColors.warning,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (_joinRequests.isEmpty)
          EmptyState(
            icon: Icons.task_alt_rounded,
            title: 'All caught up',
            message:
                'When someone asks to join a circle you lead, their request lands here for a quick approve or decline.',
            actionLabel: 'Back to browsing',
            onAction: () => setState(() => _activeTab = 0),
          )
        else
          for (final request in _joinRequests) _requestCard(request),
      ],
    );
  }

  Widget _requestCard(JoinRequest request) {
    StudyGroup? group;
    for (final candidate in _groups) {
      if (candidate.id == request.groupId) {
        group = candidate;
        break;
      }
    }

    final accent = group == null
        ? context.brandColor
        : AppGradients.forDepartment(group.department);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: AppRadii.card,
        border: Border.all(color: context.borderColor),
        boxShadow: AppShadows.soft(context),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 560;

          final identity = Row(
            children: [
              MemberAvatar(name: request.userName, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            request.userName,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          Icons.verified_rounded,
                          size: 14,
                          color: accent,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      request.userEmail,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: context.mutedText,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                      child: Text(
                        'wants to join ${request.groupName}',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );

          final actions = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton.icon(
                onPressed: () => _rejectRequest(request),
                icon: const Icon(Icons.close_rounded, size: 16),
                label: const Text('Decline'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: BorderSide(
                    color: AppColors.danger.withValues(alpha: 0.32),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GradientButton(
                label: 'Approve',
                icon: Icons.check_rounded,
                height: 42,
                expand: false,
                onPressed: () => _approveRequest(request),
              ),
            ],
          );

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                identity,
                const SizedBox(height: AppSpacing.md),
                Align(alignment: Alignment.centerRight, child: actions),
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: identity),
              const SizedBox(width: 12),
              actions,
            ],
          );
        },
      ),
    );
  }

  void _approveRequest(JoinRequest request) {
    StudyGroup? group;
    for (final candidate in _groups) {
      if (candidate.id == request.groupId) {
        group = candidate;
        break;
      }
    }

    setState(() {
      _joinRequests.removeWhere((item) => item.id == request.id);
      if (group != null &&
          !group.members.contains(request.userName) &&
          !group.isFull) {
        group.members.add(request.userName);
      }
    });

    _showToast(
      group == null
          ? '${request.userName} approved.'
          : '${request.userName} joined ${group.name}!',
    );
  }

  void _rejectRequest(JoinRequest request) {
    setState(() => _joinRequests.removeWhere((item) => item.id == request.id));
    _showToast(
      'Request from ${request.userName} declined.',
      icon: Icons.person_remove_rounded,
      color: AppColors.danger,
    );
  }
}

/// A single destination in the dashboard navigation.
class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
    this.badge,
    this.expanded = false,
    this.locked = false,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final String? badge;
  final bool expanded;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final foreground = isActive ? Colors.white : context.mutedText;

    return Semantics(
      button: true,
      selected: isActive,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(
            horizontal: expanded ? 12 : 16,
            vertical: 11,
          ),
          decoration: BoxDecoration(
            gradient: isActive ? AppGradients.brand : null,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.28),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: foreground),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: foreground,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
              if (locked && !isActive) ...[
                const SizedBox(width: 5),
                Icon(Icons.lock_outline_rounded, size: 12, color: foreground),
              ],
              if (badge != null && badge != '0') ...[
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: isActive
                        ? Colors.white.withValues(alpha: 0.24)
                        : context.brandColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Text(
                    badge!,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: isActive ? Colors.white : context.brandColor,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Selectable department filter with an inline count.
class _DeptFilter extends StatelessWidget {
  const _DeptFilter({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? Colors.white : context.mutedText;

    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.pill),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: BoxDecoration(
          gradient: selected ? AppGradients.brand : null,
          color: selected ? null : context.cardColor,
          borderRadius: BorderRadius.circular(AppRadii.pill),
          border: Border.all(
            color: selected ? Colors.transparent : context.borderColor,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.22),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: foreground,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white.withValues(alpha: 0.24)
                    : context.subtleFill,
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : context.mutedText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact summary strip shown above the user's own study groups.
class _MyGroupsSummary extends StatelessWidget {
  const _MyGroupsSummary({
    required this.leading,
    required this.participated,
    required this.seatsOpen,
  });

  final int leading;
  final int participated;
  final int seatsOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: context.cardColor.withValues(alpha: 0.72),
        borderRadius: AppRadii.card,
        border: Border.all(color: context.borderColor),
      ),
      child: Row(
        children: [
          _metric(context, Icons.auto_awesome_rounded, '$leading', 'Leading'),
          _divider(context),
          _metric(context, Icons.groups_rounded, '$participated', 'Joined'),
          _divider(context),
          _metric(
            context,
            Icons.event_seat_outlined,
            '$seatsOpen',
            'Open seats',
          ),
        ],
      ),
    );
  }

  Widget _divider(BuildContext context) {
    return Container(
      width: 1,
      height: 30,
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      color: context.borderColor,
    );
  }

  Widget _metric(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 17, color: context.brandColor),
          const SizedBox(width: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.5, color: context.mutedText),
            ),
          ),
        ],
      ),
    );
  }
}
