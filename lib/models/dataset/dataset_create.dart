
class DatasetCreate {
  
  DatasetCreate({
    required this.name,
    this.note = '',
  });

  factory DatasetCreate.fromJson(Map<String, dynamic> json) {
    return DatasetCreate(
      name: (json['name'] ?? 'Unnamed Dataset') as String,
      note: (json['note'] ?? '') as String,
    );
  }

  final String name;
  final String note;
}
