import 'dart:io';
import 'package:dart_example_01/models/user/user_db_model.dart';
import 'package:dart_example_01/services/project/project_service.dart';
import 'package:dart_frog/dart_frog.dart';

Future<Response> onRequest(RequestContext context, String id) async {
  final projectService = context.read<ProjectService>();

  // GET
  if (context.request.method == HttpMethod.get) {
    final project = await projectService.getProjectById(id);

    if (project != null) {
      return Response.json(body: project);
    } else {
      return Response.json(statusCode: HttpStatus.notFound, body: {'error': 'Project not found'});
    }
  }
  
  // PUT
  else if (context.request.method == HttpMethod.put) {
    final user = context.read<User>(); 
    final Map<String, dynamic> body;
    
    try {
      body = await context.request.json() as Map<String, dynamic>;
    } catch (_) {
      return Response.json(
        statusCode: HttpStatus.badRequest, 
        body: {'error': 'Invalid JSON body'},
      );
    }

    final updates = <String, dynamic>{};
    if (body.containsKey('name')) {
      updates['name'] = body['name'];
    }

    if (updates.isEmpty) {
       return Response.json(
        statusCode: HttpStatus.badRequest, 
        body: {'error': 'No valid fields to update. You can only update: name'},
      );
    }

    final success = await projectService.updateProject(id, updates);

    if (success) {
      return Response.json(body: {
        'message': 'Project updated successfully',
        'id': id,
        'updated_fields': updates,
        'updated_by': user.id,
      },);
    } else {
      return Response.json(
        statusCode: HttpStatus.notFound, 
        body: {'error': 'Update failed. Project not found or invalid ID.'},
      );
    }
  } 
  
  // DELETE
  else if (context.request.method == HttpMethod.delete) {
    final success = await projectService.deleteProject(id);

    if (success) {
      return Response.json(body: {
        'message': 'Project deleted successfully',
        'id': id,
      },);
    } else {
      return Response.json(
        statusCode: HttpStatus.notFound, 
        body: {'error': 'Delete failed. Project not found or invalid ID.'},
      );
    }
  }

  return Response(statusCode: HttpStatus.methodNotAllowed);
}
