import 'package:flutter_test/flutter_test.dart';

import 'package:connect/models/study_group.dart';

StudyGroup buildGroup({List<String>? members}) {
  return StudyGroup(
    id: 'g1',
    name: 'HCI Sprint',
    subject: 'Human Computer Interaction',
    department: 'Software Engineering',
    maxMembers: 4,
    members: members ?? ['Alex Mercer', 'Sara Khan'],
    createdBy: 'Alex Mercer',
    sessionDate: '2026-10-20',
    expiryDate: '2026-10-19',
    location: 'Library Room 3',
    description: 'Past papers and heuristics.',
  );
}

void main() {
  group('StudyGroup', () {
    test('computes seats left and fill ratio', () {
      final group = buildGroup();

      expect(group.spotsLeft, 2);
      expect(group.isFull, isFalse);
      expect(group.fillRatio, 0.5);
    });

    test('reports a full group', () {
      final group = buildGroup(
        members: ['Alex Mercer', 'Sara Khan', 'Bilal Ahmed', 'Zohaib Hassan'],
      );

      expect(group.spotsLeft, 0);
      expect(group.isFull, isTrue);
      expect(group.fillRatio, 1.0);
    });

    test('detects membership and creator', () {
      final group = buildGroup();

      expect(group.isMember('Sara Khan'), isTrue);
      expect(group.isMember('Omer Farooq'), isFalse);
      expect(group.isCreator('Alex Mercer'), isTrue);
      expect(group.isCreator('Sara Khan'), isFalse);
    });

    test('leaders cannot leave their own circle', () {
      final group = buildGroup();

      expect(group.canLeave('Alex Mercer'), isFalse);
      expect(group.canLeave('Sara Khan'), isTrue);
      expect(group.canLeave('Omer Farooq'), isFalse);
    });

    test('a member leaving does not change leadership', () {
      final group = buildGroup();

      expect(group.removeMember('Sara Khan'), isNull);
      expect(group.members, ['Alex Mercer']);
      expect(group.createdBy, 'Alex Mercer');
    });

    test('leadership passes to the next member when the leader is removed', () {
      final group = buildGroup(
        members: ['Alex Mercer', 'Sara Khan', 'Bilal Ahmed'],
      );

      expect(group.removeMember('Alex Mercer'), 'Sara Khan');
      expect(group.createdBy, 'Sara Khan');
      expect(group.isCreator('Sara Khan'), isTrue);
      expect(group.members, ['Sara Khan', 'Bilal Ahmed']);
    });

    test('builds initials from the group name', () {
      expect(buildGroup().initials, 'HS');
      expect(buildGroup(members: []).fillRatio, 0.0);
    });
  });
}
