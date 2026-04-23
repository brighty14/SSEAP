import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../models/scheme_model.dart';
import '../../applications/screens/apply_scheme_screen.dart';
import '../../applications/providers/application_provider.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/localization_provider.dart';
import 'package:provider/provider.dart';

class SchemeDetailsScreen extends StatelessWidget {
  final SchemeModel scheme;

  const SchemeDetailsScreen({Key? key, required this.scheme}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final langCode = context.watch<LocalizationProvider>().locale.languageCode;
    final t = AppLocalizations(Locale(langCode));

    return Scaffold(
      appBar: AppBar(
        title: Text(t.translate("${scheme.category.replaceAll(' ', '_').toLowerCase()}_cat", scheme.category), style: const TextStyle(fontSize: 16)),
        backgroundColor: AppTheme.primary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Section
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primary, Colors.blueAccent.withOpacity(0.8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      scheme.category.toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    t.translate('${scheme.id}_title', scheme.title),
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white, height: 1.2),
                  ),
                ],
              ),
            ).animate().slideY(begin: -0.2, end: 0).fadeIn(),

            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Description
                  Text(t.translate('about_scheme', 'About the Scheme'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                  const SizedBox(height: 8),
                  Text(
                    t.translate('${scheme.id}_desc', scheme.description),
                    style: const TextStyle(fontSize: 15, color: Colors.black87, height: 1.5),
                  ),
                  const SizedBox(height: 24),

                  // Benefits
                  Text(t.translate('key_benefits', 'Key Benefits'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.green.withOpacity(0.3)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.star, color: Colors.green, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            t.translate('${scheme.id}_benefits', scheme.benefits),
                            style: const TextStyle(fontSize: 15, color: Colors.green, fontWeight: FontWeight.w600, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ).animate().slideX(begin: -0.1, end: 0).fadeIn(delay: 100.ms),
                  const SizedBox(height: 24),

                  // Required Documents
                  Text(t.translate('req_docs', 'Required Documents'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                  const SizedBox(height: 12),
                  if (scheme.requiredDocuments.isEmpty)
                    Text(t.translate('no_docs_req', 'No specific documents required.'), style: const TextStyle(color: Colors.grey, fontStyle: FontStyle.italic))
                  else
                    ...scheme.requiredDocuments.map((doc) => Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Row(
                            children: [
                              const Icon(Icons.document_scanner_outlined, color: AppTheme.primary, size: 20),
                              const SizedBox(width: 12),
                              Text(t.translate(doc.toLowerCase().replaceAll(' ', '_'), doc), style: const TextStyle(fontSize: 15)),
                            ],
                          ),
                        )).toList(),
                  
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ],
        ),
      ),
      // Bottom Apply Button
      bottomNavigationBar: Consumer<ApplicationProvider>(
        builder: (context, appProvider, child) {
          final hasApplied = appProvider.userApplications.any((app) => app.schemeId == scheme.id);
          
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), offset: const Offset(0, -4), blurRadius: 10)],
            ),
            child: ElevatedButton(
              onPressed: hasApplied ? null : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ApplySchemeScreen(scheme: scheme)),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                backgroundColor: hasApplied ? Colors.grey : AppTheme.accentGreen,
                disabledBackgroundColor: Colors.grey.shade300,
              ),
              child: Text(hasApplied ? t.translate('already_applied', 'Already Applied') : t.translate('apply'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: hasApplied ? Colors.grey.shade600 : Colors.white)),
            ),
          );
        },
      ),
    );
  }
}
