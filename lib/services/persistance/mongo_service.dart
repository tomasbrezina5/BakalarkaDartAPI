import 'package:dart_example_01/misc/const.dart';
import 'package:dart_example_01/misc/env.dart';
import 'package:mongo_dart/mongo_dart.dart';

/// DatabaseService is a class that provides methods to interact with a MongoDB database.
class DatabaseService {
  DatabaseService._({required this.mongo});

  /// mongo is a MongoDB database connection.
  final Db mongo;
  Db get db => mongo;

  /// init creates connection and returns a new DatabaseService.
  static Future<DatabaseService> init() async {
    final mongoConnectionString = Env().mongoConnectionString;
    final mongo = await Db.create(
      mongoConnectionString,
    );
    return DatabaseService._(mongo: mongo);
  }

  /// connect opens a connection to the database.
  Future<void> connect() async {
    if (!mongo.isConnected) {
      await mongo.open();
    }
  }

  /// close closes the connection to the database.
  Future<void> close() async {
    if (mongo.isConnected) {
      await mongo.close();
    }
  }

  /// watches for update in collection
  Stream<dynamic> watchForUpdate(String collectionName, String fieldName, dynamic value) {
    if (!mongo.isConnected) {
      throw Exception('Database is not connected');
    }
    final pipeline = AggregationPipelineBuilder().addStage(Match(where.eq(fieldName, value).map[r'$query']));
    return mongo.collection(collectionName).watch(pipeline);
  }

  /// watches for bulk update in collection
  Stream<dynamic> watchBulkForUpdate(String collectionName, List<ObjectId> ids) {
    if (!mongo.isConnected) {
      throw Exception('Database is not connected');
    }
    final pipeline = AggregationPipelineBuilder()
        .addStage(Match(where.oneFrom('fulldocument._id', ids).map[r'$query']))
        .addStage(Match(where.ne('deleted', true).map[r'$query']));
    return mongo.collection(collectionName).watch(pipeline, changeStreamOptions: ChangeStreamOptions(fullDocument: 'updateLookup'));
  }

  /// watches for update by property
  Stream<dynamic> watchForUpdateByProperty(String collectionName, String fieldName, dynamic value) {
    if (!mongo.isConnected) {
      throw Exception('Database is not connected');
    }
    final pipeline = AggregationPipelineBuilder()
        .addStage(Match(where.eq('fullDocument.$fieldName', value).map[r'$query']))
        .addStage(Match(where.ne('deleted', true).map[r'$query']));
    return mongo.collection(collectionName).watch(pipeline, changeStreamOptions: ChangeStreamOptions(fullDocument: 'updateLookup'));
  }

  /// getAll returns all documents from a collection.
  Future<List<Map<String, dynamic>>> getAll(String collectionName, {String? sortBy, bool? descending}) async {
    sortBy ??= '_id';
    descending ??= false;
    if (!mongo.isConnected) await mongo.open();
    final result = await mongo.collection(collectionName).find(where.ne('deleted', true).sortBy(sortBy, descending: descending)).toList();
    return result;
  }

  /// getByProperty returns documents from a collection filtered by a property.
  Future<List<Map<String, dynamic>>> getByProperty(String collectionName, String fieldName, dynamic value) async {
    if (!mongo.isConnected) await mongo.open();
    final result = await mongo
        .collection(collectionName)
        .find(where.eq(fieldName, value).ne('deleted', true).sortBy('_id', descending: true))
        .toList();
    return result;
  }

  /// getByProperty returns documents from a collection filtered by a property.
  Future<List<Map<String, dynamic>>> geByPropertyList(String collectionName, String fieldName, List<dynamic> values) async {
    if (!mongo.isConnected) await mongo.open();
    final result = await mongo
        .collection(collectionName)
        .find(where.oneFrom(fieldName, values).ne('deleted', true).sortBy('_id', descending: true))
        .toList();
    return result;
  }

  /// getByProperties returns documents from a collection filtered by properties.
  Future<List<dynamic>> getByProperties(String collectionName, Map<String, dynamic> properties) async {
    if (!mongo.isConnected) await mongo.open();
    var selectorBuilder = where;
    properties.forEach((key, value) {
      selectorBuilder = selectorBuilder.eq(key, value);
    });
    final result =
        await mongo.collection(collectionName).find(selectorBuilder.ne('deleted', true).sortBy('_id', descending: true)).toList();
    return result;
  }

  /// getOneByProperties returns one document from a collection filtered by properties.
  Future<Map<String, dynamic>?> getOneByProperties(
    String collectionName,
    Map<String, dynamic> properties, {
    String? sortBy,
    bool descending = false,
  }) async {
    if (!mongo.isConnected) await mongo.open();
    var selectorBuilder = where;
    properties.forEach((key, value) {
      selectorBuilder = selectorBuilder.eq(key, value);
    });
    if (sortBy != null) {
      selectorBuilder.sortBy(sortBy, descending: descending);
    }
    final result = await mongo.collection(collectionName).findOne(selectorBuilder.ne('deleted', true));
    return result;
  }

  /// updateOnePropertyByField updates a property of a document found by a specific field.
  Future<WriteResult> updateOnePropertyByField(String collectionName, String searchField, dynamic searchValue, String updateField, dynamic updateValue) async {
    if (!mongo.isConnected) await mongo.open();
    final col = await mongo.collection(collectionName).updateOne(
      where.eq(searchField, searchValue), 
      ModifierBuilder().set(updateField, updateValue),
    );
    return col;
  }

