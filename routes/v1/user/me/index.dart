import 'package:dart_example_01/models/user/user_db_model.dart';
import 'package:dart_frog/dart_frog.dart';

Response onRequest(RequestContext context) {
  final user = context.read<User>();

  return Response.json(
    body: {
      'message': 'Success! You are authenticated.',
      'user_id': user.id, 
      'name': '${user.firstName} ${user.lastName}',
      'email': user.email,    
      'roles': user.roles
          ?.map((e) => e.toJson())
          .toSet()  // Odstraní duplicitní role, pokud nějaké jsou
          .toList(),
    },
  );
}
