import 'package:dart_example_01/misc/const.dart';
import 'package:dart_example_01/models/user/user_create.dart';
import 'package:dart_example_01/models/user/user_db_model.dart';
import 'package:dart_example_01/services/persistance/mongo_service.dart';
import 'package:mongo_dart/mongo_dart.dart';

class UserService {
  UserService({
    required this.database,
  });

  final DatabaseService database;

  Future<User?> addUser(UserCreate requestData) async {
    try {
      final existingUser = await database.modernFindOne(
        'users',
        where.eq('email', requestData.email),
      );

      if (existingUser != null) {
        logger.w('Register failed: User with email ${requestData.email} already exists.');
        return null;
      }

      logger.d('DEBUG: Starting addUser with data: ${requestData.firstName} ${requestData.lastName}');

      final response = await database.insertOne('users', requestData.toJson());

      logger
        ..d('DEBUG: Database response - isSuccess: ${response.isSuccess}')
        ..d('DEBUG: Database response - id: ${response.id}');

      if (response.isSuccess && response.id != null) {
        final newId = (response.id as ObjectId).oid;
        final createdUser = User(
          id: newId,
          firstName: requestData.firstName, 
          lastName: requestData.lastName,
          createdAt: DateTime.now(),
          email: requestData.email,
          roles: requestData.roles,
        );

        logger.d('DEBUG: Successfully created user: $newId');
        return createdUser;
      } else {
        logger.d(
          'DEBUG: Failed to insert user - response not successful or ID is null',
        );
        return null;
      }
    } catch (e, stackTrace) {
      logger
        ..d('ERROR in addUser: $e')
        ..d('Stack trace: $stackTrace');
      return null;
    }
  }

  Future<List<User>> getAll() async {
    final users = <User>[];
    final res = await database.getAll('users');
    for (final r in res) {
      users.add(User.fromJson(r));
    }
    return users;
  }

  Future<User?> updateUserData(ObjectId id, User requestData) async {
    var user = await getById(id);
    if (user != null) {
      user = requestData;
      final response = await database.updateOne('users', id, user.toJson());
      if (response.isSuccess) {
        return getById(id);
      }
    }
    return null;
  }

  Future<User?> getById(ObjectId id) async {
    final result = await database.getById('users', id);
    if (result == null) {
      return null;
    } else {
      return User.fromJson(result);
    }
  }
}
