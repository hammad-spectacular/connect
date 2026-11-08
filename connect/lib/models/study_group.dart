/// A peer study group shown across the dashboard.
class StudyGroup {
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
    required this.description,
  });

  final String id;
  final String name;
  final String subject;
  final String department;
  final int maxMembers;
  final List<String> members;

  /// The member who leads the circle. Leadership passes to the member who
  /// joined earliest if the current leader is ever removed from the roster.
  String createdBy;

  final String sessionDate;
  final String expiryDate;
  final String location;
  final String description;

  int get spotsLeft => (maxMembers - members.length).clamp(0, maxMembers);

  bool get isFull => spotsLeft == 0;

  double get fillRatio =>
      maxMembers == 0 ? 0 : (members.length / maxMembers).clamp(0.0, 1.0);

  bool isMember(String user) => members.contains(user);

  bool isCreator(String user) => createdBy == user;

  /// A leader never walks away from a circle: they delete it instead.
  bool canLeave(String user) => isMember(user) && !isCreator(user);

  /// Removes [user] from the roster.
  ///
  /// If they were the leader, leadership passes to the member who joined
  /// next (members are stored in join order) and that name is returned.
  /// Returns null when nobody had to take over.
  String? removeMember(String user) {
    if (!members.remove(user)) return null;
    if (createdBy != user) return null;

    createdBy = members.isEmpty ? '' : members.first;
    return members.isEmpty ? null : createdBy;
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts[1].substring(0, 1))
        .toUpperCase();
  }
}

/// A pending request to join a group, surfaced in the admin panel.
class JoinRequest {
  JoinRequest({
    required this.id,
    required this.groupId,
    required this.groupName,
    required this.userName,
    required this.userEmail,
  });

  final String id;
  final String groupId;
  final String groupName;
  final String userName;
  final String userEmail;
}
