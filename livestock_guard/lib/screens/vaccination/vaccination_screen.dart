import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../animals/animal_store.dart';
import 'vaccination_store.dart';

const Color primaryTeal = Color(0xFF0B5F6B);
const Color darkTeal = Color(0xFF073B40);
const Color lightTeal = Color(0xFFD9EBEC);
const Color cream = Color(0xFFF8F6ED);
const Color orange = Color(0xFFE46C1C);
const Color ivory = Color(0xFFF8F6ED);

const Color darkBackground = Color(0xFF121C1D);
const Color darkCard = Color(0xFF1E2B2D);
const Color darkBorder = Color(0xFF405456);
const Color darkSecondaryText = Color(0xFFBECACA);

class VaccineOption {
  final String name;
  final String urduDisease;

  const VaccineOption({required this.name, required this.urduDisease});
}

const VaccineOption otherVaccine = VaccineOption(
  name: 'Other / Vet recommended',
  urduDisease: 'دوسری ویکسین / ڈاکٹر کے مشورے سے',
);

const List<VaccineOption> cattleVaccines = [
  VaccineOption(name: 'FMD Vaccine', urduDisease: 'منہ کھر کی بیماری'),
  VaccineOption(name: 'HS Vaccine', urduDisease: 'گل گھوٹو'),
  VaccineOption(name: 'BQ Vaccine', urduDisease: 'بلیک کوارٹر (کالا بکھیڑا)'),
  VaccineOption(name: 'Anthrax Vaccine', urduDisease: 'اینتھریکس'),
  VaccineOption(name: 'LSD Vaccine', urduDisease: 'لمپی اسکن بیماری'),
  VaccineOption(name: 'Brucellosis Vaccine', urduDisease: 'بروسیلوسس'),
  VaccineOption(name: 'Theileriosis Vaccine', urduDisease: 'تھیلریوسس'),
  VaccineOption(name: 'Rabies Vaccine', urduDisease: 'ریبیز'),
  VaccineOption(name: 'Rotavirus Vaccine', urduDisease: 'روٹا وائرس'),
  VaccineOption(name: 'Coronavirus Vaccine', urduDisease: 'کورونا وائرس'),
];

const List<VaccineOption> buffaloVaccines = [
  VaccineOption(name: 'FMD Vaccine', urduDisease: 'منہ کھر کی بیماری'),
  VaccineOption(name: 'HS Vaccine', urduDisease: 'گل گھوٹو'),
  VaccineOption(name: 'Anthrax Vaccine', urduDisease: 'اینتھریکس'),
  VaccineOption(name: 'LSD Vaccine', urduDisease: 'لمپی اسکن بیماری'),
  VaccineOption(name: 'Brucellosis Vaccine', urduDisease: 'بروسیلوسس'),
  VaccineOption(name: 'Theileriosis Vaccine', urduDisease: 'تھیلریوسس'),
  VaccineOption(name: 'Rabies Vaccine', urduDisease: 'ریبیز'),
];

const List<VaccineOption> goatVaccines = [
  VaccineOption(
    name: 'PPR Vaccine',
    urduDisease: 'بکریوں اور بھیڑوں کی طاعون نما بیماری',
  ),
  VaccineOption(name: 'Goat Pox Vaccine', urduDisease: 'بکریوں کی چیچک'),
  VaccineOption(name: 'Enterotoxaemia Vaccine', urduDisease: 'انٹروٹوکسیما'),
  VaccineOption(
    name: 'CCPP Vaccine',
    urduDisease: 'بکریوں کی متعدی پھیپھڑوں کی بیماری',
  ),
  VaccineOption(name: 'FMD Vaccine', urduDisease: 'منہ کھر کی بیماری'),
  VaccineOption(name: 'Anthrax Vaccine', urduDisease: 'اینتھریکس'),
  VaccineOption(name: 'HS Vaccine', urduDisease: 'گل گھوٹو'),
  VaccineOption(name: 'Orf Vaccine', urduDisease: 'منہ کے چھالوں کی بیماری'),
  VaccineOption(name: 'Brucellosis Vaccine', urduDisease: 'بروسیلوسس'),
];

