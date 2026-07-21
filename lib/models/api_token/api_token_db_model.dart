/// Model representing an API token stored in the database
///
/// This class represents an API token with its creation timestamp,
/// providing serialization capabilities for database operations.
class ApiTokenDbModel {
  /// Creates a new instance of ApiTokenDbModel
  ///
  /// [token] The token string value
  /// [createdAt] The timestamp when the token was created
  const ApiTokenDbModel({
    required this.token,
    required this.createdAt,
  });

  /// Creates a ApiTokenDbModel instance from a JSON map
  ///
  /// [json] The JSON map containing 'token' and 'createdAt' fields
  ///
  /// Returns a new ApiTokenDbModel instance with data from the JSON
  /// Throws [FormatException] if 'createdAt' is not a valid ISO 8601 date string
  factory ApiTokenDbModel.fromJson(Map<String, dynamic> json) {
    return ApiTokenDbModel(
      token: json['token'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  /// The token string value - unique identifier for the token
  final String token;

  /// The timestamp when this token was created
  final DateTime createdAt;

  /// Converts this ApiTokenDbModel instance to a JSON map
  ///
  /// Returns a Map suitable for database storage or API transmission.
  /// The 'createdAt' field is converted to ISO 8601 string format.
  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Compares two ApiTokenDbModel instances for equality
  ///
  /// Two instances are considered equal if they have the same
  /// token string and creation timestamp.
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ApiTokenDbModel &&
        other.token == token &&
        other.createdAt == createdAt;
  }

  /// Generates a hash code for this ApiTokenDbModel instance
  ///
  /// Uses XOR combination of token and createdAt hash codes
  /// for efficient use in hash-based collections.
  @override
  int get hashCode => token.hashCode ^ createdAt.hashCode;

  /// Returns a string representation of this ApiTokenDbModel
  ///
  /// Useful for debugging and logging purposes.
  /// Format: 'ApiTokenDbModel(token: <token>, createdAt: <timestamp>)'
  @override
  String toString() {
    return 'ApiTokenDbModel(token: $token, createdAt: $createdAt)';
  }
}
