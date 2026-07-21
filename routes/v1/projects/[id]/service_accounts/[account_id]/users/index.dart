import 'dart:io';
import 'package:dart_example_01/models/user/user_db_model.dart';
import 'package:dart_example_01/services/service_api_account/service_api_account_service.dart';
import 'package:dart_frog/dart_frog.dart';

Future<Response> onRequest(RequestContext context, String projectId, String accountId) async {
  final service = context.read<ServiceApiAccountService>();
  final user = context.read<User>();

  // Budeme potřebovat tělo požadavku u obou metod (POST i DELETE)
  final Map<String, dynamic> body;
  try {
    body = await context.request.json() as Map<String, dynamic>;
  } catch (_) {
    return Response.json(statusCode: HttpStatus.badRequest, body: {'error': 'Invalid JSON'});
  }

  // Z těla vytáhneme ID uživatele, kterého chceme přidat/odebrat
  final targetUserId = body['user_id'] as String?;
  
  if (targetUserId == null || targetUserId.isEmpty) {
    return Response.json(statusCode: HttpStatus.badRequest, body: {'error': 'Provide "user_id" in body'});
  }

  // POST: Přidání uživatele
  if (context.request.method == HttpMethod.post) {
    // TADY JE TA ZMĚNA: Přijímáme text chyby (nebo null)
    final errorMessage = await service.manageOtherUser(
      accountId: accountId,
      requester: user,
      targetUserId: targetUserId,
      isAdding: true, // Přidáváme
    );

    if (errorMessage == null) { // null znamená, že nenastala žádná chyba = ÚSPĚCH
      return Response.json(body: {'message': 'User added to other_users successfully'});
    } else {
      return Response.json(
        statusCode: HttpStatus.badRequest, 
        body: {'error': errorMessage}, // Vypíšeme tu konkrétní chybovku, kterou nám poslala databáze
      );
    }
  } 
  
  // DELETE: Odebrání uživatele
  else if (context.request.method == HttpMethod.delete) {
    // TADY JE TA ZMĚNA
    final errorMessage = await service.manageOtherUser(
      accountId: accountId,
      requester: user,
      targetUserId: targetUserId,
      isAdding: false, // Odebíráme
    );

    if (errorMessage == null) { 
      return Response.json(body: {'message': 'User removed from other_users successfully'});
    } else {
      return Response.json(
        statusCode: HttpStatus.badRequest, 
        body: {'error': errorMessage}, 
      );
    }
  }

  return Response(statusCode: HttpStatus.methodNotAllowed);
}
