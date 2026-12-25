import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../l10n/farm_types.dart';
import '../l10n/locale_controller.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/theme_controller.dart';
import '../widgets/app_card.dart';

// What the dashboard needs to show about the farmer and the farm
class _Profile {
  _Profile({
    required this.name,
    required this.email,
    required this.phone,
    this.farmName,
    this.farmLocation,
    this.farmType,
    this.farmPhoto,
    this.loaded = true,
  });

  final bool loaded; // false while the farm is still being read
  final String name;
  final String email;
  final String phone;
  final String? farmName;
  final String? farmLocation;
  final String? farmType;
  final ImageProvider? farmPhoto;

  bool get hasFarm => farmName != null;
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _tab = 0;
  _Profile? _profile;

  @override
  void initState() {
    super.initState();
    // Show the name from the login at once; the farm arrives a moment later
    final u = FirebaseAuth.instance.currentUser;
    _profile = _Profile(
      name: u?.displayName ?? '',
      email: u?.email ?? '',
      phone: '',
      loaded: false,
    );
    _load();
  }

  // Reads users/{uid} and the farm owned by this user
  Future<void> _load() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    Map<String, dynamic>? u;
    Map<String, dynamic>? f;
    try {
      final db = FirebaseFirestore.instance;
      final userDoc = await db.collection('users').doc(user.uid).get();
      u = userDoc.data();
      final farms = await db
          .collection('farms')
          .where('ownerId', isEqualTo: user.uid)
          .limit(1)
          .get();
      if (farms.docs.isNotEmpty) f = farms.docs.first.data();
    } catch (_) {}

    final b64 = f?['photoBase64'] as String?;
    ImageProvider? photo;
    if (b64 != null && b64.isNotEmpty) photo = MemoryImage(base64Decode(b64));

    if (!mounted) return;
    setState(() {
      _profile = _Profile(
        name: (u?['name'] as String?) ?? user.displayName ?? '',
        email: (u?['email'] as String?) ?? user.email ?? '',
        phone: (u?['phone'] as String?) ?? '',
        farmName: f?['name'] as String?,
        farmLocation: f?['location'] as String?,
        farmType: f?['farmType'] as String?,
        farmPhoto: photo,
      );
    });
  }

  // Opens the farm profile, or the setup form if there is no farm yet
  Future<void> _openFarm() async {
    final has = _profile?.hasFarm ?? false;
    await Navigator.pushNamed(context, has ? '/farm-profile' : '/farm-setup');
    _load();
  }

  // Opens Edit profile, then reloads so the new name and phone show
  Future<void> _editProfile() async {
    await Navigator.pushNamed(context, '/edit-profile');
    _load();
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final p = _profile;

    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          _HomeTab(
            profile: p,
            onOpenFarm: _openFarm,
            onOpenFeed: () => setState(() => _tab = 2),
          ),
          _ComingSoonTab(icon: Icons.pets_outlined, title: l.animals),
          _ComingSoonTab(icon: Icons.grass, title: l.feed),
          _ProfileTab(
            profile: p,
            onOpenFarm: _openFarm,
            onEditProfile: _editProfile,
            onLogout: _logout,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.pets_outlined),
            selectedIcon: const Icon(Icons.pets),
            label: l.animals,
          ),
          NavigationDestination(
            icon: const Icon(Icons.grass),
            selectedIcon: const Icon(Icons.grass),
            label: l.feed,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: l.profile,
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ Home tab
// The teal header is the same in light and dark mode, so its text uses the
// brand ivory colour (the theme's onPrimary turns dark in dark mode).
class _HomeTab extends StatelessWidget {
  const _HomeTab({
    required this.profile,
    required this.onOpenFarm,
    required this.onOpenFeed,
  });

  final _Profile? profile;
  final VoidCallback onOpenFarm;
  final VoidCallback onOpenFeed;

  void _soon(BuildContext context, String name) {
    final l = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l.soonMessage(name))));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final p = profile;
    final name = (p == null || p.name.isEmpty) ? l.farmerDefault : p.name;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Teal header: greeting, name and one slim farm line
        Container(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          decoration: const BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Text(
                  l.greeting,
                  style: AppText.cardTitle.copyWith(
                    color: AppColors.authLight,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  name,
                  style: AppText.screenTitle.copyWith(color: AppColors.ivory),
                ),
                const SizedBox(height: 16),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: onOpenFarm,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.ivory.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.agriculture, color: AppColors.ivory),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            (p != null && !p.loaded)
                                ? ''
                                : (p?.hasFarm ?? false)
                                ? '${p!.farmName}  •  ${p.farmLocation ?? l.locationNotSet}'
                                : l.addYourFarm,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.cardTitle.copyWith(
                              color: AppColors.ivory,
                            ),
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: AppColors.ivory),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const _VerifyEmailBanner(),

        // Stat cards (sample numbers until the real data is connected)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.pets,
                  value: '24',
                  label: l.myAnimals,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.vaccines_outlined,
                  value: '3',
                  label: l.vaccinesDue,
                  warn: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.grass,
                  value: '2',
                  label: l.lowFeed,
                  warn: true,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Quick actions
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            l.quickActions,
            style: AppText.sectionTitle.copyWith(color: scheme.onSurface),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              _ActionTile(
                icon: Icons.add_circle_outline,
                label: l.addAnimal,
                onTap: () => _soon(context, l.addAnimal),
              ),
              const SizedBox(width: 12),
              _ActionTile(
                icon: Icons.vaccines_outlined,
                label: l.vaccines,
                onTap: () => _soon(context, l.vaccines),
              ),
              const SizedBox(width: 12),
              _ActionTile(
                icon: Icons.grass,
                label: l.feedStock,
                onTap: onOpenFeed, // jumps to the Feed tab
              ),
              const SizedBox(width: 12),
              _ActionTile(
                icon: Icons.notifications_active_outlined,
                label: l.reminders,
                onTap: () => _soon(context, l.reminders),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Needs attention (sample rows)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            l.needsAttention,
            style: AppText.sectionTitle.copyWith(color: scheme.onSurface),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              _AttentionRow(
                icon: Icons.vaccines_outlined,
                title: l.sampleVaccineTitle,
                subtitle: l.sampleVaccineSub,
                chipText: l.overdue,
                chipIcon: Icons.error_outline,
                chipBg: AppColors.riskTint,
                chipFg: AppColors.riskText,
              ),
              const SizedBox(height: 12),
              _AttentionRow(
                icon: Icons.grass,
                title: l.sampleFeedTitle,
                subtitle: l.sampleFeedSub,
                chipText: l.lowStock,
                chipIcon: Icons.warning_amber_rounded,
                chipBg: AppColors.cautionTint,
                chipFg: AppColors.cautionText,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    this.warn = false,
  });

  final IconData icon;
  final String value;
  final String label;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: warn ? AppColors.cautionTint : scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 18,
                color: warn ? AppColors.cautionText : scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: AppText.statValue.copyWith(color: scheme.onSurface),
            ),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 26, color: scheme.onPrimaryContainer),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(color: scheme.onSurface),
            ),
          ],
        ),
      ),
    );
  }
}

