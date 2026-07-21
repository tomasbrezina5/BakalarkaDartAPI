import 'dart:io';
import 'package:dart_example_01/models/user/user_db_model.dart';
import 'package:dart_example_01/services/jwt/jwt_service.dart';
import 'package:dart_example_01/services/service_api_account/service_api_account_service.dart';
import 'package:dart_example_01/services/user/user_service.dart';
import 'package:dart_frog/dart_frog.dart';

Handler middleware(Handler handler) {
  return (context) async {
    // 1. KONTROLA PUBLIC ENDPOINTŮ (Rozhodování o Login/Register)
    final path = context.request.uri.path; 

    if (path == '/v1/login' || path == '/v1/register') {
      // Pustíme ho rovnou dál bez kontroly tokenu
      return handler(context);
    }

    // 2. KONTROLA PROTECTED ENDPOINTŮ
    final authHeader = context.request.headers['Authorization'];

    if (authHeader != null && authHeader.startsWith('Bearer ')) {
      final token = authHeader.substring(7);

      // POKUS 1: Ověření UŽIVATELE (JWT)
      try {
        final jwtService = context.read<JwtService>();
        final userService = context.read<UserService>();

        final jwtRecord = await jwtService.validateToken(token);

        if (jwtRecord != null) {
          final userId = jwtRecord.userId;
          final user = await userService.getById(userId);

          if (user != null) {
            // Je to uživatel -> poskytneme objekt User a pustíme dál
            return handler.use(provider<User>((_) => user)).call(context);
          }
        }
      } catch (e) {
        // Pokud selže JWT, jdeme zkusit Service Account
      }

      // POKUS 2: Ověření SERVICE ACCOUNT (Permanent Token)
      try {
        final serviceAccountService = context.read<ServiceApiAccountService>();
        
        // Zkusíme najít účet podle tokenu
        final serviceAccount = await serviceAccountService.getAccountByToken(token);

        if (serviceAccount != null) {
          // Je to Service Account -> poskytneme data o účtu a pustíme dál
          return handler.use(provider<Map<String, dynamic>>((_) => serviceAccount)).call(context);
        }
      } catch (e) {
        // Service Account taky nevyšel
      }
    }

    // VYHAZOVAČ 
    // Pokud kód došel až sem, znamená to:
    // NENÍ to login/register A ZÁROVEŇ nemá platný token.
    // Okamžitě vracíme chybu 401 a do endpointů ho vůbec nepustíme.
    return Response.json(
      statusCode: HttpStatus.unauthorized,
      body: {'error': 'Unauthorized. Valid token required.'},
    );
  };
}
