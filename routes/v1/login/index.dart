import 'dart:io';
import 'package:dart_example_01/services/auth/auth_service.dart';
import 'package:dart_example_01/services/jwt/jwt_service.dart';
import 'package:dart_frog/dart_frog.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response(statusCode: HttpStatus.methodNotAllowed);
  }

  final body = await context.request.json() as Map<String, dynamic>;
  final email = body['email'] as String?;
  final password = body['password'] as String?;

  if (email == null || password == null) {
    return Response.json(
      body: {'error': 'Missing email or password'},
      statusCode: HttpStatus.badRequest,
    );
  }

  // 1. Ověření uživatele (AuthService)
  final authService = context.read<AuthService>();
  final userId = await authService.loginUser(email, password);

  if (userId == null) {
    return Response.json(
      body: {'error': 'Invalid email or password'},
      statusCode: HttpStatus.unauthorized, // 401
    );
  }

  // 2. Vygenerování a uložení tokenů (JwtService)
  final jwtService = context.read<JwtService>();
  final loginResponseData = await jwtService.generateAndSaveTokens(userId);

  // 3. Rozhodnutí o return
  if (loginResponseData == null) {
    return Response.json(
      body: {'error': 'Database error: Could not save session'},
      statusCode: HttpStatus.internalServerError,
    );
  }

  return Response.json(body: loginResponseData);
}
