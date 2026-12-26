import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'animal_store.dart';
import 'vaccination_store.dart';

const Color primaryTeal = Color(0xFF0B5F6B);
const Color darkTeal = Color(0xFF073B40);
const Color lightTeal = Color(0xFFD9EBEC);
const Color cream = Color(0xFFF8F6ED);
const Color orange = Color(0xFFE46C1C);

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

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: primaryTeal,
        foregroundColor: Colors.white,
        title: Text(
          l10n.vaccinationTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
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
                    const Icon(
                      Icons.event_available,
                      size: 64,
                      color: primaryTeal,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.vaccinationEmptyDueTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: darkTeal,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.vaccinationEmptyDueDescription,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.black54),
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
                style: const TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 16),
              ...records.map((record) {
                final dueDate = DateUtils.dateOnly(record.nextDueDate!);
                final daysRemaining = dueDate.difference(today).inDays;

                final isOverdue = daysRemaining < 0;
                final isDueToday = daysRemaining == 0;

                final statusColor = isOverdue
                    ? Colors.red.shade700
                    : isDueToday
                    ? orange
                    : primaryTeal;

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
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: lightTeal),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const CircleAvatar(
                              backgroundColor: lightTeal,
                              child: Icon(Icons.vaccines, color: primaryTeal),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    record.vaccineName,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: darkTeal,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$animalName • ${l10n.vaccinationAnimalTag(record.animalTag)}',
                                    style: const TextStyle(
                                      color: Colors.black54,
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
                            const Icon(
                              Icons.calendar_month,
                              size: 18,
                              color: Colors.black54,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.vaccinationNextDoseLabel(formattedDate),
                                style: const TextStyle(fontSize: 13),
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
                            color: statusColor.withValues(alpha: 0.10),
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
