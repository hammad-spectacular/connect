import 'package:flutter/material.dart';

import 'login_screen.dart';
import 'theme/app_theme.dart';
import 'theme/theme_scope.dart';
import 'widgets/ambient_background.dart';
import 'widgets/brand_mark.dart';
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

class StudyGroup {
  final String id;
  final String name;
  final String subject;
  final String department;
  final int maxMembers;
  final List<String> members;
  final String createdBy;
  final String sessionDate;
  final String expiryDate;
  final String location;
  final String whatsAppNumber;
  final String description;

  StudyGroup({
    required this.id,
    required this.name,
    required this.subject,
    required this.department,
    required this.maxMembers,
    required this.members,
    required this.createdBy,
    required this.sessionDate,
    required this.expiryDate,
    required this.location,
    required this.whatsAppNumber,
    required this.description,
  });
}

class JoinRequest {
  final String id;
  final String groupId;
  final String groupName;
  final String userName;
  final String userEmail;

  JoinRequest({
    required this.id,
    required this.groupId,
    required this.groupName,
    required this.userName,
    required this.userEmail,
  });
}

// -----------------------------------------------------------------------------
// MAIN DASHBOARD SCREEN (INDEX FRONTEND)
// -----------------------------------------------------------------------------

class IndexDashboardScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const IndexDashboardScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<IndexDashboardScreen> createState() => _IndexDashboardScreenState();
}

class _IndexDashboardScreenState extends State<IndexDashboardScreen> {
  // Current logged in user (Mock Frontend State)
  final String currentUser = "Alex Mercer";
  int _activeTab =
      0; // 0: Browse, 1: Create, 2: My Groups, 3: Overview, 4: Admin
  String _searchQuery = "";
  String _selectedDepartment = "All";

  // Form Controllers
  final _nameController = TextEditingController();
  final _subjectController = TextEditingController();
  final _locationController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _formDept = "Software Engineering";
  final int _formMaxMembers = 6;
  final DateTime? _formSessionDate = null;
  final DateTime? _formExpiryDate = null;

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
    _whatsappController.dispose();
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
        whatsAppNumber: "03001234567",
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
        whatsAppNumber: "03129876543",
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
        whatsAppNumber: "03335551212",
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

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _toggleJoinGroup(StudyGroup group) {
    setState(() {
      if (group.members.contains(currentUser)) {
        group.members.remove(currentUser);
        _showToast("Left group: ${group.name}");
      } else {
        if (group.members.length < group.maxMembers) {
          group.members.add(currentUser);
          _showToast("Joined group: ${group.name}");
        } else {
          _showToast("Group is already full!");
        }
      }
    });
  }

  void _createGroup() {
    if (_nameController.text.trim().isEmpty ||
        _subjectController.text.trim().isEmpty) {
      _showToast("Please fill in required fields (Name & Subject)");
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
      whatsAppNumber: _whatsappController.text.trim(),
      description: _descriptionController.text.trim(),
    );

    setState(() {
      _groups.insert(0, newGroup);
      _activeTab = 0; // Switch to Browse
    });

    _clearForm();
    _showToast("Study group created successfully!");
  }

  void _clearForm() {
    _nameController.clear();
    _subjectController.clear();
    _locationController.clear();
    _whatsappController.clear();
    _descriptionController.clear();
    setState(() {
      _formDept = "Software Engineering";
    });
  }

