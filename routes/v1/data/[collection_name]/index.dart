import 'dart:io';
import 'package:dart_example_01/services/dataset/dataset_service.dart';
import 'package:dart_frog/dart_frog.dart';

Future<Response> onRequest(RequestContext context, String collectionName) async {
  final datasetService = context.read<DataSetService>();

  // --- POST ---
  if (context.request.method == HttpMethod.post) {
    // 1. Načteme JSON jako dynamic (nevíme předem, jestli to je objekt nebo pole)
    final dynamic body; 
    try {
      body = await context.request.json();
    } catch (_) {
      return Response.json(statusCode: HttpStatus.badRequest, body: {'error': 'Invalid JSON'});
    }

    Map<String, dynamic>? resultData;

    // 2. SCÉNÁŘ A: Přišlo POLE záznamů (Bulk Insert - ESP32 senzor)
    if (body is List<dynamic>) {
      resultData = await datasetService.processAndAddBulkData(collectionName, body);
    } 
    // 3. SCÉNÁŘ B: Přišel JEDEN záznam (Klasický Insert)
    else if (body is Map<String, dynamic>) {
      resultData = await datasetService.processAndAddData(collectionName, body);
    } 
    // SCÉNÁŘ C: Přišel nesmysl (např. jen číslo nebo prázdný string)
    else {
      return Response.json(
        statusCode: HttpStatus.badRequest, 
        body: {'error': 'Expected JSON object or array'},
      );
    }

    // 4. Odpověď
    if (resultData != null) {
      return Response.json(statusCode: HttpStatus.created, body: resultData);
    } else {
      return Response.json(statusCode: HttpStatus.internalServerError, body: {'error': 'Failed to insert data'});
    }
  } 
  
  // --- GET ---
  else if (context.request.method == HttpMethod.get) {
    final resultData = await datasetService.processAndGetData(collectionName);
    return Response.json(body: resultData);
  }
  
  return Response(statusCode: HttpStatus.methodNotAllowed);
}
