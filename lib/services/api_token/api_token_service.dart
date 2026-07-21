import 'package:dart_example_01/models/api_token/api_token_db_model.dart';
import 'package:dart_example_01/models/api_token/post_reg_api_token_model.dart';
import 'package:dart_example_01/services/persistance/mongo_service.dart';
import 'package:mongo_dart/mongo_dart.dart';

/// ApiTokenService provides methods to manage API tokens in the database
class ApiTokenService {
  /// Creates a new instance of ApiTokenService with the provided database service
  ///
  /// [databaseService] The database service instance used for database operations
  ApiTokenService({
    required this.databaseService,
  });

  /// The database service instance used for all database operations
  final DatabaseService databaseService;

  /// The name of the MongoDB collection where API tokens are stored
  static const String _collectionName = 'api-token';

  /// Writes a new API token to the database
  ///
  /// Takes a [tokenModel] (PostRegApiTokenModel) and persists it to the api-token collection.
  /// Automatically adds the creation timestamp and converts to ApiTokenDbModel for storage.
  /// Returns a [WriteResult] indicating the success of the operation.
  ///
  /// Throws an exception if the database operation fails.
  Future<WriteResult> writeToken(PostRegApiTokenModel tokenModel) async {
    final dbModel = ApiTokenDbModel(
      token: tokenModel.token,
      createdAt: DateTime.now(),
    );
    final tokenData = dbModel.toJson();
    return databaseService.insertOne(
      _collectionName,
      tokenData,
    );
  }

  /// Searches for an API token by its token value
  ///
  /// Takes a [tokenValue] string and searches for a matching token in the database.
  /// Returns the [ApiTokenDbModel] if found, null otherwise.
  ///
  /// Throws an exception if the database operation fails.
  Future<ApiTokenDbModel?> findTokenByValue(String tokenValue) async {
    final result = await databaseService.getOneByProperty(
      _collectionName,
      'token',
      tokenValue,
    );
    if (result == null) return null;
    return ApiTokenDbModel.fromJson(result);
  }

  /// Deletes an API token by its token value
  ///
  /// Searches for a token with the given [tokenValue] and deletes it if found.
  /// Returns a [WriteResult] if the token was found and deleted, null if not found.
  ///
  /// Throws an exception if the database operation fails.
  Future<WriteResult?> deleteTokenByValue(String tokenValue) async {
    final tokenData = await databaseService.getOneByProperty(
      _collectionName,
      'token',
      tokenValue,
    );
    if (tokenData == null) return null;

    final objectId = tokenData['_id'] as ObjectId;
    return databaseService.deleteOne(
      _collectionName,
      objectId,
    );
  }

  /// Deletes an API token by its database ID
  ///
  /// Takes an [id] (ObjectId) and deletes the corresponding token from the database.
  /// Returns a [WriteResult] indicating the success of the delete operation.
  ///
  /// Throws an exception if the database operation fails or if the ID doesn't exist.
  Future<WriteResult> deleteTokenById(ObjectId id) async {
    return databaseService.deleteOne(
      _collectionName,
      id,
    );
  }

  /// Checks if an API token exists in the database
  ///
  /// Takes a [tokenValue] and checks if a token with that value exists.
  /// Returns true if the token exists, false otherwise.
  ///
  /// This is more efficient than findTokenByValue when you only need to check existence.
  /// Throws an exception if the database operation fails.
  Future<bool> tokenExists(String tokenValue) async {
    final result = await databaseService.getOneByProperty(
      _collectionName,
      'token',
      tokenValue,
    );
    return result != null;
  }

  /// Gets the total count of all API tokens in the database
  ///
  /// Returns the number of tokens currently stored in the api-token collection.
  /// Only counts non-deleted tokens (respects the soft delete pattern).
  ///
  /// Throws an exception if the database operation fails.
  Future<int> getTokenCount() async {
    final results = await databaseService.getAll(_collectionName);
    return results.length;
  }

  /// Gets all API tokens from the database
  ///
  /// Returns a list of all [ApiTokenDbModel] instances stored in the database.
  /// Results are sorted by creation date (newest first).
  ///
  /// Throws an exception if the database operation fails.
  Future<List<ApiTokenDbModel>> getAllTokens() async {
    final results = await databaseService.getAll(
      _collectionName,
      sortBy: 'createdAt',
      descending: true,
    );
    return results.map(ApiTokenDbModel.fromJson).toList();
  }

  /// Searches for API tokens created after a specific date
  ///
  /// Takes a [date] and returns all tokens created after this timestamp.
  /// Returns a list of [ApiTokenDbModel] instances.
  ///
  /// Throws an exception if the database operation fails.
  Future<List<ApiTokenDbModel>> findTokensCreatedAfter(DateTime date) async {
    final results = await databaseService.getByProperties(
      _collectionName,
      {
        'createdAt': {
          r'$gte': date.toIso8601String(),
        },
      },
    );
    return results
        .map(
          (result) => ApiTokenDbModel.fromJson(result as Map<String, dynamic>),
        )
        .toList();
  }

  /// Searches for API tokens created before a specific date
  ///
  /// Takes a [date] and returns all tokens created before this timestamp.
  /// Returns a list of [ApiTokenDbModel] instances.
  ///
  /// Throws an exception if the database operation fails.
  Future<List<ApiTokenDbModel>> findTokensCreatedBefore(DateTime date) async {
    final results = await databaseService.getByProperties(
      _collectionName,
      {
        'createdAt': {
          r'$lt': date.toIso8601String(),
        },
      },
    );
    return results
        .map(
          (result) => ApiTokenDbModel.fromJson(result as Map<String, dynamic>),
        )
        .toList();
  }

  /// Searches for API tokens created within a date range
  ///
  /// Takes [startDate] and [endDate] parameters and returns all tokens
  /// created within this time period (inclusive).
  /// Returns a list of [ApiTokenDbModel] instances.
  ///
  /// Throws an exception if the database operation fails.
  Future<List<ApiTokenDbModel>> findTokensInDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final results = await databaseService.getByProperties(
      _collectionName,
      {
        'createdAt': {
          r'$gte': startDate.toIso8601String(),
          r'$lte': endDate.toIso8601String(),
        },
      },
    );
    return results
        .map(
          (result) => ApiTokenDbModel.fromJson(result as Map<String, dynamic>),
        )
        .toList();
  }

  /// Converts PostRegApiTokenModel to ApiTokenDbModel
  ///
  /// Takes a [postRegToken] and creates a new ApiTokenDbModel with current timestamp.
  /// This is useful when converting API request models to database models.
  ApiTokenDbModel convertToDbModel(PostRegApiTokenModel postRegToken) {
    return ApiTokenDbModel(
      token: postRegToken.token,
      createdAt: DateTime.now(),
    );
  }

  /// Converts ApiTokenDbModel to PostRegApiTokenModel
  ///
  /// Takes a [dbToken] and creates a PostRegApiTokenModel (without timestamp).
  /// This is useful when converting database models to API response models.
  PostRegApiTokenModel convertToPostRegModel(ApiTokenDbModel dbToken) {
    return PostRegApiTokenModel(token: dbToken.token);
  }
}