List<VaccineOption> vaccinesForSpecies(String species) {
  final value = species.toLowerCase();

  if (value.contains('buffalo')) {
    return [...buffaloVaccines, otherVaccine];
  }

  if (value.contains('goat') || value.contains('sheep')) {
    return [...goatVaccines, otherVaccine];
  }

  if (value.contains('cow') || value.contains('cattle')) {
    return [...cattleVaccines, otherVaccine];
  }

  return [otherVaccine];
}

enum VaccinationFilter { all, overdue, completed, extraDoses }

class VaccinationScreen extends StatefulWidget {
  const VaccinationScreen({super.key});

  @override
  State<VaccinationScreen> createState() => _VaccinationScreenState();
}

class _VaccinationScreenState extends State<VaccinationScreen> {
  VaccinationFilter selectedFilter = VaccinationFilter.all;
  String? selectedAnimalTag;
  bool _isLoading = true;
  String? _loadError;

  bool get isDarkMode => Theme.of(context).brightness == Brightness.dark;

  Color get screenColor => isDarkMode ? darkBackground : cream;

  Color get cardColor => isDarkMode ? darkCard : Colors.white;

  Color get primaryTextColor => isDarkMode ? const Color(0xFFF1F5F5) : darkTeal;

  Color get secondaryTextColor =>
      isDarkMode ? darkSecondaryText : Colors.black54;

  Color get borderColor => isDarkMode ? darkBorder : const Color(0xFFE2E9E8);

  Color get fieldFillColor =>
      isDarkMode ? const Color(0xFF182426) : Colors.white;

  DateTime get today => DateUtils.dateOnly(DateTime.now());

  List<VaccinationRecord> get records => VaccinationStore.vaccinations.value;

  List<AnimalRecord> get animals => AnimalStore.animals.value;

  String normalizeTag(String tag) => tag.trim().toUpperCase();

  List<AnimalRecord> get uniqueAnimals {
    final seenTags = <String>{};
    final result = <AnimalRecord>[];

    for (final animal in animals) {
      final tag = normalizeTag(animal.tag);

      if (tag.isNotEmpty && seenTags.add(tag)) {
        result.add(animal);
      }
    }

    return result;
  }

  String? get validSelectedAnimalTag {
    final tag = selectedAnimalTag;

    if (tag == null || tag.trim().isEmpty) return null;

    final normalized = normalizeTag(tag);

    return uniqueAnimals.any((animal) => normalizeTag(animal.tag) == normalized)
        ? normalized
        : null;
  }

  List<VaccinationRecord> get animalRecords {
    final tag = validSelectedAnimalTag;

    if (tag == null) return records;

    return records
        .where((record) => normalizeTag(record.animalTag) == tag)
        .toList();
  }

  bool _isOverdue(VaccinationRecord record) {
    final due = record.nextDueDate;

    return !record.courseCompleted &&
        due != null &&
        DateUtils.dateOnly(due).isBefore(today);
  }

  List<VaccinationRecord> get filteredRecords {
    switch (selectedFilter) {
      case VaccinationFilter.overdue:
        return animalRecords.where(_isOverdue).toList();
      case VaccinationFilter.completed:
        return animalRecords.where((r) => r.courseCompleted).toList();
      case VaccinationFilter.extraDoses:
        return animalRecords.where((r) => r.isExtraDose).toList();
      case VaccinationFilter.all:
        return animalRecords;
    }
  }

  int get overdueCount => animalRecords.where(_isOverdue).length;

  int get completedCount =>
      animalRecords.where((r) => r.courseCompleted).length;

  int get extraDoseCount => animalRecords.where((r) => r.isExtraDose).length;

