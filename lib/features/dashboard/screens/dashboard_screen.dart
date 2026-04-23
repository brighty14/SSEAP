import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import 'dart:convert';
import '../../profile/providers/profile_provider.dart';
import '../providers/scheme_provider.dart';
import '../models/scheme_model.dart';
import '../../applications/screens/track_status_screen.dart';
import '../../applications/screens/apply_scheme_screen.dart';
import 'scheme_details_screen.dart';
import 'package:go_router/go_router.dart';
import '../../auth/providers/auth_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/localization/localization_provider.dart';
import '../../../core/localization/app_localizations.dart';
import '../../documents/screens/uploads_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileProvider>().fetchProfile();
      context.read<SchemeProvider>().fetchSchemes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final langCode = context.watch<LocalizationProvider>().locale.languageCode;
    final t = AppLocalizations(Locale(langCode));

    return Scaffold(
      appBar: AppBar(
        title: Text(t.translate('title'), style: const TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      drawer: _buildDrawer(context, t, langCode),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildSchemesList(t),
          const TrackStatusScreen(),
          const UploadsScreen(),
        ],
      ),
      extendBody: true, // Needed for floating nav bar to sit over the body nicely
      bottomNavigationBar: Container(
        margin: const EdgeInsets.only(left: 20, right: 20, bottom: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withOpacity(0.15),
              blurRadius: 30,
              offset: const Offset(0, 10),
            )
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            selectedItemColor: AppTheme.primary,
            unselectedItemColor: Colors.grey.shade400,
            showSelectedLabels: true,
            showUnselectedLabels: false,
            elevation: 0,
            backgroundColor: Colors.white,
            type: BottomNavigationBarType.fixed,
            onTap: (index) => setState(() => _currentIndex = index),
            items: [
              BottomNavigationBarItem(icon: const Icon(Icons.dashboard_customize_outlined), activeIcon: const Icon(Icons.dashboard_customize), label: t.translate('schemes')),
              BottomNavigationBarItem(icon: const Icon(Icons.track_changes_outlined), activeIcon: const Icon(Icons.track_changes), label: t.translate('track')),
              BottomNavigationBarItem(icon: const Icon(Icons.file_copy_outlined), activeIcon: const Icon(Icons.file_copy), label: t.translate('uploads')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, AppLocalizations t, String langCode) {
    return Consumer<ProfileProvider>(
      builder: (context, provider, child) {
        final profile = provider.userProfile;
        
        ImageProvider? avatarImage;
        if (profile?.profilePic != null && profile!.profilePic!.isNotEmpty) {
          try {
            if (profile.profilePic!.startsWith('http')) {
              avatarImage = NetworkImage(profile.profilePic!);
            } else {
              avatarImage = MemoryImage(base64Decode(profile.profilePic!));
            }
          } catch (e) {
            avatarImage = null;
          }
        }
        
        return Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              UserAccountsDrawerHeader(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.primary, Colors.blueAccent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.white,
                  backgroundImage: avatarImage,
                  child: avatarImage == null 
                      ? const Icon(Icons.person, size: 40, color: AppTheme.primary) 
                      : null,
                ),
                accountName: Text(profile?.name ?? t.translate('guest'), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
                accountEmail: Text(profile?.phone ?? '', style: const TextStyle(color: Colors.white70)),
              ),
              ListTile(
                leading: const Icon(Icons.edit, color: AppTheme.primary),
                title: Text(t.translate('update_profile')),
                onTap: () {
                  Navigator.pop(context);
                  context.push('/profile_setup');
                },
              ),
              ListTile(
                leading: const Icon(Icons.phone, color: AppTheme.primary),
                title: Text(t.translate('change_number')),
                onTap: () async {
                  context.read<AuthProvider>().resetState();
                  if (context.mounted) {
                    context.go('/login');
                  }
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.language, color: AppTheme.primary),
                title: Text(t.translate('language')),
                trailing: DropdownButton<String>(
                  value: langCode,
                  underline: const SizedBox(),
                  items: const [
                    DropdownMenuItem(value: 'en', child: Text('English')),
                    DropdownMenuItem(value: 'ta', child: Text('தமிழ்')),
                    DropdownMenuItem(value: 'hi', child: Text('हिंदी')),
                    DropdownMenuItem(value: 'kn', child: Text('ಕನ್ನಡ')),
                    DropdownMenuItem(value: 'ml', child: Text('മലയാളം')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      context.read<LocalizationProvider>().setLocale(Locale(val));
                    }
                  },
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout, color: AppTheme.accentRed),
                title: Text(t.translate('logout'), style: const TextStyle(color: AppTheme.accentRed)),
                onTap: () async {
                  context.read<AuthProvider>().resetState();
                  if (context.mounted) {
                    context.go('/login');
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSchemesList(AppLocalizations t) {
    return Consumer2<ProfileProvider, SchemeProvider>(
      builder: (context, profileProvider, schemeProvider, child) {
        if (schemeProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final profile = profileProvider.userProfile;
        
        bool isProfileIncomplete = profile?.name == null || profile!.name!.isEmpty;

        if (isProfileIncomplete) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person_add_alt_1, size: 100, color: AppTheme.primary),
                  ),
                  const SizedBox(height: 40),
                  Text(
                    t.translate('complete_profile_msg'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textPrimary, height: 1.3),
                  ),
                  const SizedBox(height: 48),
                  SizedBox(
                    width: double.infinity,
                    height: 64,
                    child: ElevatedButton(
                      onPressed: () {
                        context.push('/profile_setup');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 4,
                      ),
                      child: Text(
                        t.translate('complete_user_profile'),
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 500.ms).scale(begin: const Offset(0.9, 0.9)),
          );
        }

        final eligibleSchemes = schemeProvider.getEligibleSchemes(profile);

        if (eligibleSchemes.isEmpty) {
          return Center(child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(t.translate('no_schemes'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: Colors.grey)),
          ));
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primary.withOpacity(0.15), Colors.blueAccent.withOpacity(0.05)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Text(
                "${t.translate('welcome')} ${profile?.name ?? t.translate('guest')} 👋",
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
            ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.2, end: 0),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                itemCount: eligibleSchemes.length,
                itemBuilder: (context, index) {
                  final scheme = eligibleSchemes[index];
                  return Card(
                    elevation: 2,
              shadowColor: Colors.black12,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SchemeDetailsScreen(scheme: scheme),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.account_balance, color: AppTheme.primary),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.translate('${scheme.id}_title', scheme.title),
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              t.translate("${scheme.category.replaceAll(' ', '_').toLowerCase()}_cat", scheme.category),
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.primary),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                    ],
                  ),
                ),
              ),
            ).animate().fadeIn(delay: (index * 100).ms, duration: 400.ms).slideX(begin: 0.1, end: 0);
          },
        ),
      ),
    ],
  );
},
  );
  }
}
