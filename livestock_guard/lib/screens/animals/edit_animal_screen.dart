import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import 'animal_store.dart';

class EditAnimalScreen extends StatefulWidget {
  const EditAnimalScreen({super.key, required this.animal});

  final AnimalRecord animal;

  @override
  State<EditAnimalScreen> createState() => _EditAnimalScreenState();
}

class _EditAnimalScreenState extends State<EditAnimalScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _tagController = TextEditingController();
  final _breedController = TextEditingController();
  final _weightController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  String? _species;
  String? _sex;
  DateTime? _dateOfBirth;
  Uint8List? _imageBytes;

  bool _removePhoto = false;
  bool _isSaving = false;
  String? _tagError;

  @override
  void initState() {
    super.initState();

    final animal = widget.animal;

    _nameController.text = animal.name;
    _tagController.text = animal.tag;
    _breedController.text = animal.breed;
    _weightController.text = animal.weightKg?.toString() ?? '';

    _species = animal.species;
    _sex = animal.sex;
    _dateOfBirth = _parseDate(animal.dateOfBirth);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _tagController.dispose();
    _breedController.dispose();
    _weightController.dispose();
    super.dispose();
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

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final photo = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1200,
      );

      if (photo == null || !mounted) return;

      final bytes = await photo.readAsBytes();

      if (!mounted) return;

      setState(() {
        _imageBytes = bytes;
        _removePhoto = false;
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unable to select photo: $error')));
    }
  }

  Future<void> _showPhotoOptions() async {
    final l = AppLocalizations.of(context)!;

    final hasExistingPhoto = widget.animal.imageUrl?.isNotEmpty ?? false;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt_rounded),
                  title: Text(l.takePhoto),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickPhoto(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_rounded),
                  title: Text(l.chooseFromGallery),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickPhoto(ImageSource.gallery);
                  },
                ),
                if (_imageBytes != null || (!_removePhoto && hasExistingPhoto))
                  ListTile(
                    leading: const Icon(Icons.delete_outline_rounded),
                    title: Text(l.removePhoto),
                    onTap: () {
                      Navigator.pop(sheetContext);

                      setState(() {
                        _imageBytes = null;
                        _removePhoto = true;
                      });
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _selectDate() async {
    final l = AppLocalizations.of(context)!;
    final today = DateTime.now();

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? today,
      firstDate: DateTime(1990),
      lastDate: today,
      helpText: l.selectDateOfBirth,
    );

    if (selectedDate != null && mounted) {
      setState(() {
        _dateOfBirth = selectedDate;
      });
    }
  }

  String _duplicateTagMessage(AppLocalizations l) {
    if (l.localeName == 'ur') {
      return 'یہ ٹیگ کسی دوسرے جانور کے لیے پہلے سے موجود ہے۔ براہِ کرم دوسرا ٹیگ درج کریں۔';
    }

    return 'This tag already belongs to another animal on your farm.';
  }

  Future<void> _saveChanges() async {
    final l = AppLocalizations.of(context)!;

    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) return;

    if (_species == null || _sex == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.selectAnimalTypeAndSex)));
      return;
    }

    setState(() {
      _isSaving = true;
      _tagError = null;
    });

    try {
      final weightText = _weightController.text.trim();

      final double? weightKg = weightText.isEmpty
          ? null
          : double.tryParse(weightText);

      final editedAnimal = AnimalRecord(
        name: _nameController.text.trim(),
        tag: _tagController.text.trim().toUpperCase(),
        species: _species!,
        sex: _sex!,
        breed: _breedController.text.trim(),
        dateOfBirth: _dateOfBirth == null ? null : _formatDate(_dateOfBirth!),
        weightKg: weightKg,
        imageBytes: _imageBytes,
        imageUrl: widget.animal.imageUrl,
        documentId: widget.animal.documentId,
      );

      final updatedAnimal = await AnimalStore.updateAnimal(
        editedAnimal,
        removePhoto: _removePhoto,
      );

      if (!mounted) return;

      Navigator.of(context).pop(updatedAnimal);
    } catch (error) {
      if (!mounted) return;

      final isDuplicate = error.toString().contains('DUPLICATE_ANIMAL_TAG');

      setState(() {
        _isSaving = false;

        if (isDuplicate) {
          _tagError = _duplicateTagMessage(l);
        }
      });

      if (isDuplicate) {
        _formKey.currentState!.validate();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l.localeName == 'ur'
                  ? 'تبدیلیاں محفوظ نہیں ہو سکیں۔ براہِ کرم دوبارہ کوشش کریں۔'
                  : 'Could not save changes. Please try again.\n$error',
            ),
            duration: const Duration(seconds: 6),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    final existingPhotoUrl = widget.animal.imageUrl;

    Widget photoContent;

    if (_imageBytes != null) {
      photoContent = Image.memory(_imageBytes!, fit: BoxFit.cover);
    } else if (!_removePhoto &&
        existingPhotoUrl != null &&
        existingPhotoUrl.isNotEmpty) {
      photoContent = Image.network(
        existingPhotoUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Icon(Icons.pets_rounded, size: 42, color: AppColors.primary);
        },
      );
    } else {
      photoContent = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_a_photo_outlined, size: 38, color: AppColors.primary),
          const SizedBox(height: 8),
          Text(
            l.addPhoto,
            style: TextStyle(
              color: colors.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          l.localeName == 'ur' ? 'جانور میں ترمیم' : 'Edit Animal',
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
            children: [
              Text(
                l.animalInformation,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l.localeName == 'ur'
                    ? 'جانور کی معلومات تبدیل کریں اور محفوظ کریں۔'
                    : 'Update the animal information and save your changes.',
                style: TextStyle(fontSize: 14, color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 24),

              Center(
                child: InkWell(
                  onTap: _isSaving ? null : _showPhotoOptions,
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    width: 142,
                    height: 142,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: colors.outlineVariant),
                    ),
                    child: Center(child: photoContent),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              _fieldLabel(l.species),
              DropdownButtonFormField<String>(
                initialValue: _species,
                decoration: _inputDecoration(l.selectAnimalType),
                items: [
                  DropdownMenuItem(value: 'Cattle', child: Text(l.cattle)),
                  DropdownMenuItem(value: 'Buffalo', child: Text(l.buffaloes)),
                  DropdownMenuItem(value: 'Goat', child: Text(l.goats)),
                ],
                validator: (value) {
                  if (value == null) return l.selectAnimalType;
                  return null;
                },
                onChanged: _isSaving
                    ? null
                    : (value) {
                        setState(() {
                          _species = value;
                        });
                      },
              ),

              const SizedBox(height: 18),

              _fieldLabel(l.animalName),
              TextFormField(
                controller: _nameController,
                enabled: !_isSaving,
                textCapitalization: TextCapitalization.words,
                decoration: _inputDecoration(
                  l.animalNameHint,
                  prefixIcon: Icons.pets_rounded,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l.enterAnimalName;
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              _fieldLabel(l.tagNumber),
              TextFormField(
                controller: _tagController,
                enabled: !_isSaving,
                textCapitalization: TextCapitalization.characters,
                decoration: _inputDecoration(
                  l.tagNumberHint,
                  prefixIcon: Icons.tag_rounded,
                ),
                onChanged: (_) {
                  if (_tagError != null) {
                    setState(() {
                      _tagError = null;
                    });
                  }
                },
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l.enterIdentificationNumber;
                  }

                  if (_tagError != null) return _tagError;

                  return null;
                },
              ),

              const SizedBox(height: 18),

              _fieldLabel(l.sex),
              DropdownButtonFormField<String>(
                initialValue: _sex,
                decoration: _inputDecoration(l.selectSex),
                items: [
                  DropdownMenuItem(value: 'Female', child: Text(l.female)),
                  DropdownMenuItem(value: 'Male', child: Text(l.male)),
                ],
                validator: (value) {
                  if (value == null) return l.selectSex;
                  return null;
                },
                onChanged: _isSaving
                    ? null
                    : (value) {
                        setState(() {
                          _sex = value;
                        });
                      },
              ),

              const SizedBox(height: 18),

              _fieldLabel('${l.dateOfBirth} (${l.optional})'),
              OutlinedButton.icon(
                onPressed: _isSaving ? null : _selectDate,
                icon: const Icon(Icons.calendar_month_rounded),
                label: Text(
                  _dateOfBirth == null
                      ? l.chooseDateOfBirth
                      : _formatDate(_dateOfBirth!),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.onSurface,
                  side: BorderSide(color: colors.outlineVariant),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),

              if (_dateOfBirth != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _isSaving
                        ? null
                        : () {
                            setState(() {
                              _dateOfBirth = null;
                            });
                          },
                    child: Text(
                      l.localeName == 'ur' ? 'تاریخ ہٹائیں' : 'Clear date',
                    ),
                  ),
                ),

              const SizedBox(height: 18),

              _fieldLabel('${l.breed} (${l.optional})'),
              TextFormField(
                controller: _breedController,
                enabled: !_isSaving,
                textCapitalization: TextCapitalization.words,
                decoration: _inputDecoration(
                  l.enterBreed,
                  prefixIcon: Icons.category_outlined,
                ),
              ),

              const SizedBox(height: 18),

              _fieldLabel('${l.animalWeight} (kg) (${l.optional})'),
              TextFormField(
                controller: _weightController,
                enabled: !_isSaving,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                decoration: _inputDecoration(
                  l.animalWeightHint,
                  prefixIcon: Icons.monitor_weight_outlined,
                ).copyWith(suffixText: 'kg'),
                validator: (value) {
                  final text = value?.trim() ?? '';

                  if (text.isEmpty) return null;

                  final weight = double.tryParse(text);

                  if (weight == null || !weight.isFinite || weight <= 0) {
                    return l.invalidAnimalWeight;
                  }

                  return null;
                },
              ),

              const SizedBox(height: 30),

              SizedBox(
                height: 56,
                child: FilledButton.icon(
                  onPressed: _isSaving ? null : _saveChanges,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(17),
                    ),
                  ),
                  icon: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(
                    _isSaving
                        ? l.saving
                        : l.localeName == 'ur'
                        ? 'تبدیلیاں محفوظ کریں'
                        : 'Save Changes',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: colors.onSurface,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, {IconData? prefixIcon}) {
    final colors = Theme.of(context).colorScheme;

    return InputDecoration(
      hintText: hint,
      prefixIcon: prefixIcon == null
          ? null
          : Icon(prefixIcon, color: colors.onSurfaceVariant),
      filled: true,
      fillColor: colors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }
}
