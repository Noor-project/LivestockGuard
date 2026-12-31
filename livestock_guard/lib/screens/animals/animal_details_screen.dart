import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import 'animal_store.dart';
import 'edit_animal_screen.dart';

class AnimalDetailsScreen extends StatelessWidget {
  const AnimalDetailsScreen({super.key, required this.animal});

  final AnimalRecord animal;

  static const Color _accentOrange = Color(0xFFE46C1C);

  static const Color _darkCard = Color(0xFF203438);
  static const Color _darkBorder = Color(0xFF3A5559);
  static const Color _darkText = Color(0xFFE8F0EF);
  static const Color _darkMuted = Color(0xFFB7C7C8);

  Future<void> _editAnimal(BuildContext context) async {
    final updatedAnimal = await Navigator.of(context).push<AnimalRecord>(
      MaterialPageRoute(builder: (_) => EditAnimalScreen(animal: animal)),
    );

    if (updatedAnimal == null || !context.mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => AnimalDetailsScreen(animal: updatedAnimal),
      ),
    );
  }

  Future<void> _deleteAnimal(BuildContext context) async {
    final l = AppLocalizations.of(context)!;

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final isDarkMode =
            Theme.of(dialogContext).brightness == Brightness.dark;

        return AlertDialog(
          backgroundColor: isDarkMode ? _darkCard : AppColors.ivory,
          surfaceTintColor: Colors.transparent,
          title: Text(
            l.deleteAnimalQuestion,
            style: TextStyle(
              color: isDarkMode ? _darkText : AppColors.primaryDark,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Text(
            l.deleteAnimalPrompt(animal.name),
            style: TextStyle(color: isDarkMode ? _darkMuted : AppColors.muted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                l.cancel,
                style: TextStyle(
                  color: isDarkMode ? _darkMuted : AppColors.muted,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _accentOrange,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l.delete),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true || !context.mounted) return;

    try {
      await AnimalStore.removeAnimal(animal);

      if (!context.mounted) return;

      Navigator.of(context).pop(true);
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to delete this animal. '
            'Please check your connection and try again.',
          ),
        ),
      );
    }
  }

  String _displayValue(String? value, AppLocalizations l) {
    if (value == null || value.trim().isEmpty) {
      return l.notProvided;
    }

    return value.trim();
  }

  String _formatWeight(double? weightKg, AppLocalizations l) {
    if (weightKg == null || !weightKg.isFinite || weightKg <= 0) {
      return l.notProvided;
    }

    final formattedWeight = weightKg
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'\.?0+$'), '');

    return '$formattedWeight kg';
  }

  String _localizedSpecies(String value, AppLocalizations l) {
    switch (value.trim().toLowerCase()) {
      case 'cattle':
      case 'cow':
        return l.cattle;
      case 'buffalo':
      case 'buffaloes':
        return l.buffaloes;
      case 'goat':
      case 'goats':
        return l.goats;
      default:
        return value;
    }
  }

  String _localizedSex(String value, AppLocalizations l) {
    switch (value.trim().toLowerCase()) {
      case 'female':
        return l.female;
      case 'male':
        return l.male;
      default:
        return value;
    }
  }

  DateTime? _parseDate(String? value) {
    if (value == null || value.trim().isEmpty) return null;

    final parts = value.trim().split('/');

    if (parts.length == 3) {
      final day = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);

      if (day != null && month != null && year != null) {
        final date = DateTime(year, month, day);

        if (date.year == year && date.month == month && date.day == day) {
          return date;
        }
      }
    }

    return DateTime.tryParse(value.trim());
  }

  String _formatDate(String? value, AppLocalizations l) {
    final date = _parseDate(value);

    if (date == null) return l.notProvided;

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  String _calculateAge(String? value, AppLocalizations l) {
    final dob = _parseDate(value);

    if (dob == null) return l.notProvided;

    final today = DateTime.now();

    int years = today.year - dob.year;
    int months = today.month - dob.month;

    if (today.day < dob.day) {
      months--;
    }

    if (months < 0) {
      years--;
      months += 12;
    }

    if (years < 0) return l.invalidDate;

    if (years == 0 && months == 0) {
      return l.lessThanOneMonth;
    }

    final monthText = months == 1 ? l.month : l.months;
    final yearText = years == 1 ? l.year : l.years;

    if (years == 0) {
      return '$months $monthText';
    }

    if (months == 0) {
      return '$years $yearText';
    }

    return '$years $yearText, $months $monthText';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final animalNameColor = isDarkMode
        ? const Color(0xFF72DDE0)
        : AppColors.primaryDark;

    final animalTagColor = isDarkMode ? _darkMuted : AppColors.muted;
    final cardColor = isDarkMode ? _darkCard : AppColors.ivory;
    final borderColor = isDarkMode ? _darkBorder : AppColors.border;
    final detailTextColor = isDarkMode ? _darkText : AppColors.primaryDark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Text(
          l.animalDetails,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: l.localeName == 'ur'
                  ? 'جانور میں ترمیم کریں'
                  : 'Edit Animal',
              onPressed: () => _editAnimal(context),
              icon: const Icon(Icons.edit_rounded),
              color: Colors.white,
              iconSize: 25,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  width: 170,
                  height: 170,
                  child: _buildAnimalImage(isDarkMode),
                ),
              ),
            ),

            const SizedBox(height: 18),

            Center(
              child: Text(
                animal.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: animalNameColor,
                ),
              ),
            ),

            const SizedBox(height: 5),

            Center(
              child: Text(
                '${l.tagLabel}: ${animal.tag}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: animalTagColor,
                ),
              ),
            ),

            const SizedBox(height: 24),

            Container(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 5,
                        height: 25,
                        decoration: BoxDecoration(
                          color: _accentOrange,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l.animalInformation,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: detailTextColor,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  _detailLine(
                    context,
                    l.animalType,
                    _localizedSpecies(animal.species, l),
                  ),

                  _detailLine(context, l.sex, _localizedSex(animal.sex, l)),

                  _detailLine(context, l.breed, _displayValue(animal.breed, l)),

                  _detailLine(
                    context,
                    l.dateOfBirth,
                    _formatDate(animal.dateOfBirth, l),
                  ),

                  _detailLine(
                    context,
                    l.animalWeight,
                    _formatWeight(animal.weightKg, l),
                  ),

                  _detailLine(
                    context,
                    l.age,
                    _calculateAge(animal.dateOfBirth, l),
                    last: true,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Delete Animal button remains unchanged.
            SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () => _deleteAnimal(context),
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(
                  l.deleteAnimal,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _accentOrange,
                  side: const BorderSide(color: _accentOrange),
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
  }

  Widget _buildAnimalImage(bool isDarkMode) {
    if (animal.imageBytes != null) {
      return Image.memory(
        animal.imageBytes!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _imagePlaceholder(isDarkMode);
        },
      );
    }

    final imageUrl = animal.imageUrl;

    if (imageUrl != null && imageUrl.isNotEmpty) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;

          return Container(
            color: isDarkMode ? _darkCard : AppColors.mist,
            alignment: Alignment.center,
            child: const CircularProgressIndicator(),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return _imagePlaceholder(isDarkMode);
        },
      );
    }

    return _imagePlaceholder(isDarkMode);
  }

  Widget _detailLine(
    BuildContext context,
    String label,
    String value, {
    bool last = false,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: last
            ? null
            : Border(
                bottom: BorderSide(
                  color: isDarkMode ? _darkBorder : AppColors.border,
                  width: 0.8,
                ),
              ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: _accentOrange,
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: isDarkMode ? _darkText : AppColors.primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder(bool isDarkMode) {
    return Container(
      color: isDarkMode ? _darkCard : AppColors.mist,
      alignment: Alignment.center,
      child: Icon(
        Icons.photo_camera_outlined,
        size: 55,
        color: isDarkMode ? _darkText : AppColors.primaryDark,
      ),
    );
  }
}
