import 'dart:io';
import 'package:dart_example_01/services/project/project_service.dart';
import 'package:dart_frog/dart_frog.dart';

Future<Response> onRequest(RequestContext context, String projectId, String collectionName) async {
  final projectService = context.read<ProjectService>();

  // GET: Vypíše seznam sessions pro tento dataset
  if (context.request.method == HttpMethod.get) {
    final sessions = await projectService.getDatasetSessions(projectId, collectionName);
    return Response.json(body: {'sessions': sessions});
  }

  // POST: Vytvoří novou session (přidá název do seznamu v projektu)
  if (context.request.method == HttpMethod.post) {
    final Map<String, dynamic> body;
    try {
      body = await context.request.json() as Map<String, dynamic>;
    } catch (e) {
      return Response.json(statusCode: HttpStatus.badRequest, body: {'error': 'Invalid JSON'});
    }

    final sessionName = body['name'] as String?;

    if (sessionName == null || sessionName.isEmpty) {
      return Response.json(statusCode: HttpStatus.badRequest, body: {'error': 'Session name is required'});
    }

    final success = await projectService.addSessionToDataset(projectId, collectionName, sessionName);

    if (success) {
      return Response.json(body: {'message': 'Session created', 'name': sessionName});
    } else {
      return Response.json(statusCode: HttpStatus.notFound, body: {'error': 'Failed to add session (Project or Dataset not found)'});
    }
  }

  return Response(statusCode: HttpStatus.methodNotAllowed);
}
