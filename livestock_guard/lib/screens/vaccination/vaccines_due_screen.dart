import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../animals/animal_store.dart';
import 'vaccination_store.dart';

const Color primaryTeal = Color(0xFF0B5F6B);
const Color darkTeal = Color(0xFF073B40);
const Color lightTeal = Color(0xFFD9EBEC);
const Color cream = Color(0xFFF8F6ED);
const Color orange = Color(0xFFE46C1C);

const Color darkBackground = Color(0xFF101B1D);
const Color darkCard = Color(0xFF203438);
const Color darkBorder = Color(0xFF3A5559);
const Color darkText = Color(0xFFE8F0EF);
const Color darkMuted = Color(0xFFB7C7C8);

class VaccinesDueScreen extends StatelessWidget {
  const VaccinesDueScreen({super.key});

  String _countdown(DateTime dueDate, AppLocalizations l10n) {
    final today = DateUtils.dateOnly(DateTime.now());
    final due = DateUtils.dateOnly(dueDate);
    final difference = due.difference(today).inDays;

    if (difference < 0) {
      final days = difference.abs();
      final unit = days == 1 ? l10n.vaccinationDay : l10n.vaccinationDays;

      return l10n.vaccinationOverdueBy(days, unit);
    }

    if (difference == 0) {
      return l10n.vaccinationDueToday;
    }

    if (difference == 1) {
      return l10n.vaccinationDueTomorrow;
    }

    return l10n.vaccinationDueInDays(difference);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final pageColor = isDarkMode ? darkBackground : cream;
    final cardColor = isDarkMode ? darkCard : Colors.white;
    final headingColor = isDarkMode ? darkText : darkTeal;
    final secondaryTextColor = isDarkMode ? darkMuted : Colors.black54;
    final borderColor = isDarkMode ? darkBorder : lightTeal;

    return Scaffold(
      backgroundColor: pageColor,
      appBar: AppBar(
        backgroundColor: isDarkMode ? darkCard : primaryTeal,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.vaccinesDueTitle,
              style: const TextStyle(
                color: cream,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              height: 3,
              width: 65,
              decoration: BoxDecoration(
                color: cream,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: VaccinationStore.vaccinations,
        builder: (context, vaccinations, child) {
          final today = DateUtils.dateOnly(DateTime.now());

          final records = vaccinations.where((record) {
            if (record.courseCompleted || record.nextDueDate == null) {
              return false;
            }
            return true;
          }).toList();

          records.sort((a, b) {
            return DateUtils.dateOnly(a.nextDueDate!)
                .compareTo(DateUtils.dateOnly(b.nextDueDate!));
          });

          if (records.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.event_available,
                      size: 64,
                      color: isDarkMode ? const Color(0xFF72DDE0) : primaryTeal,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.vaccinationEmptyDueTitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: headingColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.vaccinationEmptyDueDescription,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: secondaryTextColor),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                l10n.vaccinationDueSubtitle,
                style: TextStyle(fontSize: 14, color: secondaryTextColor),
              ),
              const SizedBox(height: 16),
              ...records.map((record) {
                final dueDate = DateUtils.dateOnly(record.nextDueDate!);
                final daysRemaining = dueDate.difference(today).inDays;

                final isOverdue = daysRemaining < 0;
                final isDueToday = daysRemaining == 0;

                final statusColor = isOverdue
                    ? (isDarkMode
                          ? const Color(0xFFFF8A80)
                          : Colors.red.shade700)
                    : isDueToday
                    ? (isDarkMode ? const Color(0xFFFFB870) : orange)
                    : (isDarkMode ? const Color(0xFF72DDE0) : primaryTeal);

                final animals = AnimalStore.animals.value;

                final animal = animals.where(
                  (item) =>
                      item.tag.toLowerCase() == record.animalTag.toLowerCase(),
                );

                final animalName = animal.isNotEmpty
                    ? animal.first.name
                    : record.animalTag;

                final formattedDate =
                    '${dueDate.day}/${dueDate.month}/${dueDate.year}';

                return Card(
                  color: cardColor,
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: isDarkMode ? 0 : 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: borderColor),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              backgroundColor: isDarkMode
                                  ? const Color(0xFF304B4F)
                                  : lightTeal,
                              child: Icon(
                                Icons.vaccines,
                                color: isDarkMode
                                    ? const Color(0xFF72DDE0)
                                    : primaryTeal,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    record.vaccineName,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: headingColor,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$animalName • ${l10n.vaccinationAnimalTag(record.animalTag)}',
                                    style: TextStyle(
                                      color: secondaryTextColor,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_month,
                              size: 18,
                              color: secondaryTextColor,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.vaccinationNextDoseLabel(formattedDate),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDarkMode ? darkText : Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _countdown(dueDate, l10n),
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
