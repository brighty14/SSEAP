import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/localization_provider.dart';
import '../providers/application_provider.dart';

class TrackStatusScreen extends StatefulWidget {
  const TrackStatusScreen({Key? key}) : super(key: key);

  @override
  State<TrackStatusScreen> createState() => _TrackStatusScreenState();
}

class _TrackStatusScreenState extends State<TrackStatusScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ApplicationProvider>().fetchMyApplications();
    });
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
      case 'accepted':
        return AppTheme.accentGreen;
      case 'rejected':
        return AppTheme.accentRed;
      case 'pending':
        return Colors.orange;
      case 'in progress':
      case 'under review':
        return Colors.purple;
      case 'applied':
      default:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final langCode = context.watch<LocalizationProvider>().locale.languageCode;
    final t = AppLocalizations(Locale(langCode));

    return Consumer<ApplicationProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.userApplications.isEmpty) {
          return Center(child: Text(t.translate('no_applications')));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: provider.userApplications.length,
          itemBuilder: (context, index) {
            final app = provider.userApplications[index];
            final color = _getStatusColor(app.status);

            return Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                title: Text('${t.translate('scheme_id_lbl')} ${app.schemeId}', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text("${t.translate('applied_on_lbl')} ${app.appliedAt.toLocal().toString().split(' ')[0]}"),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          t.translate(app.status.toLowerCase(), app.status).toUpperCase(),
                          style: TextStyle(color: color, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
                trailing: app.status != 'Approved' 
                    ? OutlinedButton(
                        onPressed: () => provider.withdrawApplication(app.id),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.accentRed,
                          side: const BorderSide(color: AppTheme.accentRed),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Text(t.translate('withdraw', 'Withdraw'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      )
                    : null,
              ),
            );
          },
        );
      },
    );
  }
}
