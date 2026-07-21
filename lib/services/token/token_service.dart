import 'package:dart_example_01/models/token/post_reg_token_model.dart';
import 'package:dart_example_01/models/token/token_db_model.dart';
import 'package:dart_example_01/services/persistance/mongo_service.dart';
import 'package:mongo_dart/mongo_dart.dart';

/// TokenService provides methods to manage tokens in the database
class TokenService {
  /// Creates a new instance of TokenService with the provided database service
  /// 
  /// [databaseService] The database service instance used for database operations
  TokenService({required this.databaseService});

  /// The database service instance used for all database operations
  final DatabaseService databaseService;
  
  /// The name of the MongoDB collection where tokens are stored
  static const String _collectionName = 'tokens';

  /// Writes a new token to the database
  /// 
  /// Takes a [tokenModel] (PostRegTokenModel) and persists it to the tokens collection.
  /// Automatically adds the creation timestamp and converts to TokenDbModel for storage.
  /// Returns a [WriteResult] indicating the success of the operation.
  /// 
  /// Throws an exception if the database operation fails.
  Future<WriteResult> writeToken(PostRegTokenModel tokenModel) async {
    final dbModel = TokenDbModel(
      token: tokenModel.token,
      createdAt: DateTime.now(),
    );
    final tokenData = dbModel.toJson();
    return databaseService.insertOne(_collectionName, tokenData);
  }

  /// Searches for a token by its token value
  /// 
  /// Takes a [tokenValue] string and searches for a matching token in the database.
  /// Returns the [TokenDbModel] if found, null otherwise.
  /// 
  /// Throws an exception if the database operation fails.
  Future<TokenDbModel?> findTokenByValue(String tokenValue) async {
    final result = await databaseService.getOneByProperty(_collectionName, 'token', tokenValue);
    if (result == null) return null;
    return TokenDbModel.fromJson(result);
  }

  /// Deletes a token by its token value
  /// 
  /// Searches for a token with the given [tokenValue] and deletes it if found.
  /// Returns a [WriteResult] if the token was found and deleted, null if not found.
  /// 
  /// Throws an exception if the database operation fails.
  Future<WriteResult?> deleteTokenByValue(String tokenValue) async {
    final tokenData = await databaseService.getOneByProperty(_collectionName, 'token', tokenValue);
    if (tokenData == null) return null;
    
    final objectId = tokenData['_id'] as ObjectId;
    return databaseService.deleteOne(_collectionName, objectId);
  }

  /// Deletes a token by its database ID
  /// 
  /// Takes an [id] (ObjectId) and deletes the corresponding token from the database.
  /// Returns a [WriteResult] indicating the success of the delete operation.
  /// 
  /// Throws an exception if the database operation fails or if the ID doesn't exist.
  Future<WriteResult> deleteTokenById(ObjectId id) async {
    return databaseService.deleteOne(_collectionName, id);
  }

  /// Checks if a token exists in the database
  /// 
  /// Takes a [tokenValue] and checks if a token with that value exists.
  /// Returns true if the token exists, false otherwise.
  /// 
  /// This is more efficient than findTokenByValue when you only need to check existence.
  /// Throws an exception if the database operation fails.
  Future<bool> tokenExists(String tokenValue) async {
    final result = await databaseService.getOneByProperty(_collectionName, 'token', tokenValue);
    return result != null;
  }

  /// Gets the total count of all tokens in the database
  /// 
  /// Returns the number of tokens currently stored in the tokens collection.
  /// Only counts non-deleted tokens (respects the soft delete pattern).
  /// 
  /// Throws an exception if the database operation fails.
  Future<int> getTokenCount() async {
    final results = await databaseService.getAll(_collectionName);
    return results.length;
  }

  /// Gets all tokens from the database
  /// 
  /// Returns a list of all [TokenDbModel] instances stored in the database.
  /// Results are sorted by creation date (newest first).
  /// 
  /// Throws an exception if the database operation fails.
  Future<List<TokenDbModel>> getAllTokens() async {
    final results = await databaseService.getAll(_collectionName, sortBy: 'createdAt', descending: true);
    return results.map(TokenDbModel.fromJson).toList();
  }

  /// Searches for tokens created after a specific date
  /// 
  /// Takes a [date] and returns all tokens created after this timestamp.
  /// Returns a list of [TokenDbModel] instances.
  /// 
  /// Throws an exception if the database operation fails.
  Future<List<TokenDbModel>> findTokensCreatedAfter(DateTime date) async {
    final results = await databaseService.getByProperties(
      _collectionName,
      {'createdAt': {r'$gte': date.toIso8601String()}},
    );
    return results.map((result) => TokenDbModel.fromJson(result as Map<String, dynamic>)).toList();
  }

  /// Searches for tokens created before a specific date
  /// 
  /// Takes a [date] and returns all tokens created before this timestamp.
  /// Returns a list of [TokenDbModel] instances.
  /// 
  /// Throws an exception if the database operation fails.
  Future<List<TokenDbModel>> findTokensCreatedBefore(DateTime date) async {
    final results = await databaseService.getByProperties(
      _collectionName,
      {'createdAt': {r'$lt': date.toIso8601String()}},
    );
    return results.map((result) => TokenDbModel.fromJson(result as Map<String, dynamic>)).toList();
  }

  /// Searches for tokens created within a date range
  /// 
  /// Takes [startDate] and [endDate] parameters and returns all tokens
  /// created within this time period (inclusive).
  /// Returns a list of [TokenDbModel] instances.
  /// 
  /// Throws an exception if the database operation fails.
  Future<List<TokenDbModel>> findTokensInDateRange(DateTime startDate, DateTime endDate) async {
    final results = await databaseService.getByProperties(
      _collectionName,
      {
        'createdAt': {
          r'$gte': startDate.toIso8601String(),
          r'$lte': endDate.toIso8601String(),
        },
      },
    );
    return results.map((result) => TokenDbModel.fromJson(result as Map<String, dynamic>)).toList();
  }

  /// Converts PostRegTokenModel to TokenDbModel
  /// 
  /// Takes a [postRegToken] and creates a new TokenDbModel with current timestamp.
  /// This is useful when converting API request models to database models.
  TokenDbModel convertToDbModel(PostRegTokenModel postRegToken) {
    return TokenDbModel(
      token: postRegToken.token,
      createdAt: DateTime.now(),
    );
  }

  /// Converts TokenDbModel to PostRegTokenModel
  /// 
  /// Takes a [dbToken] and creates a PostRegTokenModel (without timestamp).
  /// This is useful when converting database models to API response models.
  PostRegTokenModel convertToPostRegModel(TokenDbModel dbToken) {
    return PostRegTokenModel(token: dbToken.token);
  }
}
