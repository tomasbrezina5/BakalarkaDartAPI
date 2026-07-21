import 'package:bson/bson.dart';
import 'package:dart_example_01/misc/misc.dart';

class ServiceApiAccountCreate {
  ServiceApiAccountCreate({
    required this.projectId,
    required this.datasetIds,
    required this.permanentToken,
    required this.authorId, // Kdo to vytvořil
    this.isActive = true,   // Zapnuto/Vypnuto (defaultně zapnuto)
    this.note = '',         // Poznámka (defaultně prázdná)
    this.otherUsers = const [], // Další správci (defaultně prázdný list)
    this.id,
    this.softDelete = false,
  });

  factory ServiceApiAccountCreate.fromJson(Map<String, dynamic> json) {
    // Parsování seznamu datasetů
    final datasetIdsList = (json['dataset_ids'] as List?)
            ?.map(customObjectIdFromJson)
            .toList() ?? [];

    // Parsování seznamu dalších uživatelů
    final otherUsersList = (json['other_users'] as List?)
            ?.map(customObjectIdFromJson)
            .toList() ?? [];

    return ServiceApiAccountCreate(
      id: customObjectIdFromJsonNullable(json['_id']),
      projectId: customObjectIdFromJson(json['project_id']),
      datasetIds: datasetIdsList,
      permanentToken: json['permanent_token'] as String,
      authorId: customObjectIdFromJson(json['author_id']), // NOVÉ
      isActive: json['is_active'] as bool? ?? true,        // NOVÉ
      note: json['note'] as String? ?? '',                 // NOVÉ
      otherUsers: otherUsersList,                          // NOVÉ
      softDelete: json['soft_delete'] as bool? ?? false,
    );
  }

  ObjectId? id;
  ObjectId projectId;          
  List<ObjectId> datasetIds;   
  String permanentToken;       
  bool softDelete;             

  // --- NOVÁ POLE ---
  ObjectId authorId;
  bool isActive;
  String note;
  List<ObjectId> otherUsers;

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'project_id': customObjectIdToJson(projectId),
      'dataset_ids': datasetIds.map(customObjectIdToJson).toList(),
      'permanent_token': permanentToken,
      'soft_delete': softDelete,
      // --- NOVÁ POLE ---
      'author_id': customObjectIdToJson(authorId),
      'is_active': isActive,
      'note': note,
      'other_users': otherUsers.map(customObjectIdToJson).toList(),
    };

    if (id != null) {
      data['_id'] = customObjectIdToJsonNullable(id);
    } else {
      data['_id'] = ObjectId(); // Tohle ObjectId().toHexString() by normálně dělalo bordel, ale nechávám tvůj původní styl.
    }

    return data;
  }
}
