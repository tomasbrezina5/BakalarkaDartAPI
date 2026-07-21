import 'package:dart_example_01/services/jwt/jwt_service.dart';
import 'package:dart_frog/dart_frog.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response.json(
      statusCode: 405, 
      body: {'error': 'Method not allowed. Use POST.'},
    );
  }

  final authHeader = context.request.headers['Authorization']!;
  final token = authHeader.substring(7); // Odstraníme "Bearer "

  final jwtService = context.read<JwtService>();
  final isLoggedOut = await jwtService.invalidateToken(token);

  if (isLoggedOut) {
    return Response.json(
      body: {'message': 'Logout successful! Token was invalidated (is_valid = false).'},
    );
  } else {
    return Response.json(
      statusCode: 500, 
      body: {'error': 'Something went wrong during logout.'},
    );
  }
}
