import 'package:bson/bson.dart';
import 'package:dart_example_01/misc/misc.dart';

class DataSetMeta {
  DataSetMeta({
    required this.collectionName,
    required this.note,
    DateTime? created,
    this.sessions = const [],
  }) {
    this.created = created ?? DateTime.now();
  }

  factory DataSetMeta.fromJson(Map<String, dynamic> json) {
    return DataSetMeta(
      collectionName: (json['name_of_collections'] ?? '') as String,
      note: (json['note'] ?? '') as String,
      created: json['date_of_creation'] != null
          ? DateTime.parse(json['date_of_creation'] as String)
          : DateTime.now(),
      sessions: (json['sessions'] as List?)?.map((e) => e.toString()).toList() ?? [],    
    );
  }

  String collectionName;
  String note;
  late DateTime created;
  List<String> sessions;

  Map<String, dynamic> toJson() {
    return {
      'name_of_collections': collectionName,
      'note': note,
      'date_of_creation': created.toIso8601String(),
      'sessions': sessions,
    };
  }
}

class ProjectCreate {
  ProjectCreate({
    required this.name,
    this.dataSets = const [],
    this.id,
    DateTime? created,
    this.authorizedUsers = const [], 
  }) {
    this.created = created ?? DateTime.now();
    dataSetCount = dataSets.length;
  }

  factory ProjectCreate.fromJson(Map<String, dynamic> json) {
    final list = (json['list_of_datasets'] as List?) ?? [];
    
    final dataSetsList = list
        .map((i) => DataSetMeta.fromJson(i as Map<String, dynamic>))
        .toList();

    return ProjectCreate(
      id: customObjectIdFromJsonNullable(json['_id']),
      name: (json['name'] ?? 'Unnamed Project') as String,
      dataSets: dataSetsList,
      created: json['date_of_creation'] != null
          ? DateTime.parse(json['date_of_creation'] as String)
          : DateTime.now(),
      authorizedUsers: (json['authorized_users'] as List?)?.map((e) => e.toString()).toList() ?? [],
    );
  }

  ObjectId? id;
  String name;
  late DateTime created;
  late int dataSetCount;
  List<DataSetMeta> dataSets;
  List<String> authorizedUsers; 


  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'name': name,
      'date_of_creation': created.toIso8601String(),
      'count_of_datasets': dataSets.length,
      'list_of_datasets': dataSets.map((e) => e.toJson()).toList(),
      'authorized_users': authorizedUsers,
    };
    if (id != null) {
      data['_id'] = customObjectIdToJsonNullable(id);
    } else {
      data['_id'] = ObjectId();
    }
    return data;
  }
}