  /// getOneByProperty returns one document from a collection filtered by a property.
  Future<Map<String, dynamic>?> getOneByProperty(String collectionName, String fieldName, dynamic value) async {
    if (!mongo.isConnected) await mongo.open();
    final result = await mongo.collection(collectionName).findOne(where.eq(fieldName, value).ne('deleted', true));
    return result;
  }

  /// getById returns one document from a collection filtered by id.
  Future<Map<String, dynamic>?> getById(String collectionName, ObjectId id) async {
    if (!mongo.isConnected) await mongo.open();
    final result = await mongo.collection(collectionName).findOne(where.id(id));
    return result;
  }

  /// insertOne inserts a document into a collection.
  Future<WriteResult> insertOne(String collectionName, Map<String, dynamic> document) async {
    if (!mongo.isConnected) await mongo.open();
    final col = await mongo.collection(collectionName).insertOne(document);
    return col;
  }

  /// updateOneProperty updates a property of a document in a collection.
  Future<WriteResult> updateOneProperty(String collectionName, ObjectId id, String field, dynamic value) async {
    if (!mongo.isConnected) await mongo.open();
    final col = await mongo.collection(collectionName).updateOne(where.id(id), ModifierBuilder().set(field, value));
    return col;
  }

  /// updateOne updates a document in a collection.
  Future<WriteResult> updateOne(String collectionName, ObjectId id, Map<String, dynamic> data) async {
    if (!mongo.isConnected) await mongo.open();
    data.remove('_id');
    final col = await mongo.collection(collectionName).replaceOne(where.id(id), data);
    return col;
  }

  /// deleteOne deletes a document from a collection.
  Future<WriteResult> deleteOne(String collectionName, ObjectId id) async {
    if (!mongo.isConnected) await mongo.open();
    final col = await mongo.collection(collectionName).updateOne(where.id(id), ModifierBuilder().set('deleted', true));
    return col;
  }

  /// deleteOne deletes a document from a collection.
  Future<WriteResult> hardDeleteOne(String collectionName, ObjectId id) async {
    if (!mongo.isConnected) await mongo.open();
    final col = await mongo.collection(collectionName).deleteOne(where.id(id));
    return col;
  }

  /// deleteOne deletes a document from a collection.
  Future<dynamic> deleteOneByProperty(String collectionName, String property, dynamic value) async {
    if (!mongo.isConnected) await mongo.open();
    final col = await mongo.collection(collectionName).updateOne(where.eq(property, value), ModifierBuilder().set('deleted', true));
    return col;
  }

  /// hardDeleteOneByProperty deletes a document from a collection.
  Future<dynamic> hardDeleteOneByProperty(String collectionName, String property, String value) async {
    if (!mongo.isConnected) await mongo.open();
    final col = await mongo.collection(collectionName).deleteOne(where.eq(property, value));
    return col;
  }

  /// Find one whit modern find ...
  /// Example of query : final query = where.eq('students', studentsId);
  /// Select one item which contain the id in document array students
  Future<dynamic> modernFindOne(String collectionName, SelectorBuilder query) async {
    if (!mongo.isConnected) await mongo.open();
    final col = await mongo.collection(collectionName).modernFindOne(selector: query);
    return col;
  }

  /// Vytvoří speciální Time Series kolekci a uloží info do katalogu DataCollectionInfo.
  Future<bool> createTimeSeriesCollection(String collectionName, String info, List<String> devices) async {
    if (!mongo.isConnected) await mongo.open();

    try {
      // Založení Time Series Kolekce v MongoDB přes nativní příkaz
      final command = {
        'create': collectionName,
        'timeseries': {
          'timeField': 'TimeStamp',
          'metaField': 'Meta',
          'granularity': 'seconds',
        },
      };

      // TADY JE OPRAVA: Použijeme oficiální metodu executeDbCommand
      final result = await mongo.collection(r'$cmd').findOne(command);

      // Zkontrolujeme, jestli vůbec nějaký výsledek přišel (jestli není null)
      if (result == null) {
         logger.e('Failed to create TS collection: No response from database.');
         return false;
      }

      // Teď už Dart na 100 % ví, že result NENÍ null, takže zmizí chyby
      // a nechá tě bezpečně zkontrolovat, jestli se příkaz v databázi povedl
      if (result['ok'] != 1.0 && result['ok'] != 1 && result['codeName'] != 'NamespaceExists') {
         logger.e('Failed to create TS collection: ${result['errmsg']}');
         return false; 
      }

      final catalogEntry = {
        'collection_name': collectionName,
        'devices': devices,
        'info': info,
        'created_at': DateTime.now().toIso8601String(),
      };

      await mongo.collection('DataCollectionInfo').insertOne(catalogEntry);

      return true;
    } catch (e) {
      logger.e('ERROR creating Time Series collection: $e');
      return false;
    }
  }

  /// insertMany inserts multiple documents into a collection.
  Future<BulkWriteResult> insertMany(String collectionName, List<Map<String, dynamic>> documents) async {
    if (!mongo.isConnected) await mongo.open();
    final col = await mongo.collection(collectionName).insertMany(documents);
    return col;
  }
}
