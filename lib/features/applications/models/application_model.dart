class ApplicationModel {
  final String id;
  final String userId;
  final String schemeId;
  final String status; // 'Applied', 'Pending', 'Under Review', 'Approved', 'Rejected'
  final Map<String, String> uploadedDocuments; // e.g. {'Aadhaar': 'url'}
  final DateTime appliedAt;

  ApplicationModel({
    required this.id,
    required this.userId,
    required this.schemeId,
    required this.status,
    required this.uploadedDocuments,
    required this.appliedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'schemeId': schemeId,
      'status': status,
      'uploadedDocuments': uploadedDocuments,
      'appliedAt': appliedAt.toIso8601String(),
    };
  }

  factory ApplicationModel.fromMap(Map<String, dynamic> map, String id) {
    return ApplicationModel(
      id: id,
      userId: map['userId'] ?? '',
      schemeId: map['schemeId'] ?? '',
      status: map['status'] ?? 'Pending',
      uploadedDocuments: Map<String, String>.from(map['uploadedDocuments'] ?? {}),
      appliedAt: map['appliedAt'] != null 
          ? DateTime.parse(map['appliedAt']) 
          : DateTime.now(),
    );
  }
}
