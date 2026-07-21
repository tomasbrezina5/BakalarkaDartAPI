import 'package:bson/bson.dart';

Map<String, String> customObjectIdToJsonNullable(ObjectId? id) {
  if (id == null) return {};
  final idMap = <String, String>{r'$oid': id.oid};
  return idMap;
}

ObjectId? customObjectIdFromJsonNullable(dynamic id) {
  if (id is ObjectId) return id;
  if (id == null) return null;
  return ObjectId.parse(id.toString());
}

Map<String, String> customObjectIdToJson(ObjectId id) {
  final idMap = <String, String>{r'$oid': id.oid};
  return idMap;
}

ObjectId customObjectIdFromJson(dynamic id) {
  if (id is ObjectId) return id;
  if (id == null) throw Exception('id is null');
  return ObjectId.parse(id.toString());
}

/// List of ObjectIds from Json
List<ObjectId> objectIdListFromDynamicList(List<dynamic> list) {
  return list.map((e) {
    if (e.runtimeType == ObjectId) return e as ObjectId;
    return ObjectId.parse(e.toString());
  }).toList();
}
