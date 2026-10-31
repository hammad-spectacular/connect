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
    whatsAppNumber: '03001234567',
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

    test('builds initials from the group name', () {
      expect(buildGroup().initials, 'HS');
      expect(buildGroup(members: []).fillRatio, 0.0);
    });
  });
}
