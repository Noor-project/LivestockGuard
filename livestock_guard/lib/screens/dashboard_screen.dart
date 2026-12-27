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

import 'animals_screen.dart';
import 'add_animal_screen.dart';
import 'vaccination_screen.dart';
import 'vaccines_due_screen.dart';
import 'animal_store.dart';
import 'vaccination_store.dart';

// Information about the logged-in farmer and their farm.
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

  final bool loaded;
  final String name;
  final String email;
  final String phone;
  final String? farmName;
  final String? farmLocation;
  final String? farmType;
  final ImageProvider? farmPhoto;

  bool get hasFarm => farmName != null && farmName!.isNotEmpty;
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

    final user = FirebaseAuth.instance.currentUser;

    _profile = _Profile(
      name: user?.displayName ?? '',
      email: user?.email ?? '',
      phone: '',
      loaded: false,
    );

    _load();
    _loadDashboardRecords();
  }

  // Load animal and vaccination records for the dashboard.
  Future<void> _loadDashboardRecords() async {
    try {
      await AnimalStore.loadAnimals();
    } catch (e) {
      debugPrint('Could not load dashboard animals: $e');
    }

    try {
      await VaccinationStore.loadVaccinations();
    } catch (e) {
      debugPrint('Could not load dashboard vaccinations: $e');
    }
  }

  // Load the farmer's information and farm information from Firestore.
  Future<void> _load() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    Map<String, dynamic>? userData;
    Map<String, dynamic>? farmData;

    try {
      final db = FirebaseFirestore.instance;

      final userDoc = await db.collection('users').doc(user.uid).get();
      userData = userDoc.data();

      final farms = await db
          .collection('farms')
          .where('ownerId', isEqualTo: user.uid)
          .limit(1)
          .get();

      if (farms.docs.isNotEmpty) {
        farmData = farms.docs.first.data();
      }
    } catch (e) {
      debugPrint('Could not load dashboard profile: $e');
    }

    ImageProvider? photo;

    final base64Photo = farmData?['photoBase64'] as String?;

    if (base64Photo != null && base64Photo.isNotEmpty) {
      try {
        photo = MemoryImage(base64Decode(base64Photo));
      } catch (e) {
        debugPrint('Could not load farm photo: $e');
      }
    }

    if (!mounted) return;

    setState(() {
      _profile = _Profile(
        name: (userData?['name'] as String?) ?? user.displayName ?? '',
        email: (userData?['email'] as String?) ?? user.email ?? '',
        phone: (userData?['phone'] as String?) ?? '',
        farmName: farmData?['name'] as String?,
        farmLocation: farmData?['location'] as String?,
        farmType: farmData?['farmType'] as String?,
        farmPhoto: photo,
      );
    });
  }

  // Open the farm profile or farm setup screen.
  Future<void> _openFarm() async {
    final hasFarm = _profile?.hasFarm ?? false;

    await Navigator.pushNamed(
      context,
      hasFarm ? '/farm-profile' : '/farm-setup',
    );

    if (mounted) {
      _load();
    }
  }

  // Open the edit profile screen.
  Future<void> _editProfile() async {
    await Navigator.pushNamed(context, '/edit-profile');

    if (mounted) {
      _load();
    }
  }

  // Sign out the current user.
  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
  }

  // Open a screen without replacing the dashboard.
  void _openScreen(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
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
            onAddAnimal: () {
              _openScreen(const AddAnimalScreen());
            },
            onOpenAnimals: () {
              _openScreen(const AnimalsScreen());
            },
            onOpenVaccination: () {
              _openScreen(const VaccinationScreen());
            },
            onOpenDueVaccines: () {
              _openScreen(const VaccinesDueScreen());
            },
          ),

          // Actual Animals tab.
          // The back arrow switches directly to the Home tab.
          AnimalsScreen(
            onBackToHome: () {
              setState(() {
                _tab = 0;
              });
            },
          ),

          // Actual Vaccination screen.
          const VaccinationScreen(),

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
        onDestinationSelected: (index) {
          setState(() {
            _tab = index;
          });
        },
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
            icon: const Icon(Icons.event_note_outlined),
            selectedIcon: const Icon(Icons.event_note),
            label: l.schedule,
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

// ---------------------------------------------------------------------------
// Home tab
// ---------------------------------------------------------------------------

class _HomeTab extends StatelessWidget {
  const _HomeTab({
    required this.profile,
    required this.onOpenFarm,
    required this.onAddAnimal,
    required this.onOpenAnimals,
    required this.onOpenVaccination,
    required this.onOpenDueVaccines,
  });

  final _Profile? profile;
  final VoidCallback onOpenFarm;
  final VoidCallback onAddAnimal;
  final VoidCallback onOpenAnimals;
  final VoidCallback onOpenVaccination;
  final VoidCallback onOpenDueVaccines;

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
        // Header and farm shortcut.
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
                    color: const Color.fromARGB(255, 132, 208, 221),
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
                                ? '${p!.farmName} • ${p.farmLocation ?? l.locationNotSet}'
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