  @override
  void initState() {
    super.initState();
    _loadVaccinations();
  }

  Future<void> _loadVaccinations() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _loadError = null;
      });
    }

    try {
      await Future.wait([
        VaccinationStore.loadVaccinations(),
        AnimalStore.loadAnimals(),
      ]);

      if (!mounted) return;

      setState(() {
        selectedAnimalTag = validSelectedAnimalTag;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _loadError = e.toString();
      });
    }
  }

  String formatDate(DateTime? date) {
    if (date == null) {
      return AppLocalizations.of(context)!.vaccinationNotSet;
    }

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  String statusFor(VaccinationRecord record) {
    final l10n = AppLocalizations.of(context)!;

    if (record.courseCompleted) return l10n.vaccinationCompleted;

    final due = record.nextDueDate;

    if (due == null) return l10n.vaccinationNoNextDose;

    final dueDate = DateUtils.dateOnly(due);

    if (dueDate.isBefore(today)) return l10n.vaccinationOverdue;

    if (dueDate.isAtSameMomentAs(today)) {
      return l10n.vaccinationDueToday;
    }

    return l10n.vaccinationUpcoming;
  }

  Color statusColor(String status) {
    final l10n = AppLocalizations.of(context)!;

    if (status == l10n.vaccinationCompleted) {
      return const Color(0xFF26734D);
    }

    if (status == l10n.vaccinationOverdue) {
      return const Color(0xFFC43D32);
    }

    if (status == l10n.vaccinationDueToday) {
      return orange;
    }

    return primaryTeal;
  }

  void selectFilter(VaccinationFilter filter) {
    setState(() {
      selectedFilter = selectedFilter == filter
          ? VaccinationFilter.all
          : filter;
    });
  }

  Future<void> addVaccination() async {
    final l10n = AppLocalizations.of(context)!;

    if (_isLoading) return;

    if (uniqueAnimals.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.vaccinationAddAnimalFirst)));
      return;
    }

    final newRecord = await showDialog<VaccinationRecord>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const VaccinationFormDialog(),
    );

    if (!mounted || newRecord == null) return;

    try {
      await VaccinationStore.addVaccination(newRecord);

      if (!mounted) return;

      setState(() {
        selectedFilter = VaccinationFilter.all;
        _loadError = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.vaccinationSaved),
          backgroundColor: primaryTeal,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.vaccinationSaveError(e.toString())),
          backgroundColor: Colors.redAccent,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  Future<void> markCompleted(VaccinationRecord record) async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.vaccinationMarkCompletedQuestion),
        content: Text(
          l10n.vaccinationMarkCompletedConfirm(
            record.vaccineName,
            record.animalTag,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.vaccinationCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: primaryTeal,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.vaccinationMarkCompleted),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await VaccinationStore.markCourseCompleted(record);

      if (!mounted) return;

      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.vaccinationCourseMarkedCompleted)),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.vaccinationSaveError(e.toString())),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> deleteRecord(VaccinationRecord record) async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: isDarkMode ? darkCard : Colors.white,
        title: Text(
          l10n.vaccinationDeleteQuestion,
          style: TextStyle(color: primaryTextColor),
        ),
        content: Text(
          l10n.vaccinationDeleteConfirm,
          style: TextStyle(color: secondaryTextColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              l10n.vaccinationCancel,
              style: TextStyle(color: secondaryTextColor),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              l10n.vaccinationDelete,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await VaccinationStore.removeVaccination(record);

      if (!mounted) return;

      setState(() {});

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.vaccinationDeleted)));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.vaccinationSaveError(e.toString())),
          backgroundColor: Colors.redAccent,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  Widget summaryCard({
    required String title,
    required int count,
    required IconData icon,
    required VaccinationFilter filter,
  }) {
    final selected = selectedFilter == filter;

    return Expanded(
      child: GestureDetector(
        onTap: () => selectFilter(filter),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? primaryTeal : (isDarkMode ? darkCard : cream),
            border: Border.all(
              color: selected ? darkTeal : borderColor,
              width: 1.2,
            ),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: selected ? ivory : primaryTeal),
              const SizedBox(height: 6),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: selected ? ivory : primaryTextColor,
                ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  title,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: selected ? ivory : primaryTextColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget emptyState() {
    final l10n = AppLocalizations.of(context)!;

    final message = switch (selectedFilter) {
      VaccinationFilter.overdue => l10n.vaccinationNoOverdue,
      VaccinationFilter.completed => l10n.vaccinationNoCompleted,
      VaccinationFilter.extraDoses => l10n.vaccinationNoExtraDoses,
      VaccinationFilter.all => l10n.vaccinationEmpty,
    };

    // No Expanded here: this state belongs to the main page scroll.
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/vaccination_empty.png',
              height: 160,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.vaccines_outlined,
                size: 85,
                color: lightTeal,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: primaryTextColor,
              ),
            ),
            if (selectedFilter != VaccinationFilter.all)
              TextButton(
                onPressed: () {
                  setState(() {
                    selectedFilter = VaccinationFilter.all;
                  });
                },
                child: Text(l10n.vaccinationShowAll),
              ),
          ],
        ),
      ),
    );
  }

  Widget infoChip(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF293B3D) : const Color(0xFFF3F6F5),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: primaryTeal),
          const SizedBox(width: 5),
          Text(text, style: TextStyle(fontSize: 11, color: primaryTextColor)),
        ],
      ),
    );
  }

  Widget recordCard(VaccinationRecord record) {
    final l10n = AppLocalizations.of(context)!;
    final status = statusFor(record);
    final color = statusColor(status);

    final matchingAnimals = animals.where(
      (animal) => normalizeTag(animal.tag) == normalizeTag(record.animalTag),
    );

    final animalName = matchingAnimals.isNotEmpty
        ? matchingAnimals.first.name
        : record.animalTag;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDarkMode ? 0.12 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDarkMode ? const Color(0xFF294448) : lightTeal,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.vaccines_outlined,
                  color: primaryTeal,
                  size: 24,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.vaccineName,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: primaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Only the animal name and tag styling has been updated.
                    Wrap(
                      spacing: 8,
                      runSpacing: 5,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          animalName,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: orange,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: orange.withValues(alpha: 0.10),
                            border: Border.all(color: orange, width: 1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            record.animalTag,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: orange,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.vaccinationDelete,
                visualDensity: VisualDensity.compact,
                onPressed: () => deleteRecord(record),
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              infoChip(
                l10n.vaccinationGivenDate(formatDate(record.dateGiven)),
                Icons.event_available_outlined,
              ),
              if (record.nextDueDate != null)
                infoChip(
                  l10n.vaccinationNextDate(formatDate(record.nextDueDate)),
                  Icons.calendar_month_outlined,
                ),
              if (record.isExtraDose)
                infoChip(l10n.vaccinationExtraDose, Icons.add_circle_outline),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              if (!record.courseCompleted)
                Flexible(
                  child: TextButton.icon(
                    onPressed: () => markCompleted(record),
                    icon: const Icon(Icons.check_circle_outline, size: 17),
                    label: Text(
                      l10n.vaccinationMarkCompleted,
                      textAlign: TextAlign.center,
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF3EAA78),
                    ),
                  ),
                )
              else
                Flexible(
                  child: Text(
                    l10n.vaccinationCourseCompleted,
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      color: Color(0xFF3EAA78),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          if (record.givenBy?.trim().isNotEmpty == true) ...[
            const SizedBox(height: 5),
            Text(
              l10n.vaccinationGivenBy(record.givenBy!.trim()),
              style: TextStyle(fontSize: 11, color: secondaryTextColor),
            ),
          ],
        ],
      ),
    );
  }

  Widget _loadingState() {
    final l10n = AppLocalizations.of(context)!;

    // No Expanded here: this state belongs to the main page scroll.
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: primaryTeal),
            const SizedBox(height: 12),
            Text(
              l10n.vaccinationLoading,
              style: TextStyle(color: primaryTextColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorState() {
    final l10n = AppLocalizations.of(context)!;

    // No Expanded here: this state belongs to the main page scroll.
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 60,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.vaccinationLoadError,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: primaryTextColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _loadError ?? l10n.vaccinationTryAgain,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: secondaryTextColor),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _loadVaccinations,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.vaccinationRetry),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryTeal,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    String headingForFilter() {
      switch (selectedFilter) {
        case VaccinationFilter.all:
          return l10n.vaccinationRecords;
        case VaccinationFilter.overdue:
          return l10n.vaccinationOverdueRecords;
        case VaccinationFilter.completed:
          return l10n.vaccinationCompletedRecords;
        case VaccinationFilter.extraDoses:
          return l10n.vaccinationExtraDoseRecords;
      }
    }

    final locale = Localizations.localeOf(context).languageCode;

    final recordCountText = locale == 'en'
        ? '${filteredRecords.length} '
              '${filteredRecords.length == 1 ? 'record' : 'records'}'
        : l10n.vaccinationRecordCount(filteredRecords.length);

    return Scaffold(
      backgroundColor: screenColor,
      appBar: AppBar(
        backgroundColor: primaryTeal,
        foregroundColor: ivory,
        elevation: 0,
        centerTitle: false,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.vaccinationTitle,
              style: const TextStyle(
                color: ivory,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              height: 3,
              width: 65,
              decoration: BoxDecoration(
                color: ivory,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        ),
      ),
      body: ValueListenableBuilder<List<VaccinationRecord>>(
        valueListenable: VaccinationStore.vaccinations,
        builder: (context, vaccinationRecords, child) {
          // One scroll view for the complete page.
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.vaccinationSubtitle,
                    style: TextStyle(fontSize: 14, color: secondaryTextColor),
                  ),
                  const SizedBox(height: 12),

                  // All Animals dropdown remains in its original position.
                  DropdownButtonFormField<String?>(
                    initialValue: validSelectedAnimalTag,
                    isExpanded: true,
                    dropdownColor: cardColor,
                    style: TextStyle(color: primaryTextColor),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: fieldFillColor,
                      labelStyle: TextStyle(color: secondaryTextColor),
                      prefixIcon: const Icon(
                        Icons.pets_outlined,
                        color: primaryTeal,
                      ),
                      labelText: l10n.vaccinationViewStatusFor,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: borderColor),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: primaryTeal,
                          width: 1.6,
                        ),
                      ),
                    ),
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(
                          l10n.vaccinationAllAnimals,
                          style: TextStyle(color: primaryTextColor),
                        ),
                      ),
                      ...uniqueAnimals.map(
                        (animal) => DropdownMenuItem<String?>(
                          value: normalizeTag(animal.tag),
                          child: Text(
                            '${animal.name} (${animal.tag})',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: primaryTextColor),
                          ),
                        ),
                      ),
                    ],
                    onChanged: (tag) {
                      setState(() {
                        selectedAnimalTag = tag;
                        selectedFilter = VaccinationFilter.all;
                      });
                    },
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      summaryCard(
                        title: l10n.vaccinationOverdue,
                        count: overdueCount,
                        icon: Icons.warning_amber_rounded,
                        filter: VaccinationFilter.overdue,
                      ),
                      const SizedBox(width: 9),
                      summaryCard(
                        title: l10n.vaccinationCompleted,
                        count: completedCount,
                        icon: Icons.check_circle_outline,
                        filter: VaccinationFilter.completed,
                      ),
                      const SizedBox(width: 9),
                      summaryCard(
                        title: l10n.vaccinationExtraDoses,
                        count: extraDoseCount,
                        icon: Icons.add_circle_outline,
                        filter: VaccinationFilter.extraDoses,
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          headingForFilter(),
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: primaryTextColor,
                          ),
                        ),
                      ),
                      Text(
                        recordCountText,
                        style: TextStyle(
                          fontSize: 12,
                          color: secondaryTextColor,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  if (_isLoading)
                    _loadingState()
                  else if (_loadError != null)
                    _errorState()
                  else if (filteredRecords.isEmpty)
                    emptyState()
                  else
                    // The list expands to its full height but does not scroll
                    // independently. The outer page scroll handles scrolling.
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 8),
                      itemCount: filteredRecords.length,
                      itemBuilder: (context, index) {
                        return recordCard(filteredRecords[index]);
                      },
                    ),

                  const SizedBox(height: 8),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _isLoading || _loadError != null
                          ? null
                          : addVaccination,
                      icon: const Icon(Icons.add),
                      label: Text(
                        l10n.vaccinationAdd,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryTeal,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey.shade500,
                        disabledForegroundColor: Colors.white70,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class VaccinationFormDialog extends StatefulWidget {
  const VaccinationFormDialog({super.key});

  @override
  State<VaccinationFormDialog> createState() => _VaccinationFormDialogState();
}

class _VaccinationFormDialogState extends State<VaccinationFormDialog> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _customVaccineController =
      TextEditingController();
  final TextEditingController _givenByController = TextEditingController();

  AnimalRecord? selectedAnimal;
  VaccineOption? selectedVaccine;

  DateTime dateGiven = DateUtils.dateOnly(DateTime.now());
  DateTime? nextDueDate;
  bool isExtraDose = false;

  bool get isDarkMode => Theme.of(context).brightness == Brightness.dark;

  Color get dialogColor => isDarkMode ? darkCard : Colors.white;

  Color get primaryTextColor => isDarkMode ? const Color(0xFFF1F5F5) : darkTeal;

  Color get secondaryTextColor =>
      isDarkMode ? darkSecondaryText : Colors.black54;

  Color get fieldFillColor =>
      isDarkMode ? const Color(0xFF182426) : Colors.white;

  Color get fieldBorderColor =>
      isDarkMode ? darkBorder : const Color(0xFFD5DFDE);

  bool get isCustomVaccine => selectedVaccine?.name == otherVaccine.name;

  String normalizeTag(String tag) => tag.trim().toUpperCase();

  List<AnimalRecord> get uniqueAnimals {
    final seen = <String>{};
    final result = <AnimalRecord>[];

    for (final animal in AnimalStore.animals.value) {
      final tag = normalizeTag(animal.tag);

      if (tag.isNotEmpty && seen.add(tag)) {
        result.add(animal);
      }
    }

    return result;
  }

  @override
  void dispose() {
    _customVaccineController.dispose();
    _givenByController.dispose();
    super.dispose();
  }

  InputDecoration formDecoration({
    required String label,
    String? hint,
    Widget? prefixIcon,
    String? helperText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helperText,
      labelStyle: TextStyle(color: secondaryTextColor),
      hintStyle: TextStyle(color: secondaryTextColor),
      helperStyle: TextStyle(color: secondaryTextColor, fontSize: 11),
      prefixIcon: prefixIcon,
      filled: true,
      fillColor: fieldFillColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: fieldBorderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryTeal, width: 1.8),
      ),
    );
  }

  Future<void> chooseDate({required bool isNextDate}) async {
    final l10n = AppLocalizations.of(context)!;
    final today = DateUtils.dateOnly(DateTime.now());
    final givenDate = DateUtils.dateOnly(dateGiven);

    final requestedInitialDate = isNextDate
        ? (nextDueDate ?? (today.isBefore(givenDate) ? givenDate : today))
        : dateGiven;

    final firstAllowedDate = isNextDate ? givenDate : DateTime(2020);
    final initialDate = requestedInitialDate.isBefore(firstAllowedDate)
        ? firstAllowedDate
        : requestedInitialDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstAllowedDate,
      lastDate: DateTime(2100),
      helpText: isNextDate
          ? l10n.vaccinationSelectNextDoseDate
          : l10n.vaccinationSelectDateGiven,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: primaryTeal,
              surface: dialogColor,
              onSurface: primaryTextColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked == null || !mounted) return;

    setState(() {
      if (isNextDate) {
        nextDueDate = picked;
      } else {
        dateGiven = picked;

        if (nextDueDate != null &&
            DateUtils.dateOnly(nextDueDate!)
                .isBefore(DateUtils.dateOnly(dateGiven))) {
          nextDueDate = null;
        }
      }
    });
  }

  String displayDate(DateTime? date) {
    final l10n = AppLocalizations.of(context)!;

    if (date == null) return l10n.vaccinationSelectDate;

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  void saveVaccination() {
    final l10n = AppLocalizations.of(context)!;

    if (!_formKey.currentState!.validate()) return;

    if (selectedAnimal == null || selectedVaccine == null) return;

    final vaccineName = isCustomVaccine
        ? _customVaccineController.text.trim()
        : selectedVaccine!.name;

    if (nextDueDate != null &&
        DateUtils.dateOnly(nextDueDate!)
            .isBefore(DateUtils.dateOnly(dateGiven))) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.vaccinationNextDateError)));
      return;
    }

    final record = VaccinationRecord(
      animalTag: normalizeTag(selectedAnimal!.tag),
      vaccineName: vaccineName,
      dateGiven: dateGiven,
      nextDueDate: nextDueDate,
      givenBy: _givenByController.text.trim().isEmpty
          ? null
          : _givenByController.text.trim(),
      courseCompleted: false,
      isExtraDose: isExtraDose,
    );

    Navigator.of(context).pop(record);
  }

  Widget dateField({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
    required IconData icon,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: InputDecorator(
          decoration: formDecoration(
            label: label,
            prefixIcon: Icon(icon, color: primaryTeal, size: 20),
          ),
          child: Text(
            displayDate(date),
            style: TextStyle(fontSize: 12, color: primaryTextColor),
          ),
        ),
      ),
    );
  }

  Widget buildVaccineDropdown(List<VaccineOption> availableVaccines) {
    final l10n = AppLocalizations.of(context)!;

    final selectedOptionExists = availableVaccines.any(
      (vaccine) => vaccine.name == selectedVaccine?.name,
    );

    return DropdownButtonFormField<VaccineOption>(
      initialValue: selectedOptionExists ? selectedVaccine : null,
      isExpanded: true,
      dropdownColor: dialogColor,
      style: TextStyle(color: primaryTextColor),
      selectedItemBuilder: (context) {
        return availableVaccines.map((vaccine) {
          return Align(
            alignment: Alignment.centerLeft,
            child: Text(
              vaccine.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: primaryTextColor,
              ),
            ),
          );
        }).toList();
      },
      decoration:
          formDecoration(
            label: l10n.vaccinationVaccineDisease,
            helperText: l10n.vaccinationVetAdvice,
            prefixIcon: const Icon(Icons.vaccines_outlined, color: primaryTeal),
          ).copyWith(
            floatingLabelBehavior: FloatingLabelBehavior.always,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 16,
            ),
          ),
      items: availableVaccines.map((vaccine) {
        return DropdownMenuItem<VaccineOption>(
          value: vaccine,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                vaccine.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: primaryTextColor,
                ),
              ),
              Text(
                vaccine.urduDisease,
                textDirection: TextDirection.rtl,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: secondaryTextColor),
              ),
            ],
          ),
        );
      }).toList(),
      onChanged: selectedAnimal == null
          ? null
          : (vaccine) {
              setState(() {
                selectedVaccine = vaccine;
                _customVaccineController.clear();
              });
            },
      validator: (value) =>
          value == null ? l10n.vaccinationSelectVaccine : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final animals = uniqueAnimals;

    final availableVaccines = selectedAnimal == null
        ? <VaccineOption>[]
        : vaccinesForSpecies(selectedAnimal!.species);

    final selectedAnimalExists = animals.any(
      (animal) =>
          normalizeTag(animal.tag) == normalizeTag(selectedAnimal?.tag ?? ''),
    );

    return AlertDialog(
      backgroundColor: dialogColor,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(
        l10n.vaccinationAdd,
        style: TextStyle(fontWeight: FontWeight.bold, color: primaryTextColor),
      ),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (animals.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      l10n.vaccinationAddAnimalFirst,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  )
                else
                  DropdownButtonFormField<AnimalRecord>(
                    initialValue: selectedAnimalExists ? selectedAnimal : null,
                    isExpanded: true,
                    dropdownColor: dialogColor,
                    style: TextStyle(color: primaryTextColor),
                    decoration: formDecoration(
                      label: l10n.vaccinationSelectAnimal,
                      prefixIcon: const Icon(
                        Icons.pets_outlined,
                        color: primaryTeal,
                      ),
                    ),
                    items: animals.map((animal) {
                      return DropdownMenuItem<AnimalRecord>(
                        value: animal,
                        child: Text(
                          '${animal.name} (${animal.tag})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: primaryTextColor),
                        ),
                      );
                    }).toList(),
                    onChanged: (animal) {
                      setState(() {
                        selectedAnimal = animal;
                        selectedVaccine = null;
                        _customVaccineController.clear();
                      });
                    },
                    validator: (value) => value == null
                        ? l10n.vaccinationFormSelectAnimalError
                        : null,
                  ),
                const SizedBox(height: 14),
                buildVaccineDropdown(availableVaccines),
                if (isCustomVaccine) ...[
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _customVaccineController,
                    style: TextStyle(color: primaryTextColor),
                    decoration: formDecoration(
                      label: l10n.vaccinationEnterVaccineName,
                      hint: l10n.vaccinationVetRecommended,
                    ),
                    validator: (value) {
                      if (isCustomVaccine &&
                          (value == null || value.trim().isEmpty)) {
                        return l10n.vaccinationEnterVaccineError;
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    dateField(
                      label: l10n.vaccinationDateGiven,
                      date: dateGiven,
                      onTap: () => chooseDate(isNextDate: false),
                      icon: Icons.event_available_outlined,
                    ),
                    const SizedBox(width: 10),
                    dateField(
                      label: l10n.vaccinationNextDoseOptional,
                      date: nextDueDate,
                      onTap: () => chooseDate(isNextDate: true),
                      icon: Icons.calendar_month_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                CheckboxListTile(
                  value: isExtraDose,
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  activeColor: primaryTeal,
                  checkColor: Colors.white,
                  title: Text(
                    l10n.vaccinationExtraBooster,
                    style: TextStyle(fontSize: 13, color: primaryTextColor),
                  ),
                  onChanged: (value) {
                    setState(() {
                      isExtraDose = value ?? false;
                    });
                  },
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _givenByController,
                  style: TextStyle(color: primaryTextColor),
                  decoration: formDecoration(
                    label: l10n.vaccinationGivenByOptional,
                    prefixIcon: const Icon(
                      Icons.person_outline,
                      color: primaryTeal,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.vaccinationDisclaimer,
                  style: TextStyle(fontSize: 11, color: secondaryTextColor),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            l10n.vaccinationCancel,
            style: TextStyle(color: secondaryTextColor),
          ),
        ),
        ElevatedButton(
          onPressed: animals.isEmpty ? null : saveVaccination,
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryTeal,
            foregroundColor: Colors.white,
            disabledBackgroundColor: Colors.grey.shade500,
            disabledForegroundColor: Colors.white70,
          ),
          child: Text(l10n.vaccinationSave),
        ),
      ],
    );
  }
}
