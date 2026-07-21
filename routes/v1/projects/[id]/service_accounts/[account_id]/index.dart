import 'dart:io';
import 'package:dart_example_01/models/user/user_db_model.dart';
import 'package:dart_example_01/services/service_api_account/service_api_account_service.dart';
import 'package:dart_frog/dart_frog.dart';

Future<Response> onRequest(RequestContext context, String projectId, String accountId) async {
  final service = context.read<ServiceApiAccountService>();
  
  // Vytáhneme si přihlášeného uživatele pro kontrolu práv
  final user = context.read<User>();

  // PATCH: Úprava poznámky a stavu (is_active)
  if (context.request.method == HttpMethod.patch) {
    final Map<String, dynamic> body;
    try {
      body = await context.request.json() as Map<String, dynamic>;
    } catch (_) {
      return Response.json(statusCode: HttpStatus.badRequest, body: {'error': 'Invalid JSON'});
    }

    // Vytáhneme si data, pokud je uživatel poslal
    final note = body['note'] as String?;
    final isActive = body['is_active'] as bool?;

    // Pokud uživatel neposlal ani jedno
    if (note == null && isActive == null) {
      return Response.json(
        statusCode: HttpStatus.badRequest, 
        body: {'error': 'Provide "note" or "is_active" to update'},
      );
    }

    // Spustíme naši novou funkci v databázi
    final success = await service.updateServiceAccount(
      accountId: accountId,
      user: user,
      note: note,
      isActive: isActive,
    );

    if (success) {
      return Response.json(body: {'message': 'Service account updated successfully'});
    } else {
      return Response.json(
        statusCode: HttpStatus.forbidden, 
        body: {'error': 'Account not found or you do not have permission to edit it'},
      );
    }
  }

  // DELETE: Smazání service accountu 
  else if (context.request.method == HttpMethod.delete) {
    final success = await service.deleteServiceAccount(accountId);

    if (success) {
      return Response.json(body: {'message': 'Service account deleted successfully'});
    } else {
      return Response.json(
        statusCode: HttpStatus.notFound, 
        body: {'error': 'Account not found or already deleted'},
      );
    }
  }

  return Response(statusCode: HttpStatus.methodNotAllowed);
}
