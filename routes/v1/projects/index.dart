import 'dart:io';
import 'package:dart_example_01/models/project/project_create.dart';
import 'package:dart_example_01/models/user/user_db_model.dart';
import 'package:dart_example_01/services/project/project_service.dart';
import 'package:dart_frog/dart_frog.dart';

Future<Response> onRequest(RequestContext context) async {
  final projectService = context.read<ProjectService>();

  if (context.request.method == HttpMethod.post) {
    final user = context.read<User>();
    final Map<String, dynamic> body;
    
    try {
      body = await context.request.json() as Map<String, dynamic>;
    } catch (_) {
      return Response.json(body: {'error': 'Invalid JSON body'}, statusCode: HttpStatus.badRequest);
    }

    final name = body['name'] as String?;
    if (name == null || name.isEmpty) {
      return Response.json(body: {'error': 'Project name is required'}, statusCode: HttpStatus.badRequest);
    }

    final newProject = ProjectCreate(name: name);
    final createdProject = await projectService.addProject(newProject);

    if (createdProject != null) {
      return Response.json(body: {
        'message': 'Project created successfully',
        'project': createdProject.toJson(),
        'created_by': user.id,
      },);
    } else {
      return Response.json(body: {'error': 'Failed to create project'}, statusCode: HttpStatus.internalServerError);
    }
  } 
  
  else if (context.request.method == HttpMethod.get) {
    final projects = await projectService.getAllProjects();

    return Response.json(body: {
      'count': projects.length,
      'projects': projects.map((p) => p.toJson()).toList(),
    },);
  }

  return Response(statusCode: HttpStatus.methodNotAllowed);
}
