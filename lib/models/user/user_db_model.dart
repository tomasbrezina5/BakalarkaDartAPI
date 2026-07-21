import 'package:mongo_dart/mongo_dart.dart';

// 1. Tady definujeme Enum přímo v tomto souboru
enum UserRole {
  user,
  dataAdmin,
  sysAdmin;

  // Metoda pro převod na String (do DB)
  String toJson() {
    switch (this) {
      case UserRole.dataAdmin:
        return 'Data Admin';
      case UserRole.sysAdmin:
        return 'Sys Admin';
      case UserRole.user:
        return 'User';
    }
  }

  // Metoda pro načtení ze Stringu (z DB)
  static UserRole fromJson(String value) {
    switch (value) {
      case 'Data Admin':
        return UserRole.dataAdmin;
      case 'Sys Admin':
        return UserRole.sysAdmin;
      default:
        return UserRole.user;
    }
  }
}

// 2. Tady je tvoje původní třída User (upravená o first/last name)
class User {
  const User({
    required this.id,
    required this.firstName, // Rozděleno
    required this.lastName,  // Rozděleno
    required this.createdAt,
    this.email,
    this.roles,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    final dynamic rawId = json['_id'] ?? json['id'];
    final idString = rawId is ObjectId ? rawId.oid : rawId.toString();

    // Datum registrace (učitel chtěl registration_date)
    DateTime dateVal;
    final rawDate = json['registration_date'] ?? json['createdAt'];
    if (rawDate is DateTime) {
      dateVal = rawDate;
    } else if (rawDate is String) {
      dateVal = DateTime.parse(rawDate);
    } else {
      dateVal = DateTime.now();
    }

    return User(
      id: idString,
      // Rozdělení jmen
      firstName: (json['first_name'] ?? 'Unknown') as String,
      lastName: (json['last_name'] ?? 'Unknown') as String,
      createdAt: dateVal,
      email: json['email'] as String?,
      // Použití Enumu (který je o pár řádek výš)
      roles: (json['role'] as List<dynamic>?)
          ?.map((e) => UserRole.fromJson(e.toString()))
          .toList(),
    );
  }

  final String id;
  final String firstName;
  final String lastName;
  final DateTime createdAt;
  final String? email; 
  final List<UserRole>? roles; // Tady už používáme ten Enum

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'registration_date': createdAt.toIso8601String(),
      'email': email,
      'role': roles?.map((e) => e.toJson()).toList(), // Uložení Enumu
    };
  }
}
