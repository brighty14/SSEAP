class DocumentModel {
  final String id;
  final String documentName;
  final String fileName;
  final String url;
  final DateTime uploadedAt;
  final String schemeId;

  DocumentModel({
    required this.id,
    required this.documentName,
    required this.fileName,
    required this.url,
    required this.uploadedAt,
    required this.schemeId,
  });

  factory DocumentModel.fromMap(Map<String, dynamic> map, String id) {
    return DocumentModel(
      id: id,
      documentName: map['documentName'] ?? 'Unknown Document',
      fileName: map['fileName'] ?? '',
      url: map['url'] ?? '',
      uploadedAt: map['uploadedAt'] != null ? DateTime.parse(map['uploadedAt']) : DateTime.now(),
      schemeId: map['schemeId'] ?? '',
    );
  }
}
