import 'dart:io';
import 'package:dart_example_01/services/user/user_service.dart';
import 'package:dart_frog/dart_frog.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.get) {
    return Response(statusCode: HttpStatus.methodNotAllowed);
  }

  final userService = context.read<UserService>();

  try {
    final users = await userService.getAll();
    
    return Response.json(
      body: users.map((u) => u.toJson()).toList(),
    );
  } catch (e) {
    return Response.json(
      statusCode: HttpStatus.internalServerError,
      body: {'error': 'Failed to fetch all users: $e'},
    );
  }
}
