class SchemeModel {
  final String id;
  final String title;
  final String description;
  final String benefits;
  final String category;
  
  // Dynamic Document requirements
  final List<String> requiredDocuments;

  // Eligibility logic as simple string maps for client-side filtering
  final List<String> eligibleOccupations;
  final List<String> eligibleGenders;
  final List<String> eligibleIncomeLevels;

  SchemeModel({
    required this.id,
    required this.title,
    required this.description,
    required this.benefits,
    required this.category,
    required this.requiredDocuments,
    required this.eligibleOccupations,
    required this.eligibleGenders,
    required this.eligibleIncomeLevels,
  });

  factory SchemeModel.fromMap(Map<String, dynamic> map, String id) {
    return SchemeModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      benefits: map['benefits'] ?? '',
      category: map['category'] ?? 'General',
      requiredDocuments: List<String>.from(map['requiredDocuments'] ?? []),
      eligibleOccupations: List<String>.from(map['eligibleOccupations'] ?? []),
      eligibleGenders: List<String>.from(map['eligibleGenders'] ?? []),
      eligibleIncomeLevels: List<String>.from(map['eligibleIncomeLevels'] ?? []),
    );
  }
}
