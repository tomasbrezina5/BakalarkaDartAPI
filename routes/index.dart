import 'dart:io';
import 'package:dart_frog/dart_frog.dart';

Response onRequest(RequestContext context) {
  if (context.request.method == HttpMethod.get) {
    return Response.json(
      body: {
        'api_name': 'DART_EXAMPLE_01',
        'route': 'API_URL (Root)',
        'status': 'running',
      },
    );
  } else {
    return Response.json(
      statusCode: HttpStatus.methodNotAllowed,
      body: {'error': 'Unsupported request method.'},
    );
  }
}
