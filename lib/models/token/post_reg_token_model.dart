/// Model representing a datamodel for post request for registration of token
/// 
/// This class is used to handle tokens that are generated or processed
/// after user registration. It provides a simple structure for token
/// serialization and deserialization.
class PostRegTokenModel {
  /// Creates a new instance of PostRegTokenModel
  /// 
  /// [token] The token string value that will be stored
  PostRegTokenModel({
    required this.token,
  });

  /// Creates a PostRegTokenModel instance from a JSON map
  /// 
  /// [json] The JSON map containing the 'token' field
  /// 
  /// The token value is converted to string using toString() method,
  /// which ensures compatibility with different input types.
  PostRegTokenModel.fromJson(Map<String, dynamic> json)
      : token = json['token'].toString();

  /// The token string value
  /// 
  /// This represents the actual token that was generated or received
  /// after user registration process.
  final String token;

  /// Converts this PostRegTokenModel instance to a JSON map
  /// 
  /// Returns a Map containing the token field, suitable for
  /// API transmission or database storage.
  /// 
  /// Example output: {'token': 'abc123'}
  Map<String, dynamic> toJson() => {
        'token': token,
      };
}
