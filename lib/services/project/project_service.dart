import 'package:dart_example_01/misc/const.dart';
import 'package:dart_example_01/models/dataset/dataset_create.dart';
import 'package:dart_example_01/models/project/project_create.dart';
import 'package:dart_example_01/services/persistance/mongo_service.dart';
import 'package:mongo_dart/mongo_dart.dart';

class ProjectService {
  ProjectService({
    required this.database,
  });

  final DatabaseService database;

  Future<ProjectCreate?> addProject(ProjectCreate data) async {
    try {
      final response = await database.insertOne('projects', data.toJson());

      if (response.isSuccess && response.id != null) {
        data.id = response.id as ObjectId;
        logger.d('DEBUG: Project created with name: ${data.name}');
        return data;
      }
      
      logger.e('DEBUG: Failed to insert project.');
      return null;
      
    } catch (e) {
      logger.e('ERROR in addProject: $e');
      return null;
    }
  }

  Future<List<ProjectCreate>> getAllProjects() async {
    try {
      final data = await database.getAll('projects');
      return data.map(ProjectCreate.fromJson).toList();
    } catch (e) {
      logger.e('ERROR in getAllProjects: $e');
      return [];
    }
  }

  /// Aktualizuje projekt podle ID
  Future<bool> updateProject(String id, Map<String, dynamic> updates) async {
    try {
      if (!ObjectId.isValidHexId(id)) {
        return false;
      }
      
      final objectId = ObjectId.fromHexString(id);
      final selector = where.id(objectId);
      
      final modifier = modify;
      updates.forEach(modifier.set);

      await database.db.collection('projects').update(selector, modifier);

      return true;
    } catch (e) {
      logger.e('ERROR in updateProject: $e');
      return false;
    }
  }

  /// Přidá uživatele (userId) do seznamu authorized_users v projektu (projectId)
  Future<bool> addUserToProject(String projectId, String userIdToAdd) async {
    try {
      // 1. Ověření formátu ID (projektu i uživatele)
      if (!ObjectId.isValidHexId(projectId) || !ObjectId.isValidHexId(userIdToAdd)) {
        logger.w('Invalid ID format for project or user');
        return false;
      }
      
      final projectObjectId = ObjectId.fromHexString(projectId);
      final userObjectId = ObjectId.fromHexString(userIdToAdd);

      // KONTROLA: Existuje ten uživatel v DB? 
      final userExists = await database.db.collection('users').findOne(where.id(userObjectId));
      
      if (userExists == null) {
        logger.w('AddUserToProject failed: User $userIdToAdd does not exist in database.');
        return false;
      }

      final selector = where.id(projectObjectId);
      
      final modifier = modify.addToSet('authorized_users', userIdToAdd); 

      final result = await database.db.collection('projects').update(selector, modifier);
      
      if (result['n'] == 0) {
         logger.w('AddUserToProject failed: Project $projectId not found.');
         return false;
      }

      return true;
    } catch (e) {
      logger.e('ERROR addUserToProject: $e');
      return false;
    }
  }

  Future<bool> deleteProject(String id) async {
    try {
      if (!ObjectId.isValidHexId(id)) return false;
      
      final objectId = ObjectId.fromHexString(id);
      
      await database.deleteOne('projects', objectId);

      return true;
    } catch (e) {
      logger.e('ERROR deleteProject: $e');
      return false;
    }
  }

  /// Přidá nový dataset (záznam o senzoru) do projektu a fyzicky vytvoří Time Series kolekci
  Future<Map<String, dynamic>?> addDatasetToProject(String projectId, DatasetCreate datasetData) async {
    try {
      if (!ObjectId.isValidHexId(projectId)) return null;
      
      final objectId = ObjectId.fromHexString(projectId);
      final selector = where.id(objectId);

      // Vygenerujeme unikátní název kolekce, kam se budou ukládat data
      final uniqueCollectionName = 'data_${ObjectId().oid}';

      // Vytvoříme Time Series Kolekci
      // Název datasetu (např. 'Teploměr') použijeme jako zařízení (device),
      // Poznámku použijeme jako info pro katalog.
      final tsCreated = await database.createTimeSeriesCollection(
        uniqueCollectionName, 
        datasetData.note, 
        [datasetData.name], 
      );

      if (!tsCreated) {
        logger.e('Failed to create Time Series collection or Catalog entry.');
        return null; // Pokud se fyzické vytvoření nepovedlo, nepokračujeme
      }

      final metaToSave = {
        'name_of_collections': uniqueCollectionName, 
        'note': '${datasetData.name} | ${datasetData.note}', 
        'date_of_creation': DateTime.now().toIso8601String(),
      };

      // Vložíme do pole 'list_of_datasets' v projektu
      final modifier = modify
          .push('list_of_datasets', metaToSave)
          .inc('count_of_datasets', 1);

      await database.db.collection('projects').update(selector, modifier);

      return {
        'dataset_collection_name': uniqueCollectionName,
        'dataset_info': metaToSave,
      };

    } catch (e) {
      logger.e('ERROR addDatasetToProject: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> getProjectById(String id) async {
    try {
      if (!ObjectId.isValidHexId(id)) return null;
      
      final objectId = ObjectId.fromHexString(id);
      
      // findOne najde právě jeden záznam
      final project = await database.db.collection('projects').findOne(where.id(objectId));

      return project;
    } catch (e) {
      logger.e('ERROR getProjectById: $e');
      return null;
    }
  }

  /// Přidá název nové session do konkrétního datasetu v projektu
  Future<bool> addSessionToDataset(String projectId, String collectionName, String sessionName) async {
    try {
      if (!ObjectId.isValidHexId(projectId)) return false;
      final oid = ObjectId.fromHexString(projectId);

      final selector = where
          .id(oid)
          .eq('list_of_datasets.name_of_collections', collectionName);

      final modifier = modify.addToSet(r'list_of_datasets.$.sessions', sessionName);

      await database.db.collection('projects').update(selector, modifier);

      return true;

    } catch (e) {
      logger.e('ERROR addSessionToDataset: $e');
      return false;
    }
  }

  /// Získá seznam sessions pro daný dataset
  Future<List<String>> getDatasetSessions(String projectId, String collectionName) async {
    try {
      if (!ObjectId.isValidHexId(projectId)) return [];
      final oid = ObjectId.fromHexString(projectId);

      // Najdeme projekt
      final projectDoc = await database.db.collection('projects').findOne(where.id(oid));

      if (projectDoc == null) return [];

      // Projdeme datasety a najdeme ten správný
      final datasets = projectDoc['list_of_datasets'] as List?;
      if (datasets == null) return [];

      for (final rawDs in datasets) {
        final ds = rawDs as Map<String, dynamic>;
        
        if (ds['name_of_collections'] == collectionName) {
          return (ds['sessions'] as List?)?.map((e) => e.toString()).toList() ?? [];
        }
      }
      return [];

    } catch (e) {
       logger.e('ERROR getDatasetSessions: $e');
      return [];
    }
  }
}
