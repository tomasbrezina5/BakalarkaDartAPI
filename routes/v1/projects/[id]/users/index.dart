import 'dart:io';
import 'package:dart_example_01/services/project/project_service.dart';
import 'package:dart_frog/dart_frog.dart';

Future<Response> onRequest(RequestContext context, String id) async {
  
  // POST: Přidání uživatele do projektu
  if (context.request.method == HttpMethod.post) {
    
    final Map<String, dynamic> body;
    try {
      body = await context.request.json() as Map<String, dynamic>;
    } catch (_) {
      return Response.json(statusCode: HttpStatus.badRequest, body: {'error': 'Invalid JSON'});
    }

    final userIdToAdd = body['user_id'] as String?;

    if (userIdToAdd == null || userIdToAdd.isEmpty) {
      return Response.json(statusCode: HttpStatus.badRequest, body: {'error': 'Missing user_id field'});
    }

    final projectService = context.read<ProjectService>();
    final success = await projectService.addUserToProject(id, userIdToAdd);

    if (success) {
      return Response.json(
        body: {
          'message': 'User added successfully',
          'project_id': id,
          'added_user': userIdToAdd,
        },
      );
    } else {
      return Response.json(
        statusCode: HttpStatus.notFound, 
        body: {'error': 'User or Project not found.'},
      );
    }
  }

  return Response(statusCode: HttpStatus.methodNotAllowed);
}
