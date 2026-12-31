import 'package:flutter/material.dart';

import '../../feed_module/feed_module.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../animals/animal_store.dart';
import '../vaccination/vaccination_store.dart';
import 'dashboard_logic.dart';
import 'dashboard_profile.dart';
import 'dashboard_widgets.dart';

// ---------------------------------------------------------------------------
// Home tab
// ---------------------------------------------------------------------------

class HomeTab extends StatelessWidget {
  const HomeTab({
    super.key,
    required this.profile,
    required this.loadFailed,
    required this.hasFeed,
    required this.guideHidden,
    required this.onHideGuide,
    required this.onRetry,
    required this.onOpenFarm,
    required this.onOpenFeed,
    required this.onOpenReminders,
    required this.onAddAnimal,
    required this.onOpenAnimals,
    required this.onOpenVaccination,
    required this.onOpenDueVaccines,
  });

  final DashboardProfile? profile;

  // true when the farm information could not be loaded (no internet)
  final bool loadFailed;

  // true / false once we know if the farmer added feed, null while checking
  final bool? hasFeed;

  // true when the farmer finished the getting started guide, or closed it
  final bool guideHidden;
  final VoidCallback onHideGuide;

  final VoidCallback onRetry;
  final VoidCallback onOpenFarm;
  final VoidCallback onOpenFeed;
  final VoidCallback onOpenReminders;
  final VoidCallback onAddAnimal;
  final VoidCallback onOpenAnimals;
  final VoidCallback onOpenVaccination;
  final VoidCallback onOpenDueVaccines;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final p = profile;

    final name = (p == null || p.name.isEmpty) ? l.farmerDefault : p.name;

    // Text shown on the farm button in the header.
    var farmLine = '';
    if (p != null && p.loaded) {
      if (p.hasFarm) {
        final place = p.farmLocation;
        final shown = (place == null || place.isEmpty)
            ? l.locationNotSet
            : looksLikeCoordinates(place)
            ? l.locationGpsSaved
            : place;
        farmLine = '${p.farmName} • $shown';
      } else {
        farmLine = l.addYourFarm;
      }
    }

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
                            farmLine,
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

        // Messages at the top.
        if (loadFailed) OfflineBanner(onRetry: onRetry),
        const VerifyEmailBanner(),

        // Dashboard statistics and the getting started card.
        ValueListenableBuilder<List<AnimalRecord>>(
          valueListenable: AnimalStore.animals,
          builder: (context, animals, _) {
            return ValueListenableBuilder<List<VaccinationRecord>>(
              valueListenable: VaccinationStore.vaccinations,
              builder: (context, vaccinations, _) {
                final now = DateTime.now();

                // Vaccines that are late or due within 3 days.
                final vaccinesDue = vaccinations.where((record) {
                  return isVaccineDue(
                    nextDueDate: record.nextDueDate,
                    courseCompleted: record.courseCompleted,
                    now: now,
                  );
                }).length;

                // The steps a new farmer should finish first.
                final steps = [
                  GettingStartedStep(
                    icon: Icons.agriculture,
                    label: l.gsFarm,
                    done: p?.hasFarm ?? false,
                    onTap: onOpenFarm,
                  ),
                  GettingStartedStep(
                    icon: Icons.pets,
                    label: l.gsAnimal,
                    done: animals.isNotEmpty,
                    onTap: onAddAnimal,
                  ),
                  GettingStartedStep(
                    icon: Icons.grass,
                    label: l.gsFeed,
                    done: hasFeed ?? true,
                    onTap: onOpenFeed,
                  ),
                  GettingStartedStep(
                    icon: Icons.vaccines_outlined,
                    label: l.gsVaccine,
                    done: vaccinations.isNotEmpty,
                    onTap: onOpenVaccination,
                  ),
                ];

                final loaded = p != null && p.loaded;

                // All steps done once (feed already checked): remember it,
                // so the guide never comes back, even if feed is deleted later.
                final allDone = hasFeed != null && steps.every((s) => s.done);

                if (loaded && allDone && !guideHidden) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    onHideGuide();
                  });
                }

                final showGuide =
                    loaded && !guideHidden && steps.any((s) => !s.done);

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              icon: Icons.pets,
                              value: loaded ? animals.length.toString() : '-',
                              label: l.myAnimals,
                              onTap: onOpenAnimals,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: StatCard(
                              icon: Icons.vaccines_outlined,
                              value: loaded ? vaccinesDue.toString() : '-',
                              label: l.vaccinesDue,
                              warn: vaccinesDue > 0,
                              onTap: onOpenDueVaccines,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            // The low feed number comes from the feed module.
                            child: AlertCounts(
                              builder: (context, low, due) {
                                // No feed added yet: show "-" instead of 0.
                                final feedAdded = hasFeed == true;

                                return StatCard(
                                  icon: Icons.grass,
                                  value: feedAdded ? low : '-',
                                  label: l.lowFeed,
                                  warn: feedAdded && low != '0' && low != '-',
                                  onTap: onOpenFeed,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (showGuide) ...[
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: GettingStartedCard(
                          steps: steps,
                          onClose: onHideGuide,
                        ),
                      ),
                    ],
                  ],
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
              ActionTile(
                icon: Icons.add_circle_outline,
                label: l.addAnimal,
                onTap: onAddAnimal,
              ),
              const SizedBox(width: 12),
              ActionTile(
                icon: Icons.vaccines_outlined,
                label: l.vaccines,
                onTap: onOpenVaccination,
              ),
              const SizedBox(width: 12),
              ActionTile(
                icon: Icons.grass,
                label: l.feedStock,
                onTap: onOpenFeed, // jumps to the Feed tab
              ),
              const SizedBox(width: 12),
              ActionTile(
                icon: Icons.notifications_active_outlined,
                label: l.reminders,
                onTap: onOpenReminders,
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

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: FeedAttention(onVaccineTap: onOpenDueVaccines),
        ),

        const SizedBox(height: 24),
      ],
    );
  }
}
