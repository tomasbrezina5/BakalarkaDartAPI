import 'package:dart_example_01/misc/const.dart';
import 'package:dart_example_01/models/dataset/measurement_create.dart';
import 'package:dart_example_01/services/persistance/mongo_service.dart';
import 'package:mongo_dart/mongo_dart.dart';

class DataSetService {
  DataSetService({
    required this.database,
  });

  final DatabaseService database;

  Future<bool> addDataToDataset(String collectionName, MeasurementCreate data) async {
    try {
      if (!collectionName.startsWith('data_')) {
        return false;
      }
      await database.db.collection(collectionName).insertOne(data.toMongoJson());

      return true;
      
    } catch (e) {
      logger.e('ERROR in addDataToDataset: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getDataFromDataset(String collectionName) async {
    try {
      if (!collectionName.startsWith('data_')) {
        return [];
      }

      // Vytáhneme surová data z databáze
      final data = await database.db.collection(collectionName).find().toList();

      // Projdeme všechny záznamy a "vyčistíme" je
      final cleanedData = data.map((doc) {
        final cleanedDoc = <String, dynamic>{};
        
        doc.forEach((key, value) {
          if (value is DateTime) {
            // Převod času na standardní textový ISO formát
            cleanedDoc[key] = value.toIso8601String(); 
          } else if (value is ObjectId) {
            // Převod databázového ID na text
            cleanedDoc[key] = value.oid;
          } else {
            // Ostatní hodnoty (čísla, texty) necháme tak, jak jsou
            cleanedDoc[key] = value;
          }
        });
        
        return cleanedDoc;
      }).toList();

      return cleanedData; // Vracíme už vyčištěná data!
    } catch (e) {
      logger.e('ERROR in getDataFromDataset: $e');
      return [];
    }
  }

  // Zpracuje tělo, převede na model, uloží a vrátí hotová data pro odpověď
  Future<Map<String, dynamic>?> processAndAddData(String collectionName, Map<String, dynamic> body) async {
    final measurement = MeasurementCreate.fromJson(body);
    final success = await addDataToDataset(collectionName, measurement);

    if (success) {
      return {
        'message': 'Data inserted successfully',
        'collection': collectionName,
        'data': measurement.toJson(),
      };
    }
    return null; // Null znamená, že se to nepovedlo
  }

  // Zpracuje pole JSON objektů, převede je na modely a pošle k hromadnému zápisu
  Future<Map<String, dynamic>?> processAndAddBulkData(String collectionName, List<dynamic> bodyList) async {
    try {
      // Zparsujeme každý JSON v poli do naší "krabičky" MeasurementCreate
      final dataList = bodyList
          .map((e) => MeasurementCreate.fromJson(e as Map<String, dynamic>))
          .toList();

      final success = await addBulkDataToDataset(collectionName, dataList);

      if (success) {
        return {
          'message': '${dataList.length} records inserted successfully',
          'collection': collectionName,
          'count': dataList.length,
        };
      }
      return null;
    } catch (e) {
      logger.e('ERROR in processAndAddBulkData: $e');
      return null;
    }
  }

  // Získá data a rovnou je zabalí do té hezké struktury pro odpověď
  Future<Map<String, dynamic>> processAndGetData(String collectionName) async {
    final data = await getDataFromDataset(collectionName);
    return {
      'collection': collectionName,
      'count': data.length,
      'data': data,
    };
  }

  Future<bool> addBulkDataToDataset(String collectionName, List<MeasurementCreate> dataList) async {
    try {
      if (!collectionName.startsWith('data_')) {
        return false;
      }
      // Každou krabičku rozbalíme na MongoDB formát (sDateTime objektem pro Time Series)
      final mongoDocs = dataList.map((e) => e.toMongoJson()).toList();
      await database.insertMany(collectionName, mongoDocs);

      return true;

    } catch (e) {
      logger.e('ERROR in addBulkDataToDataset: $e');
      return false;
    }
  }
}
