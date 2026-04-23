import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import '../../../core/theme/app_theme.dart';
import '../../dashboard/models/scheme_model.dart';
import '../providers/application_provider.dart';
import '../../documents/providers/document_provider.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/localization_provider.dart';

class ApplySchemeScreen extends StatefulWidget {
  final SchemeModel scheme;

  const ApplySchemeScreen({Key? key, required this.scheme}) : super(key: key);

  @override
  State<ApplySchemeScreen> createState() => _ApplySchemeScreenState();
}

class _ApplySchemeScreenState extends State<ApplySchemeScreen> {
  // Map each required document name to its selected File
  final Map<String, File> _selectedDocuments = {};
  // Track documents already present in the user's account
  final Map<String, String> _existingDocuments = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final allDocs = context.read<DocumentProvider>().userDocuments;
      setState(() {
        for (String req in widget.scheme.requiredDocuments) {
          try {
            final existing = allDocs.firstWhere((d) => d.documentName == req);
            _existingDocuments[req] = existing.url;
          } catch (e) {}
        }
      });
    });
  }

  Future<void> _pickFileForDocument(String docName) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'png', 'jpeg'],
    );

    if (result != null && result.paths.isNotEmpty) {
      setState(() {
        _selectedDocuments[docName] = File(result.paths.first!);
      });
    }
  }

  void _submitApplication() async {
    // Validate that ALL required documents for this specific scheme have been uploaded
    for (String docReq in widget.scheme.requiredDocuments) {
      if (!_selectedDocuments.containsKey(docReq) && !_existingDocuments.containsKey(docReq)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Please upload required document: $docReq'), backgroundColor: AppTheme.accentRed),
        );
        return;
      }
    }

    // Submit the list of files to the provider
    final success = await context.read<ApplicationProvider>().applyForScheme(
          widget.scheme.id,
          _selectedDocuments,
          _existingDocuments,
        );

    if (success && mounted) {
      context.read<DocumentProvider>().fetchMyDocuments();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Application submitted successfully!'), backgroundColor: Colors.green),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to submit application. Please try again.'), backgroundColor: AppTheme.accentRed),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final langCode = context.watch<LocalizationProvider>().locale.languageCode;
    final t = AppLocalizations(Locale(langCode));

    return Scaffold(
      appBar: AppBar(title: Text('${t.translate('apply')}: ${t.translate('${widget.scheme.id}_title', widget.scheme.title)}')),
      body: Consumer<ApplicationProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.primary));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.translate('req_docs', 'Required Documents'),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        t.translate('upload_instruction', 'Please upload clear copies (PDF, JPG, PNG) of the following documents to process your application.'),
                        style: const TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                // Dynamically build the upload fields based on the scheme's requirements
                if (widget.scheme.requiredDocuments.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: Text(t.translate('no_docs_req', 'No documents required for this scheme!'), style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold))),
                  )
                else
                  ...widget.scheme.requiredDocuments.map((docName) {
                    final transKey = docName.toLowerCase().replaceAll(' ', '_');
                    final translatedDocName = t.translate(transKey, docName);
                    
                    final isNewlySelected = _selectedDocuments.containsKey(docName);
                    final isExisting = _existingDocuments.containsKey(docName);
                    final hasFile = isNewlySelected || isExisting;
                    final file = _selectedDocuments[docName];
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: hasFile ? Colors.green : Colors.grey.shade300, width: 1.5),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: hasFile ? Colors.green.withOpacity(0.1) : AppTheme.primary.withOpacity(0.1),
                              child: Icon(
                                hasFile ? Icons.check_circle : Icons.description,
                                color: hasFile ? Colors.green : AppTheme.primary,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(translatedDocName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                  if (isNewlySelected)
                                    Text(
                                      file!.path.split(Platform.pathSeparator).last,
                                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    )
                                  else if (isExisting)
                                    Text(
                                      t.translate('already_uploaded', 'Already uploaded from previous scheme'),
                                      style: const TextStyle(fontSize: 12, color: Colors.green),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                ],
                              ),
                            ),
                            if (isNewlySelected)
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: AppTheme.accentRed),
                                onPressed: () => setState(() => _selectedDocuments.remove(docName)),
                              )
                            else if (isExisting)
                              ElevatedButton(
                                onPressed: () => _pickFileForDocument(docName),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange.withOpacity(0.1),
                                  foregroundColor: Colors.orange,
                                  elevation: 0,
                                ),
                                child: Text(t.translate('update', 'Update')),
                              )
                            else
                              ElevatedButton(
                                onPressed: () => _pickFileForDocument(docName),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primary.withOpacity(0.1),
                                  foregroundColor: AppTheme.primary,
                                  elevation: 0,
                                ),
                                child: Text(t.translate('upload', 'Upload')),
                              ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _submitApplication,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(t.translate('submit_application', 'Submit Final Application'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
