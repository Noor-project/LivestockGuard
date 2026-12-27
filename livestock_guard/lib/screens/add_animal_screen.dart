import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import 'animal_store.dart';

class AddAnimalScreen extends StatefulWidget {
  const AddAnimalScreen({super.key});

  @override
  State<AddAnimalScreen> createState() => _AddAnimalScreenState();
}

class _AddAnimalScreenState extends State<AddAnimalScreen> {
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

  bool _isSaving = false;
  String? _tagError;

  @override
  void dispose() {
    _nameController.dispose();
    _tagController.dispose();
    _breedController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final l = AppLocalizations.of(context)!;

    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1200,
      );

      if (image == null || !mounted) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        _imageBytes = bytes;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l.unableToSelectPhoto(e.toString()))),
      );
    }
  }

  Future<void> _showPhotoOptions() async {
    final l = AppLocalizations.of(context)!;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt_rounded),
                  title: Text(l.takePhoto),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickImage(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_rounded),
                  title: Text(l.chooseFromGallery),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickImage(ImageSource.gallery);
                  },
                ),
                if (_imageBytes != null)
                  ListTile(
                    leading: const Icon(Icons.delete_outline_rounded),
                    title: Text(l.removePhoto),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      setState(() {
                        _imageBytes = null;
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

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  String _duplicateTagMessage(AppLocalizations l) {
    if (l.localeName == 'ur') {
      return 'یہ جانور کا ٹیگ آپ کے فارم میں پہلے سے موجود ہے۔ براہِ کرم دوسرا ٹیگ درج کریں۔';
    }

    return 'This animal tag already exists on your farm. Please enter a different tag.';
  }

  Future<void> _saveAnimal() async {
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
      final tagAlreadyExists = await AnimalStore.isTagTaken(
        _tagController.text,
      );

      if (!mounted) return;

      if (tagAlreadyExists) {
        setState(() {
          _isSaving = false;
          _tagError = _duplicateTagMessage(l);
        });

        _formKey.currentState!.validate();
        return;
      }

      final weightText = _weightController.text.trim();
      final double? weightKg = weightText.isEmpty
          ? null
          : double.tryParse(weightText);

      final animal = AnimalRecord(
        name: _nameController.text.trim(),
        tag: _tagController.text.trim().toUpperCase(),
        species: _species!,
        sex: _sex!,
        breed: _breedController.text.trim(),
        dateOfBirth: _dateOfBirth == null ? null : _formatDate(_dateOfBirth!),
        weightKg: weightKg,
        imageBytes: _imageBytes,
      );

      await AnimalStore.addAnimal(animal);

      if (!mounted) return;

      Navigator.pop(context, animal);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      final message = error.toString().contains('DUPLICATE_ANIMAL_TAG')
          ? _duplicateTagMessage(l)
          : l.localeName == 'ur'
          ? 'جانور محفوظ نہیں ہو سکا۔ براہِ کرم دوبارہ کوشش کریں۔'
          : 'Could not save animal. Please try again.\n$error';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 6)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          l.addAnimal,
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
                l.addAnimalDescription,
                style: TextStyle(fontSize: 14, color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 24),

              // Animal photo
              Center(
                child: InkWell(
                  onTap: _isSaving ? null : _showPhotoOptions,
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    width: 142,
                    height: 142,
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: colors.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _imageBytes != null
                        ? Image.memory(_imageBytes!, fit: BoxFit.cover)
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_a_photo_outlined,
                                size: 38,
                                color: AppColors.primary,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l.addPhoto,
                                style: TextStyle(
                                  color: colors.onSurface,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              _fieldLabel(l.species),
              DropdownButtonFormField<String>(
                value: _species,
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
                value: _sex,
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
                  foregroundColor: Theme.of(context).colorScheme.onSurface,
                  side: BorderSide(color: colors.outlineVariant),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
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

              // Optional animal weight, saved in kilograms.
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

                  // Weight is optional.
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
                  onPressed: _isSaving ? null : _saveAnimal,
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
                      : const Icon(Icons.check_circle_outline_rounded),
                  label: Text(
                    _isSaving ? l.saving : l.saveAnimal,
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
      fillColor: Theme.of(context).colorScheme.surface,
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
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }
}