class _AttentionRow extends StatelessWidget {
  const _AttentionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.chipText,
    required this.chipIcon,
    required this.chipBg,
    required this.chipFg,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String chipText;
  final IconData chipIcon;
  final Color chipBg;
  final Color chipFg;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: scheme.onPrimaryContainer),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppText.cardTitle.copyWith(color: scheme.onSurface),
                  ),
                  Text(
                    subtitle,
                    style: AppText.secondary.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: chipBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(chipIcon, size: 15, color: chipFg),
                  const SizedBox(width: 4),
                  Text(
                    chipText,
                    style: AppText.caption.copyWith(
                      color: chipFg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Placeholder for the tabs Minahal and Khadija will build
class _ComingSoonTab extends StatelessWidget {
  const _ComingSoonTab({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: scheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
              title,
              style: AppText.sectionTitle.copyWith(color: scheme.onSurface),
            ),
            const SizedBox(height: 4),
            Text(
              l.comingSoon,
              style: AppText.secondary.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- Profile tab
class _ProfileTab extends StatelessWidget {
  const _ProfileTab({
    required this.profile,
    required this.onOpenFarm,
    required this.onEditProfile,
    required this.onLogout,
  });

  final _Profile? profile;
  final VoidCallback onOpenFarm;
  final VoidCallback onEditProfile;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final p = profile;
    final name = (p == null || p.name.isEmpty) ? l.farmerDefault : p.name;
    final initial = name.characters.first.toUpperCase();

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Teal header with the avatar (ivory text, readable in both themes)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          decoration: const BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                const SizedBox(height: 16),
                CircleAvatar(
                  radius: 40,
                  backgroundColor: AppColors.accent,
                  child: Text(
                    initial,
                    style: AppText.screenTitle.copyWith(color: AppColors.ivory),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  name,
                  style: AppText.screenTitle.copyWith(color: AppColors.ivory),
                ),
                if (p != null && p.email.isNotEmpty)
                  Text(
                    p.email,
                    style: AppText.body.copyWith(
                      color: AppColors.ivory.withValues(alpha: 0.85),
                    ),
                  ),
                if (p != null && p.phone.isNotEmpty)
                  Text(
                    p.phone,
                    style: AppText.body.copyWith(
                      color: AppColors.ivory.withValues(alpha: 0.85),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Edit profile
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: AppCard(
            onTap: onEditProfile,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.edit_outlined, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l.editProfile,
                      style: AppText.cardTitle.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Farm section: one card
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            l.farm,
            style: AppText.sectionTitle.copyWith(color: scheme.onSurface),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _FarmCard(profile: p, onTap: onOpenFarm),
        ),
        const SizedBox(height: 24),

        // Preferences: language
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            l.preferences,
            style: AppText.sectionTitle.copyWith(color: scheme.onSurface),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: AppCard(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.language, color: scheme.onSurfaceVariant),
                      const SizedBox(width: 12),
                      Text(
                        l.language,
                        style: AppText.cardTitle.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ValueListenableBuilder<Locale>(
                    valueListenable: LocaleController.locale,
                    builder: (context, locale, _) {
                      return SegmentedButton<String>(
                        expandedInsets: EdgeInsets.zero,
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(value: 'en', label: Text('English')),
                          ButtonSegment(value: 'ur', label: Text('اردو')),
                        ],
                        selected: {locale.languageCode},
                        onSelectionChanged: (s) =>
                            LocaleController.set(s.first),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Dark mode
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: AppCard(
            child: ValueListenableBuilder<ThemeMode>(
              valueListenable: ThemeController.mode,
              builder: (context, mode, _) => SwitchListTile(
                secondary: Icon(
                  Icons.dark_mode_outlined,
                  color: scheme.onSurfaceVariant,
                ),
                title: Text(
                  l.darkMode,
                  style: AppText.cardTitle.copyWith(color: scheme.onSurface),
                ),
                value: mode == ThemeMode.dark,
                onChanged: (_) => ThemeController.toggle(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Logout
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: OutlinedButton.icon(
            onPressed: onLogout,
            icon: const Icon(Icons.logout),
            label: Text(l.logout),
            style: OutlinedButton.styleFrom(
              foregroundColor: scheme.error,
              side: BorderSide(color: scheme.error),
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _FarmCard extends StatelessWidget {
  const _FarmCard({required this.profile, required this.onTap});

  final _Profile? profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final p = profile;

    // Still loading: keep the space, show nothing yet
    if (p != null && !p.loaded) return const SizedBox(height: 64);

    // No farm yet: one tile that opens the setup form
    if (p == null || !p.hasFarm) {
      return AppCard(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.add_home_work_outlined,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l.addYourFarm,
                  style: AppText.cardTitle.copyWith(color: scheme.onSurface),
                ),
              ),
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      );
    }

    final type = farmTypeLabel(l, p.farmType);
    return AppCard(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 64,
                height: 64,
                child: p.farmPhoto != null
                    ? Image(image: p.farmPhoto!, fit: BoxFit.cover)
                    : Container(
                        color: scheme.primaryContainer,
                        child: Icon(
                          Icons.agriculture,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.farmName ?? l.myFarmDefault,
                    style: AppText.cardTitle.copyWith(color: scheme.onSurface),
                  ),
                  if (type != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          type,
                          style: AppText.caption.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  Text(
                    p.farmLocation ?? l.locationNotSet,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.secondary.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------- Verify your email banner
// Shows only while the email is not verified
class _VerifyEmailBanner extends StatefulWidget {
  const _VerifyEmailBanner();

  @override
  State<_VerifyEmailBanner> createState() => _VerifyEmailBannerState();
}

class _VerifyEmailBannerState extends State<_VerifyEmailBanner> {
  bool _busy = false;

  void _say(String Function(AppLocalizations l) text) {
    if (!mounted) return;
    final l = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text(l))));
  }

  // Sends the verification email again
  Future<void> _resend() async {
    setState(() => _busy = true);
    try {
      await FirebaseAuth.instance.currentUser?.sendEmailVerification();
      debugPrint(
        'Verification requested for ${FirebaseAuth.instance.currentUser?.email}',
      );
      _say((l) => l.verificationSent);
    } on FirebaseAuthException catch (e) {
      debugPrint('Resend error: ${e.code} ${e.message}');
      _say(
        (l) => e.code == 'too-many-requests'
            ? l.authTooManyTries
            : l.authGenericError,
      );
    } catch (e) {
      debugPrint('Resend error: $e');
      _say((l) => l.authGenericError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // Asks Firebase again whether the link was opened
  Future<void> _check() async {
    setState(() => _busy = true);
    try {
      await FirebaseAuth.instance.currentUser?.reload();
    } catch (_) {}
    if (!mounted) return;
    setState(() => _busy = false);
    final ok = FirebaseAuth.instance.currentUser?.emailVerified ?? false;
    _say((l) => ok ? l.emailVerified : l.notVerifiedYet);
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.emailVerified) return const SizedBox.shrink();

    final l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cautionTint,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.mark_email_unread_outlined,
                  color: AppColors.cautionText,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l.verifyEmailTitle,
                    style: AppText.cardTitle.copyWith(
                      color: AppColors.cautionText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l.verifyEmailBody(user.email ?? ''),
              style: AppText.body.copyWith(color: AppColors.cautionText),
            ),
            const SizedBox(height: 8),
            // Wrap (not Row): the theme makes buttons full width, which
            // crashes a Row and leaves the Home tab blank
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
                  onPressed: _busy ? null : _resend,
                  child: Text(l.resendEmail),
                ),
                FilledButton.tonal(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                  onPressed: _busy ? null : _check,
                  child: Text(l.iHaveVerified),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
