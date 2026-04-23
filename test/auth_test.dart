import 'package:flutter_test/flutter_test.dart';
import 'package:drk2/domain/entities/user.dart';

void main() {
  group('UserRole', () {
    test('should convert role to string correctly', () {
      expect(UserRole.employee.value, equals('employee'));
      expect(UserRole.manager.value, equals('manager'));
      expect(UserRole.owner.value, equals('higher'));
    });

    test('should convert string to role correctly', () {
      expect(
        UserRoleExtension.fromString('employee'),
        equals(UserRole.employee),
      );
      expect(UserRoleExtension.fromString('manager'), equals(UserRole.manager));
      expect(UserRoleExtension.fromString('owner'), equals(UserRole.owner));
      expect(
        UserRoleExtension.fromString('invalid'),
        equals(UserRole.employee),
      );
    });
  });

  group('User Entity', () {
    test('should create user from map correctly', () {
      final map = {
        'uid': '123',
        'firstName': 'John',
        'lastName': 'Doe',
        'username': 'johndoe',
        'email': 'test@example.com',
        'role': 'employee',
        'createdAt': '2024-01-01T00:00:00.000Z',
      };

      final user = User.fromMap(map);

      expect(user.uid, equals('123'));
      expect(user.email, equals('test@example.com'));
      expect(user.firstName, equals('John'));
      expect(user.lastName, equals('Doe'));
      expect(user.username, equals('johndoe'));
      expect(user.role, equals(UserRole.employee));
      expect(user.fullName, equals('John Doe'));
    });

    test('should convert user to map correctly', () {
      final user = User(
        uid: '123',
        firstName: 'John',
        lastName: 'Doe',
        username: 'johndoe',
        email: 'test@example.com',
        role: UserRole.manager,
        createdAt: DateTime.utc(2024, 1, 1),
      );

      final map = user.toMap();

      expect(map['uid'], equals('123'));
      expect(map['email'], equals('test@example.com'));
      expect(map['firstName'], equals('John'));
      expect(map['lastName'], equals('Doe'));
      expect(map['username'], equals('johndoe'));
      expect(map['role'], equals('manager'));
    });
  });
}
