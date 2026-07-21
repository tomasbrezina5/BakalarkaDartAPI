import 'dart:io';
import 'package:dart_example_01/models/dataset/dataset_create.dart';
import 'package:dart_example_01/services/project/project_service.dart';
import 'package:dart_frog/dart_frog.dart';

Future<Response> onRequest(RequestContext context, String id) async {
  
  // POST
  if (context.request.method == HttpMethod.post) {
    
    final Map<String, dynamic> body;
    try {
      body = await context.request.json() as Map<String, dynamic>;
    } catch (_) {
      return Response.json(statusCode: HttpStatus.badRequest, body: {'error': 'Invalid JSON'});
    }

    final datasetData = DatasetCreate.fromJson(body);
    if (datasetData.name.isEmpty) {
      return Response.json(statusCode: HttpStatus.badRequest, body: {'error': 'Dataset name is required'});
    }

    final projectService = context.read<ProjectService>();
    final result = await projectService.addDatasetToProject(id, datasetData);

    if (result != null) {
      return Response.json(body: {
        'message': 'Dataset created successfully',
        'project_id': id,
        'dataset': result,
      },);
    } else {
      return Response.json(statusCode: HttpStatus.internalServerError, body: {'error': 'Failed to create dataset'});
    }
  }

  // Pokud to není POST, vyhodíme chybu
  return Response(statusCode: HttpStatus.methodNotAllowed);
}
