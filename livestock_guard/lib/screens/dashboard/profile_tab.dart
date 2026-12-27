import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/farm_types.dart';
import '../../l10n/locale_controller.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../theme/theme_controller.dart';
import '../../widgets/app_card.dart';
import 'dashboard_logic.dart';
import 'dashboard_profile.dart';

// ---------------------------------------------------------------------------
// Profile tab
// ---------------------------------------------------------------------------

class ProfileTab extends StatelessWidget {
  const ProfileTab({
    super.key,
    required this.profile,
    required this.onOpenFarm,
    required this.onEditProfile,
    required this.onLogout,
  });

  final DashboardProfile? profile;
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
          child: FarmCard(profile: p, onTap: onOpenFarm),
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

class FarmCard extends StatelessWidget {
  const FarmCard({super.key, required this.profile, required this.onTap});

  final DashboardProfile? profile;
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

    // Show a place name. GPS numbers are replaced by a short message.
    final place = p.farmLocation;
    final placeText = (place == null || place.isEmpty)
        ? l.locationNotSet
        : looksLikeCoordinates(place)
        ? l.locationGpsSaved
        : place;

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
                    placeText,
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
