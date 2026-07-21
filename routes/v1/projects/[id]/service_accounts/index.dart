import 'dart:io';
import 'package:dart_example_01/models/service_api_account/service_api_account_create.dart';
import 'package:dart_example_01/models/user/user_db_model.dart'; // NOVÝ IMPORT
import 'package:dart_example_01/services/jwt/jwt_service.dart';
import 'package:dart_example_01/services/service_api_account/service_api_account_service.dart';
import 'package:dart_frog/dart_frog.dart';
import 'package:mongo_dart/mongo_dart.dart';

Future<Response> onRequest(RequestContext context, String id) async {
  final service = context.read<ServiceApiAccountService>();

  // POST: Vytvoření nového Service Accountu
  if (context.request.method == HttpMethod.post) {
    // 1. Načteme přihlášeného uživatele (Middleware zaručuje, že tu je)
    final user = context.read<User>();

    final Map<String, dynamic> body;
    try {
      body = await context.request.json() as Map<String, dynamic>;
    } catch (_) {
      return Response.json(statusCode: HttpStatus.badRequest, body: {'error': 'Invalid JSON'});
    }

    if (!ObjectId.isValidHexId(id)) {
      return Response.json(statusCode: HttpStatus.badRequest, body: {'error': 'Invalid Project ID'});
    }

    final jwtService = context.read<JwtService>();
    final token = jwtService.generateRandomString(64);

    final datasetIds = <ObjectId>[];
    final rawDatasetIds = body['dataset_ids']; 

    if (rawDatasetIds is List) {
      for (final dId in rawDatasetIds) {
        if (ObjectId.isValidHexId(dId.toString())) {
          datasetIds.add(ObjectId.fromHexString(dId.toString()));
        }
      }
    }

    // 2. Vytažení nepovinné poznámky z požadavku
    final note = body['note'] as String? ?? '';

    // 3. Vytvoření objektu s NOVÝMI parametry
    final newAccount = ServiceApiAccountCreate(
      projectId: ObjectId.fromHexString(id),
      datasetIds: datasetIds,
      permanentToken: token,
      authorId: ObjectId.fromHexString(user.id), // Uložíme ID autora (přihlášeného uživatele)
      note: note,         // Uložíme poznámku
      // isActive a otherUsers se automaticky nastaví na true a [] podle modelu
    );

    final result = await service.addServiceApiAccount(newAccount);

    if (result != null) {
      return Response.json(body: {
        'message': 'Service Account created successfully',
        'account_id': result.id,
        'permanent_token': token,
        'project_id': id,
        'author_id': user.id, // Můžeme rovnou vypsat do odpovědi
        'note': note,
      },);
    } else {
      return Response.json(statusCode: HttpStatus.internalServerError, body: {'error': 'Failed to create account'});
    }
  } 
  
  // GET: Získání všech Service Accountů
  else if (context.request.method == HttpMethod.get) {
    // 1. Získáme přihlášeného uživatele z kontextu
    final user = context.read<User>();
    
    // 2. Předáme ID projektu i objekt uživatele do service
    final accounts = await service.getServiceAccounts(id, user);

    return Response.json(body: {
      'project_id': id,
      'count': accounts.length,
      'accounts': accounts,
    },);
  }

  return Response(statusCode: HttpStatus.methodNotAllowed);
}