        // Dashboard statistics.
        ValueListenableBuilder<List<AnimalRecord>>(
          valueListenable: AnimalStore.animals,
          builder: (context, animals, _) {
            return ValueListenableBuilder<List<VaccinationRecord>>(
              valueListenable: VaccinationStore.vaccinations,
              builder: (context, vaccinations, _) {
                final now = DateTime.now();
                final today = DateTime(now.year, now.month, now.day);

                final vaccinesDue = vaccinations.where((record) {
                  if (record.courseCompleted || record.nextDueDate == null) {
                    return false;
                  }

                  final due = record.nextDueDate!;
                  final dueDay = DateTime(due.year, due.month, due.day);

                  // Count vaccines due today or already overdue.
                  return !dueDay.isAfter(today);
                }).length;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.pets,
                          value: animals.length.toString(),
                          label: l.myAnimals,
                          onTap: onOpenAnimals,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.vaccines_outlined,
                          value: vaccinesDue.toString(),
                          label: l.vaccinesDue,
                          warn: vaccinesDue > 0,
                          onTap: onOpenDueVaccines,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.grass,
                          value: '2',
                          label: l.lowFeed,
                          warn: true,
                          onTap: () => _soon(context, l.feedStock),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),

        const SizedBox(height: 24),

        // Quick actions.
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
                onTap: onAddAnimal,
              ),
              const SizedBox(width: 12),
              _ActionTile(
                icon: Icons.vaccines_outlined,
                label: l.vaccines,
                onTap: onOpenVaccination,
              ),
              const SizedBox(width: 12),
              _ActionTile(
                icon: Icons.grass,
                label: l.feedStock,
                onTap: () => _soon(context, l.feedStock),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Needs attention.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            l.needsAttention,
            style: AppText.sectionTitle.copyWith(color: scheme.onSurface),
          ),
        ),

        const SizedBox(height: 12),

        ValueListenableBuilder<List<VaccinationRecord>>(
          valueListenable: VaccinationStore.vaccinations,
          builder: (context, vaccinations, _) {
            final now = DateTime.now();
            final today = DateTime(now.year, now.month, now.day);

            final overdueVaccinations = vaccinations.where((record) {
              if (record.courseCompleted || record.nextDueDate == null) {
                return false;
              }

              final due = record.nextDueDate!;
              final dueDay = DateTime(due.year, due.month, due.day);

              return dueDay.isBefore(today);
            }).toList();

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  if (overdueVaccinations.isNotEmpty) ...[
                    _AttentionRow(
                      icon: Icons.vaccines_outlined,
                      title: overdueVaccinations.first.vaccineName,
                      subtitle: 'Tag: ${overdueVaccinations.first.animalTag}',
                      chipText: l.overdue,
                      chipIcon: Icons.error_outline,
                      chipBg: AppColors.riskTint,
                      chipFg: AppColors.riskText,
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Feed alert is intentionally unchanged.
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
            );
          },
        ),

        const SizedBox(height: 24),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Dashboard statistic card
// ---------------------------------------------------------------------------

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    this.warn = false,
    this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;
  final bool warn;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AppCard(
      onTap: onTap,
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

// ---------------------------------------------------------------------------
// Quick action tile
// ---------------------------------------------------------------------------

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

// ---------------------------------------------------------------------------
// Needs attention row
// ---------------------------------------------------------------------------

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

// ---------------------------------------------------------------------------
// Profile tab
// ---------------------------------------------------------------------------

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
    final initial = name.isEmpty ? 'F' : name.characters.first.toUpperCase();

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Profile header.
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

        // Edit profile.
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

        // Farm section.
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

        // Language settings.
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
                        onSelectionChanged: (selection) {
                          LocaleController.set(selection.first);
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 24),

        // Dark mode.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: AppCard(
            child: ValueListenableBuilder<ThemeMode>(
              valueListenable: ThemeController.mode,
              builder: (context, mode, _) {
                return SwitchListTile(
                  secondary: Icon(
                    Icons.dark_mode_outlined,
                    color: scheme.onSurfaceVariant,
                  ),
                  title: Text(
                    l.darkMode,
                    style: AppText.cardTitle.copyWith(color: scheme.onSurface),
                  ),
                  value: mode == ThemeMode.dark,
                  onChanged: (_) {
                    ThemeController.toggle();
                  },
                );
              },
            ),
          ),
        ),

        const SizedBox(height: 24),

        // Logout.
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

// ---------------------------------------------------------------------------
// Farm card
// ---------------------------------------------------------------------------

class _FarmCard extends StatelessWidget {
  const _FarmCard({required this.profile, required this.onTap});

  final _Profile? profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final p = profile;

    // Wait until the farm data has loaded.
    if (p != null && !p.loaded) {
      return const SizedBox(height: 64);
    }

    // No farm has been added yet.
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

// ---------------------------------------------------------------------------
// Email verification banner
// ---------------------------------------------------------------------------

class _VerifyEmailBanner extends StatefulWidget {
  const _VerifyEmailBanner();

  @override
  State<_VerifyEmailBanner> createState() => _VerifyEmailBannerState();
}

class _VerifyEmailBannerState extends State<_VerifyEmailBanner> {
  bool _busy = false;

  void _say(String Function(AppLocalizations l) message) {
    if (!mounted) return;

    final l = AppLocalizations.of(context)!;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message(l))));
  }

  // Resend the verification email.
  Future<void> _resend() async {
    setState(() {
      _busy = true;
    });

    try {
      await FirebaseAuth.instance.currentUser?.sendEmailVerification();

      _say((l) => l.verificationSent);
    } on FirebaseAuthException catch (e) {
      _say(
        (l) => e.code == 'too-many-requests'
            ? l.authTooManyTries
            : l.authGenericError,
      );
    } catch (_) {
      _say((l) => l.authGenericError);
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  // Check whether the email has been verified.
  Future<void> _check() async {
    setState(() {
      _busy = true;
    });

    try {
      await FirebaseAuth.instance.currentUser?.reload();
    } catch (_) {}

    if (!mounted) return;

    setState(() {
      _busy = false;
    });

    final verified = FirebaseAuth.instance.currentUser?.emailVerified ?? false;

    _say((l) => verified ? l.emailVerified : l.notVerifiedYet);
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null || user.emailVerified) {
      return const SizedBox.shrink();
    }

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
