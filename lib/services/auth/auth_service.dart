import 'dart:convert'; // Přidáno pro převod textu na bajty (utf8)
import 'dart:io'; // Přidáno pro čtení z .env souboru (Platform.environment)
import 'package:crypto/crypto.dart'; // Přidáno pro šifrování (sha256)

import 'package:dart_example_01/models/user/user_create.dart';
import 'package:dart_example_01/models/user/user_db_model.dart';
import 'package:dart_example_01/services/credentials/credentials_service.dart';
import 'package:dart_example_01/services/user/user_service.dart';
import 'package:mongo_dart/mongo_dart.dart';

class AuthService {
  AuthService({
    required this.userService,
    required this.credentialsService,
  });

  final UserService userService;
  final CredentialsService credentialsService;

  String hashPassword(String password) {
    // 1. Vytáhneme HASH_SALT z .env (pokud by chyběl, použijeme záložní text)
    final salt = Platform.environment['HASH_SALT'] ?? 'ZalozniTajnyKlic123';
    
    // 2. Slepíme heslo a sůl dohromady a převedeme na bajty
    final bytes = utf8.encode(password + salt);
    
    // 3. Zašifrujeme pomocí algoritmu SHA-256
    final digest = sha256.convert(bytes);
    
    // 4. Vrátíme jako zašifrovaný text
    return digest.toString();
  }

  Future<User?> registerUser(Map<String, dynamic> body) async {
    final firstName = body['first_name'] as String?;
    final lastName = body['last_name'] as String?;
    final email = body['email'] as String?;
    final password = body['password'] as String?;
    final roles = body['role'] as List<dynamic>?;

    // 1. Validace vstupů
    if (firstName == null || firstName.isEmpty) throw const FormatException('First name is required');
    if (lastName == null || lastName.isEmpty) throw const FormatException('Last name is required');
    if (email == null || email.isEmpty || !email.contains('@')) throw const FormatException('A valid email is required');
    if (password == null || password.isEmpty) throw const FormatException('Password is required');
    if (roles == null || roles.isEmpty) throw const FormatException('At least one role is required');

    // 2. Vytvoření modelu
    final userCreateData = UserCreate.fromJson(body);

    // 3. Uložení dat o uživateli do kolekce 'users'
    final user = await userService.addUser(userCreateData);
    if (user == null) {
      return null;
    }

    final userId = ObjectId.fromHexString(user.id);

    // 4. Zašifrování hesla a uložení do kolekce 'credentials'
    final hashedPassword = hashPassword(password);
    final success = await credentialsService.insertCredentials(
      userCreateData.email,
      hashedPassword, 
      userId,
    );

    if (!success) {
      return null;
    }

    return user;
  }

  Future<ObjectId?> loginUser(String email, String password) async {
    // 1. Zahashujeme heslo, které uživatel zadal při přihlášení v Brunovi
    final hashedPassword = hashPassword(password);

    // 2. Zeptáme se credentialsService, jestli tento email a HASH sedí s databází
    final userId = await credentialsService.validateCredentials(email, hashedPassword);

    // 3. Pokud je heslo správné, vrátí nám to userId. Pokud ne, vrátí null.
    return userId;
  }
}
