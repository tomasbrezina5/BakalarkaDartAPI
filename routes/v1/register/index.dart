import 'dart:io';
import 'package:dart_example_01/services/auth/auth_service.dart'; 
import 'package:dart_frog/dart_frog.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response(statusCode: HttpStatus.methodNotAllowed);
  }

  try {
    final body = await context.request.json() as Map<String, dynamic>;
    final authService = context.read<AuthService>();
    
    final createdUser = await authService.registerUser(body);

    if (createdUser != null) {
      return Response.json(
        body: {
          'message': 'User registered successfully',
          'user_id': createdUser.id,
          'email': createdUser.email,
        },
      );
    } else {
      return Response.json(
        statusCode: HttpStatus.badRequest,
        body: {'error': 'Registration failed. Email might already exist.'},
      );
    }

  } on FormatException catch (e) {
    // Odchycení našich chyb z validace v Service
    return Response.json(
      statusCode: HttpStatus.badRequest,
      body: {'error': e.message},
    );
  } catch (e) {
    // Odchycení fatálních chyb (např. invalid JSON syntax)
    return Response.json(
      statusCode: HttpStatus.badRequest,
      body: {'error': 'Invalid request format or server error: $e'},
    );
  }
}
