import 'package:dart_example_01/misc/const.dart';
import 'package:dart_example_01/services/auth/auth_service.dart';
import 'package:dart_example_01/services/credentials/credentials_service.dart';
import 'package:dart_example_01/services/dataset/dataset_service.dart';
import 'package:dart_example_01/services/jwt/jwt_service.dart';
import 'package:dart_example_01/services/persistance/mongo_service.dart';
import 'package:dart_example_01/services/project/project_service.dart';
import 'package:dart_example_01/services/service_api_account/service_api_account_service.dart';
import 'package:dart_example_01/services/user/user_service.dart';
import 'package:dart_frog/dart_frog.dart';

DatabaseService? _databaseService;

Handler middleware(Handler handler) {
  final loggedHandler = requestLogger()(handler);

  return (context) async {
    if (_databaseService == null) {
      logger.i('Initializing Database Connection...');
      _databaseService = await DatabaseService.init();
    }

    final userService = UserService(database: _databaseService!);
    final credentialsService = CredentialsService(database: _databaseService!);
    final jwtService = JwtService(database: _databaseService!);
    final projectService = ProjectService(database: _databaseService!);
    final dataSetService = DataSetService(database: _databaseService!);
    final serviceApiAccountService = ServiceApiAccountService(database: _databaseService!);
    
    final authService = AuthService(
      userService: userService, 
      credentialsService: credentialsService,
    );

    var handlerWithProviders = loggedHandler;

    handlerWithProviders = provider<UserService>((_) => userService)(handlerWithProviders);
    handlerWithProviders = provider<CredentialsService>((_) => credentialsService)(handlerWithProviders);
    handlerWithProviders = provider<JwtService>((_) => jwtService)(handlerWithProviders);
    handlerWithProviders = provider<ProjectService>((_) => projectService)(handlerWithProviders);
    handlerWithProviders = provider<DataSetService>((_) => dataSetService)(handlerWithProviders);
    handlerWithProviders = provider<ServiceApiAccountService>((_) => serviceApiAccountService)(handlerWithProviders);

    handlerWithProviders = provider<AuthService>((_) => authService)(handlerWithProviders);

    return handlerWithProviders(context);
  };
}