  void _deleteGroup(StudyGroup group) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete this group?"),
        content: const Text(
            "This action cannot be undone. All members will lose access."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              setState(() {
                _groups.removeWhere((g) => g.id == group.id);
              });
              Navigator.pop(ctx);
              _showToast("Group deleted.");
            },
            child: const Text("Delete", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final bgCard = context.cardColor;
    final textColor = context.titleColor;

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
                    _buildHeader(isDark),
                    const SizedBox(height: 20),
                    _buildGreetingHero(isDark),
                    const SizedBox(height: 22),
                    _buildCategoryNav(isDark),
                    const SizedBox(height: 24),
                    IndexedStack(
                      index: _activeTab,
                      children: [
                        _buildBrowseTab(isDark, bgCard, textColor),
                        _buildCreateTab(isDark, bgCard, textColor),
                        _buildMyGroupsTab(isDark, bgCard, textColor),
                        _buildOverviewTab(isDark, bgCard, textColor),
                        _buildAdminTab(isDark, bgCard, textColor),
                      ],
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
              child: Icon(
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
                      '$_greeting, ${currentUser.split(' ').first}',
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
                    'You have ${_groups.length} circles, $totalMembers classmates and '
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
          final badge = badges[index];

          return _NavTab(
            icon: icon,
            label: label,
            badge: badge,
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
  // TAB 1: BROWSE GROUPS
  // ---------------------------------------------------------------------------

  Widget _buildBrowseTab(bool isDark, Color bgCard, Color textColor) {
    // Filter groups
    final filtered = _groups.where((g) {
      final matchesDept =
          _selectedDepartment == "All" || g.department == _selectedDepartment;
      final matchesSearch = _searchQuery.isEmpty ||
          g.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          g.subject.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          g.department.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesDept && matchesSearch;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search bar
        TextField(
          onChanged: (val) => setState(() => _searchQuery = val),
          decoration: InputDecoration(
            hintText: "Search subject, topic or department...",
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: bgCard,
            contentPadding: const EdgeInsets.all(12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                  color: isDark
                      ? const Color(0xFF292524)
                      : const Color(0xFFD6D3CE)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                  color: isDark
                      ? const Color(0xFF3B82F6)
                      : const Color(0xFF2563EB),
                  width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Department Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _departments.map((dept) {
              final isSelected = _selectedDepartment == dept;
              return Padding(
                padding: const EdgeInsets.only(right: 6.0),
                child: ChoiceChip(
                  label: Text(dept,
                      style: TextStyle(
                          fontSize: 11,
                          color: isSelected ? Colors.white : textColor)),
                  selected: isSelected,
                  selectedColor: isDark
                      ? const Color(0xFF3B82F6)
                      : const Color(0xFF2563EB),
                  backgroundColor: isDark
                      ? const Color(0xFF1C1917)
                      : const Color(0xFFFFFFFF),
                  side: BorderSide(
                    color: isSelected
                        ? (isDark
                            ? const Color(0xFF3B82F6)
                            : const Color(0xFF2563EB))
                        : (isDark
                            ? const Color(0xFF292524)
                            : const Color(0xFFE7E5E0)),
                  ),
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedDepartment = dept);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),

        // Groups list
        filtered.isEmpty
            ? _buildEmptyState("No study groups found matching your criteria.")
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  return _buildGroupCard(
                      filtered[index], isDark, bgCard, textColor);
                },
              ),
      ],
    );
  }

  Widget _buildGroupCard(
      StudyGroup group, bool isDark, Color bgCard, Color textColor) {
    final isMember = group.members.contains(currentUser);
    final isCreator = group.createdBy == currentUser;
    final isFull = group.members.length >= group.maxMembers;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
            color: isDark ? const Color(0xFF292524) : const Color(0xFFE7E5E0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title & Department Badge
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "Subject: ${group.subject} • Created by ${group.createdBy}",
                        style: TextStyle(
                            fontSize: 12,
                            color:
                                isDark ? const Color(0xFFA8A29E) : Colors.grey),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF1E3A5F)
                        : const Color(0xFF2563EB).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF3B82F6).withOpacity(0.3)
                          : Colors.transparent,
                    ),
                  ),
                  child: Text(
                    group.department,
                    style: TextStyle(
                      color: isDark
                          ? const Color(0xFF93C5FD)
                          : const Color(0xFF2563EB),
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Details
            Text(group.description, style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 12),

            // Meta info
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                _metaIconText(
                    Icons.people,
                    "${group.members.length}/${group.maxMembers} Members",
                    isDark),
                _metaIconText(
                    Icons.location_on_outlined, group.location, isDark),
                if (group.sessionDate.isNotEmpty)
                  _metaIconText(
                      Icons.event, "Session: ${group.sessionDate}", isDark),
                if (group.whatsAppNumber.isNotEmpty)
                  _metaIconText(Icons.phone, group.whatsAppNumber, isDark),
              ],
            ),
            const SizedBox(height: 12),

            // Members chip list
            Wrap(
              spacing: 6,
              children: group.members.map((m) {
                final isYou = m == currentUser;
                return Chip(
                  padding: EdgeInsets.zero,
                  labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                  backgroundColor: isYou
                      ? (isDark
                          ? const Color(0xFF1E3A5F)
                          : const Color(0xFF2563EB).withOpacity(0.15))
                      : (isDark
                          ? const Color(0xFF292524)
                          : const Color(0xFFF0EDE8)),
                  side: BorderSide(
                    color: isYou
                        ? (isDark
                            ? const Color(0xFF3B82F6).withOpacity(0.4)
                            : const Color(0xFF2563EB).withOpacity(0.3))
                        : (isDark
                            ? const Color(0xFF292524)
                            : const Color(0xFFE7E5E0)),
                  ),
                  label: Text(
                    isYou ? "$m (You)" : m,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: isYou ? FontWeight.bold : FontWeight.normal,
                      color: isYou
                          ? (isDark
                              ? const Color(0xFF93C5FD)
                              : const Color(0xFF1D4ED8))
                          : textColor,
                    ),
                  ),
                );
              }).toList(),
            ),
            Divider(
                height: 20,
                color:
                    isDark ? const Color(0xFF292524) : const Color(0xFFE7E5E0)),

            // Action buttons
            Row(
              children: [
                ElevatedButton.icon(
                  icon: Icon(
                      isMember ? Icons.exit_to_app : Icons.add_circle_outline,
                      size: 16),
                  label: Text(isMember ? "Leave" : (isFull ? "Full" : "Join")),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isMember
                        ? Colors.orange
                        : (isDark
                            ? const Color(0xFF3B82F6)
                            : const Color(0xFF2563EB)),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: isFull && !isMember
                      ? null
                      : () => _toggleJoinGroup(group),
                ),
                const SizedBox(width: 8),
                if (isMember)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.chat_bubble_outline, size: 16),
                    label: const Text("Chat"),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                          color: isDark
                              ? const Color(0xFF292524)
                              : const Color(0xFFD6D3CE)),
                      foregroundColor: textColor,
                    ),
                    onPressed: () =>
                        _showToast("Opening group chat for ${group.name}"),
                  ),
                const Spacer(),
                if (isCreator)
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => _deleteGroup(group),
                    tooltip: "Delete Group",
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _metaIconText(IconData icon, String text, bool isDark) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon,
            size: 14, color: isDark ? const Color(0xFFA8A29E) : Colors.grey),
        const SizedBox(width: 4),
        Text(text,
            style: TextStyle(
                fontSize: 11,
                color: isDark ? const Color(0xFFA8A29E) : Colors.grey)),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 2: CREATE GROUP
  // ---------------------------------------------------------------------------

  Widget _buildCreateTab(bool isDark, Color bgCard, Color textColor) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
            color: isDark ? const Color(0xFF292524) : const Color(0xFFE7E5E0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Create a New Study Group",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                  labelText: "Group Name *", hintText: "e.g. HCI Exam Prep"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _subjectController,
              decoration: const InputDecoration(
                  labelText: "Subject / Course *",
                  hintText: "e.g. Human Computer Interaction"),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _formDept,
              decoration: const InputDecoration(labelText: "Department"),
              dropdownColor: isDark ? const Color(0xFF1C1917) : Colors.white,
              items: _departments.where((d) => d != "All").map((d) {
                return DropdownMenuItem(value: d, child: Text(d));
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _formDept = val);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _locationController,
              decoration: const InputDecoration(
                  labelText: "Location / Platform",
                  hintText: "e.g. Library Room 3 / Google Meet"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _whatsappController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                  labelText: "WhatsApp Contact Number",
                  hintText: "03001234567"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "Description",
                hintText:
                    "What will the group focus on? Prerequisites or goals...",
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark
                        ? const Color(0xFF3B82F6)
                        : const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                  ),
                  onPressed: _createGroup,
                  child: const Text("Create Group"),
                ),
                const SizedBox(width: 12),
                TextButton(
                  onPressed: _clearForm,
                  style: TextButton.styleFrom(
                    foregroundColor:
                        isDark ? const Color(0xFFA8A29E) : Colors.grey[700],
                  ),
                  child: const Text("Clear Form"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 3: MY GROUPS
  // ---------------------------------------------------------------------------

  Widget _buildMyGroupsTab(bool isDark, Color bgCard, Color textColor) {
    final myGroups =
        _groups.where((g) => g.members.contains(currentUser)).toList();

    if (myGroups.isEmpty) {
      return _buildEmptyState(
          "You haven't joined or created any study groups yet.");
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: myGroups.length,
      itemBuilder: (context, index) {
        return _buildGroupCard(myGroups[index], isDark, bgCard, textColor);
      },
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 4: OVERVIEW / STATS
  // ---------------------------------------------------------------------------

  Widget _buildOverviewTab(bool isDark, Color bgCard, Color textColor) {
    final totalGroups = _groups.length;
    int totalMembers = 0;
    int openSpots = 0;

    for (var g in _groups) {
      totalMembers += g.members.length;
      openSpots += (g.maxMembers - g.members.length);
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(
                child: _statCard("Total Groups", "$totalGroups",
                    isDark ? const Color(0xFF93C5FD) : Colors.blue, isDark)),
            const SizedBox(width: 10),
            Expanded(
                child: _statCard("Total Members", "$totalMembers",
                    isDark ? const Color(0xFFA78BFA) : Colors.purple, isDark)),
            const SizedBox(width: 10),
            Expanded(
                child: _statCard("Open Spots", "$openSpots",
                    isDark ? const Color(0xFF86EFAC) : Colors.green, isDark)),
          ],
        ),
        const SizedBox(height: 20),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
                color:
                    isDark ? const Color(0xFF292524) : const Color(0xFFE7E5E0)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Department Breakdown",
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                ..._departments.where((d) => d != "All").map((dept) {
                  final count =
                      _groups.where((g) => g.department == dept).length;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6.0),
                    child: Row(
                      children: [
                        SizedBox(
                            width: 150,
                            child: Text(dept,
                                style: const TextStyle(fontSize: 12))),
                        Expanded(
                          child: LinearProgressIndicator(
                            value: totalGroups > 0 ? count / totalGroups : 0,
                            backgroundColor: isDark
                                ? const Color(0xFF292524)
                                : Colors.grey.withOpacity(0.2),
                            color: isDark
                                ? const Color(0xFF3B82F6)
                                : const Color(0xFF2563EB),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text("$count",
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 12)),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _statCard(String label, String value, Color color, bool isDark) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
            color: isDark ? const Color(0xFF292524) : const Color(0xFFE7E5E0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 28, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 11,
                    color: isDark ? const Color(0xFFA8A29E) : Colors.grey)),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 5: ADMIN PANEL
  // ---------------------------------------------------------------------------

  Widget _buildAdminTab(bool isDark, Color bgCard, Color textColor) {
    if (_joinRequests.isEmpty) {
      return _buildEmptyState("No pending join requests to manage.");
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _joinRequests.length,
      itemBuilder: (context, index) {
        final req = _joinRequests[index];
        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
                color:
                    isDark ? const Color(0xFF292524) : const Color(0xFFE7E5E0)),
          ),
          child: ListTile(
            title: Text("${req.userName} requested to join ${req.groupName}"),
            subtitle: Text("Email: ${req.userEmail}",
                style: TextStyle(
                    color:
                        isDark ? const Color(0xFFA8A29E) : Colors.grey[700])),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.check_circle, color: Colors.green),
                  onPressed: () {
                    setState(() {
                      _joinRequests.removeAt(index);
                    });
                    _showToast("Request accepted!");
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.cancel, color: Colors.red),
                  onPressed: () {
                    setState(() {
                      _joinRequests.removeAt(index);
                    });
                    _showToast("Request rejected.");
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      padding: const EdgeInsets.all(40),
      alignment: Alignment.center,
      child: Column(
        children: [
          const Icon(Icons.search_off, size: 48, color: Colors.grey),
          const SizedBox(height: 12),
          Text(message,
              style: const TextStyle(color: Colors.grey, fontSize: 14)),
        ],
      ),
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
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final String? badge;
  final bool expanded;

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
