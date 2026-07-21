import 'package:dart_example_01/misc/const.dart';
import 'package:dart_example_01/models/service_api_account/service_api_account_create.dart';
import 'package:dart_example_01/models/user/user_db_model.dart';
import 'package:dart_example_01/services/persistance/mongo_service.dart';
import 'package:mongo_dart/mongo_dart.dart';

class ServiceApiAccountService {
  ServiceApiAccountService({
    required this.database,
  });

  final DatabaseService database;

  Future<ServiceApiAccountCreate?> addServiceApiAccount(ServiceApiAccountCreate data) async {
    try {
      final response = await database.insertOne('service_api_accounts', data.toJson());

      if (response.isSuccess && response.id != null) {
        data.id = response.id as ObjectId;
        logger.d('DEBUG: Service API Account created.');
        return data;
      }
      
      logger.e('DEBUG: Failed to insert Service API Account.');
      return null;
      
    } catch (e) {
      logger.e('ERROR in addServiceApiAccount: $e');
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getServiceAccounts(String projectId, User user) async {
    try {
      if (!ObjectId.isValidHexId(projectId)) return [];
      
      final isAdmin = user.roles?.contains(UserRole.sysAdmin) ?? false;

      // 1. Získáme z DB všechny nesmazané účty (nic víc tu nefiltrujeme)
      final allDocs = await database.db.collection('service_api_accounts').find({
        'soft_delete': false,
      }).toList();

      // 2. ZLATÝ HŘEB: Všechno bezpečně vyfiltrujeme v Dartu
      final accounts = allDocs.where((doc) {
        // A) Je to vůbec správný projekt?
        final dbProjectId = _extractIdString(doc['project_id']);
        if (dbProjectId != projectId) return false;

        // B) Pokud je to admin, pustíme ho (vrátíme true)
        if (isAdmin) return true;

        // C) Pokud to NENÍ admin, zkontrolujeme, jestli je to jeho token
        final dbAuthorId = _extractIdString(doc['author_id']);
        
        // Vytáhneme a ošetříme seznam others_users
        final rawOtherUsers = doc['other_users'] as List?;
        final dbOtherUsers = rawOtherUsers?.map(_extractIdString).toList() ?? [];

        // Přístup má jen ten, kdo je autor, nebo kdo je v seznamu other_users
        return dbAuthorId == user.id || dbOtherUsers.contains(user.id);
      }).toList();

      // 3. Format Output
      return accounts.map((acc) {
        return {
          ...acc,
          '_id': _extractIdString(acc['_id']), 
          'project_id': _extractIdString(acc['project_id']),
          'dataset_ids': (acc['dataset_ids'] as List?)?.map<String>(_extractIdString).toList() ?? [],
          'author_id': _extractIdString(acc['author_id']),
          'other_users': (acc['other_users'] as List?)?.map<String>(_extractIdString).toList() ?? [],
        };
      }).toList();

    } catch (e) {
      logger.e('CHYBA v getServiceAccounts: $e'); 
      return [];
    }
  }

  String _extractIdString(dynamic val) {
    if (val == null) return '';
    if (val is Map && val.containsKey(r'$oid')) {
      return val[r'$oid']?.toString() ?? '';
    }
    if (val is ObjectId) {
      return val.oid;
    }
    return val.toString();
  }

  // Delete Account (S kontrolou, zda už není smazaný)
  Future<bool> deleteServiceAccount(String accountId) async {
    try {
      if (!ObjectId.isValidHexId(accountId)) return false;
      
      final oid = ObjectId.fromHexString(accountId);

      // Najít dokument podle ID
      final doc = await database.db.collection('service_api_accounts').findOne(where.eq('_id', oid));

      // Pokud neexistuje VŮBEC, nebo už je označen jako SMAZANÝ -> vrátíme false (Not Found)
      if (doc == null || doc['soft_delete'] == true) {
        return false;
      }

      // Krok B: Pokud existuje a NENÍ smazaný, smažeme ho
      await database.db.collection('service_api_accounts').update(
        where.eq('_id', oid),
        modify.set('soft_delete', true),
      );

      return true;

    } catch (e) {
      return false;
    }
  }

  // Find Account by Token (Autentizace senzoru)
  Future<Map<String, dynamic>?> getAccountByToken(String token) async {
    try {
      // Hledáme účet, který má tento token a NENÍ smazaný
      final account = await database.db.collection('service_api_accounts').findOne(
        where.eq('permanent_token', token).eq('soft_delete', false),
      );

      return account;
    } catch (e) {
      return null;
    }
  }

  // Úprava účtu (Poznámka a aktivace/deaktivace)
  Future<bool> updateServiceAccount({
    required String accountId,
    required User user,
    String? note,
    bool? isActive,
  }) async {
    try {
      if (!ObjectId.isValidHexId(accountId)) return false;
      final oid = ObjectId.fromHexString(accountId);

      // 1. Najdeme token v databázi (musí existovat a nesmí být smazaný)
      final doc = await database.db.collection('service_api_accounts').findOne(
        where.eq('_id', oid).eq('soft_delete', false),
      );
      
      if (doc == null) return false;

      // 2. KONTROLA PRÁV: Může tento uživatel token upravovat?
      final isAdmin = user.roles?.contains(UserRole.sysAdmin) ?? false;
      final dbAuthorId = _extractIdString(doc['author_id']);
      final dbOtherUsers = (doc['other_users'] as List?)?.map(_extractIdString).toList() ?? [];

      // Pokud není admin, není autor a není ani v other_users -> zamítnuto!
      if (!isAdmin && dbAuthorId != user.id && !dbOtherUsers.contains(user.id)) {
        return false; 
      }

      // 3. PŘÍPRAVA ZMĚN (Co vlastně uživatel poslal?)
      var modifier = modify;
      var hasChanges = false;

      if (note != null) {
        modifier = modifier.set('note', note);
        hasChanges = true;
      }
      
      if (isActive != null) {
        modifier = modifier.set('is_active', isActive);
        hasChanges = true;
      }

      // Pokud neposlal ani note, ani isActive, nemáme co dělat
      if (!hasChanges) return true; 

      // 4. Uložení změn do databáze
      await database.db.collection('service_api_accounts').update(
        where.eq('_id', oid), 
        modifier,
      );
      
      return true;

    } catch (e) {
      logger.e('CHYBA v updateServiceAccount: $e');
      return false;
    }
  }

  // 6. Přidání / Odebrání "other user"
  // Nově vrací String? (null znamená, že je vše OK. Pokud vrátí text, je to chyba)
  Future<String?> manageOtherUser({
    required String accountId,
    required User requester,
    required String targetUserId,
    required bool isAdding,
  }) async {
    try {
      if (!ObjectId.isValidHexId(accountId) || !ObjectId.isValidHexId(targetUserId)) {
        return 'Invalid ID format'; // Neplatný formát
      }

      final oid = ObjectId.fromHexString(accountId);
      final targetOid = ObjectId.fromHexString(targetUserId);

      // 1. NOVINKA: Existuje vůbec ten uživatel, kterého chceme přidat?
      final targetUser = await database.db.collection('users').findOne(where.eq('_id', targetOid));
      if (targetUser == null) {
        return 'Target user does not exist in the database'; // Tady ho chytneme!
      }

      // 2. Najdeme token
      final doc = await database.db.collection('service_api_accounts').findOne(
        where.eq('_id', oid).eq('soft_delete', false),
      );
      
      if (doc == null) return 'Service account not found';

      // 3. KONTROLA PRÁV: Jen Autor nebo Admin může rozdávat/brat práva
      final isAdmin = requester.roles?.contains(UserRole.sysAdmin) ?? false;
      final dbAuthorId = _extractIdString(doc['author_id']);

      if (!isAdmin && dbAuthorId != requester.id) {
        return 'You do not have permission to modify this account'; 
      }

      // 4. Magie MongoDB
      final modifier = isAdding 
          ? modify.push('other_users', targetOid) 
          : modify.pull('other_users', targetOid);

      // 5. Uložení
      await database.db.collection('service_api_accounts').update(
        where.eq('_id', oid), 
        modifier,
      );

      return null; // ÚSPĚCH! Žádná chyba se nestala.
    } catch (e) {
      logger.e('CHYBA v manageOtherUser: $e');
      return 'Internal server error';
    }
  }
}
