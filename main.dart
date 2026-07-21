import 'dart:io';

import 'package:dart_example_01/misc/const.dart';
import 'package:dart_example_01/services/persistance/mongo_service.dart';
import 'package:dart_frog/dart_frog.dart';

const debugMode = false;

Future<void> init(InternetAddress ip, int port) async {}

Future<HttpServer> run(Handler handler, InternetAddress ip, int port) async {
  logger.i('Server is running on port $port');
  final chandler = handler.use(
    provider<Future<DatabaseService>>((context) => DatabaseService.init()),
  );
  return serve(chandler, ip, port, poweredByHeader: null);
}
