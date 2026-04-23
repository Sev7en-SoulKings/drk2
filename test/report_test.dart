import 'package:flutter_test/flutter_test.dart';
import 'package:drk2/domain/entities/report.dart';

void main() {
  group('Report Entity', () {
    test('should create report from map correctly', () {
      final map = {
        'reportId': 'report123',
        'submittedBy': {
          'uid': 'emp123',
          'name': 'Test User',
          'email': 'emp@example.com',
        },
        'role': 'employee',
        'submittedAt': '2024-01-01T00:00:00.000Z',
        'expiresAt': '2024-01-31T00:00:00.000Z',
        'juices': [
          {
            'name': 'Strawberry',
            'arabicName': 'فراولة',
            'brix': 12.5,
            'temperature': 20.0,
            'viscosity': 1.2,
            'ph': 3.8,
          },
        ],
      };

      final report = Report.fromMap(map);

      expect(report.reportId, equals('report123'));
      expect(report.submittedBy.uid, equals('emp123'));
      expect(report.submittedBy.name, equals('Test User'));
      expect(report.submittedBy.email, equals('emp@example.com'));
      expect(report.role, equals('employee'));
      // Compare using millisecondsSinceEpoch to avoid timezone comparison issues
      final expectedSubmittedAt = DateTime.utc(2024, 1, 1);
      final expectedExpiresAt = DateTime.utc(2024, 1, 31);
      expect(
        report.submittedAt.millisecondsSinceEpoch,
        equals(expectedSubmittedAt.millisecondsSinceEpoch),
      );
      expect(
        report.expiresAt.millisecondsSinceEpoch,
        equals(expectedExpiresAt.millisecondsSinceEpoch),
      );
      expect(report.juices.length, equals(1));
      expect(report.juices[0].name, equals('Strawberry'));
    });

    test('should convert report to map correctly', () {
      final report = Report(
        reportId: 'report123',
        submittedBy: SubmittedBy(
          uid: 'emp123',
          name: 'Test User',
          email: 'emp@example.com',
        ),
        role: 'employee',
        submittedAt: DateTime.utc(2024, 1, 1),
        expiresAt: DateTime.utc(2024, 1, 31),
        juices: [
          Juice(
            name: 'Mango',
            arabicName: 'مانجو',
            brix: 15.0,
            temperature: 22.0,
            viscosity: 1.5,
            ph: 4.0,
          ),
        ],
      );

      final map = report.toMap();

      expect(map['reportId'], equals('report123'));
      expect(map['role'], equals('employee'));
      expect((map['submittedBy'] as Map)['uid'], equals('emp123'));
      expect((map['juices'] as List).length, equals(1));
    });

    test('should detect expired reports correctly', () {
      final now = DateTime.now().toUtc();
      final expiredReport = Report(
        reportId: 'expired',
        submittedBy: SubmittedBy(
          uid: 'emp123',
          name: 'Test',
          email: 'test@test.com',
        ),
        role: 'employee',
        submittedAt: now.subtract(const Duration(days: 31)),
        expiresAt: now.subtract(const Duration(days: 1)),
        juices: [],
      );

      expect(expiredReport.isExpired, isTrue);
    });
  });

  group('Juice Entity', () {
    test('should create juice from map correctly', () {
      final map = {
        'name': 'Orange',
        'arabicName': 'برتقال',
        'brix': 11.0,
        'temperature': 18.0,
        'viscosity': 1.0,
        'ph': 3.5,
      };

      final juice = Juice.fromMap(map);

      expect(juice.name, equals('Orange'));
      expect(juice.arabicName, equals('برتقال'));
      expect(juice.brix, equals(11.0));
      expect(juice.temperature, equals(18.0));
      expect(juice.viscosity, equals(1.0));
      expect(juice.ph, equals(3.5));
    });
  });
}
