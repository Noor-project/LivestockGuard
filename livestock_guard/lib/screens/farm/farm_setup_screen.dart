import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/farm_types.dart';
import '../../theme/app_colors.dart';
import '../../widgets/auth_layout.dart';
import '../dashboard/dashboard_logic.dart';

class FarmSetupScreen extends StatefulWidget {
  const FarmSetupScreen({super.key});

  @override
  State<FarmSetupScreen> createState() => _FarmSetupScreenState();
}

class _FarmSetupScreenState extends State<FarmSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _locationKey = GlobalKey<FormFieldState<String>>();
  final _farmName = TextEditingController();
  final _location = TextEditingController(); // village or city NAME
  final _size = TextEditingController();

  String? _farmId; // null = the farmer has no farm yet
  String? _farmType;
  String? _photoBase64; // the photo as text, saved inside the farm document
  ImageProvider? _photo; // the same photo, ready to show
  double? _lat;
  double? _lng;
  bool _saving = false;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  @override
  void dispose() {
    _farmName.dispose();
    _location.dispose();
    _size.dispose();
    super.dispose();
  }

  // If the farmer already has a farm, fill the form with it (edit mode)
  Future<void> _loadExisting() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final snap = await FirebaseFirestore.instance
          .collection('farms')
          .where('ownerId', isEqualTo: user.uid)
          .limit(1)
          .get();
      if (snap.docs.isEmpty || !mounted) return;
      final doc = snap.docs.first;
      final data = doc.data();
      _farmId = doc.id;
      _farmName.text = (data['name'] as String?) ?? '';

      // Old farms saved numbers like "31.5449, 73.1322" here.
      // Leave the box empty so the farmer types the village or city name.
      final savedLocation = (data['location'] as String?) ?? '';
      _location.text = looksLikeCoordinates(savedLocation) ? '' : savedLocation;

      final type = data['farmType'] as String?;
      _farmType = farmTypeCodes.contains(type) ? type : null;
      final size = data['size'] as num?;
      if (size != null) {
        _size.text = size == size.roundToDouble()
            ? size.toInt().toString()
            : size.toString();
      }
      _lat = (data['latitude'] as num?)?.toDouble();
      _lng = (data['longitude'] as num?)?.toDouble();
      final b64 = data['photoBase64'] as String?;
      if (b64 != null && b64.isNotEmpty) {
        _photoBase64 = b64;
        _photo = MemoryImage(base64Decode(b64));
      }
      setState(() {});
    } catch (_) {
      // No internet: the form simply stays empty
    }
  }

  // Shows a message at the bottom (checks the screen is still open)
  void _say(String Function(AppLocalizations l) text) {
    if (!mounted) return;
    final l = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text(l))));
  }

  Future<void> _removePhoto() async {
    setState(() {
      _photoBase64 = null;
      _photo = null;
    });

    // Existing farm: remove the photo from the saved farm right away.
    if (_farmId != null) {
      try {
        await FirebaseFirestore.instance
            .collection('farms')
            .doc(_farmId)
            .update({'photoBase64': null});
      } catch (_) {
        _say((l) => l.authGenericError);
      }
    }
  }

  // ---- Photo
  void _choosePhoto() {
    final l = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l.photoGallery),
              onTap: () {
                Navigator.pop(sheet);
                _pickPhoto(ImageSource.gallery);
              },
            ),
            if (!kIsWeb)
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: Text(l.photoCamera),
                onTap: () {
                  Navigator.pop(sheet);
                  _pickPhoto(ImageSource.camera);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      // The picker shrinks the photo, so it fits inside the database document
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 800,
        imageQuality: 70,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.length > 700 * 1024) {
        _say((l) => l.photoTooLarge);
        return;
      }
      setState(() {
        _photoBase64 = base64Encode(bytes);
        _photo = MemoryImage(bytes);
      });
    } catch (_) {
      _say((l) => l.authGenericError);
    }
  }

  // ---- GPS
  // Turns a GPS point into a place name, like "Madina Town, Faisalabad".
  // It uses OpenStreetMap (free, no key). Returns null if no name is found
  // (for example no internet), then the farmer types the name.
  Future<String?> _placeName(double lat, double lng) async {
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'format': 'jsonv2',
        'lat': lat.toString(),
        'lon': lng.toString(),
        'zoom': '14',
        'addressdetails': '1',
        'accept-language': 'en',
      });

      final res = await http
          .get(
            uri,
            headers: kIsWeb ? null : {'User-Agent': 'LivestockGuard-FYP/1.0'},
          )
          .timeout(const Duration(seconds: 8));

      if (res.statusCode != 200) return null;

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final address = data['address'] as Map<String, dynamic>?;
      if (address == null) return null;

      // First key that has a text value
      String? pick(List<String> keys) {
        for (final key in keys) {
          final value = address[key];
          if (value is String && value.isNotEmpty) return value;
        }
        return null;
      }

      final area = pick([
        'suburb',
        'neighbourhood',
        'quarter',
        'village',
        'hamlet',
      ]);
      final city = pick([
        'city',
        'town',
        'municipality',
        'county',
        'state_district',
      ]);

      final parts = <String>[?area, if (city != null && city != area) city];

      return parts.isEmpty ? null : parts.join(', ');
    } catch (_) {
      return null;
    }
  }

  // GPS saves the exact point and fills the place name by itself.
  // The farmer can still change the name.
  Future<void> _useGps() async {
    setState(() => _locating = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _say((l) => l.gpsOff);
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _say((l) => l.gpsDenied);
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      _lat = pos.latitude;
      _lng = pos.longitude;

      final name = await _placeName(pos.latitude, pos.longitude);

      if (name != null) {
        _location.text = name;
        _locationKey.currentState?.validate(); // clears an old red message
        _say((l) => l.locationGpsSaved);
      } else {
        // No name found: the farmer types it.
        _say((l) => l.gpsFound);
      }
    } catch (_) {
      _say((l) => l.gpsOff);
    } finally {
      // Rebuild the screen so the "GPS location saved" note appears
      if (mounted) setState(() => _locating = false);
    }
  }

  // ---- Save
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (r) => false);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      final db = FirebaseFirestore.instance;
      final sizeText = _size.text.trim().replaceAll(',', '.');
      final data = <String, Object?>{
        'name': _farmName.text.trim(),
        'location': _location.text.trim(),
        'farmType': _farmType,
        'size': sizeText.isEmpty ? null : double.tryParse(sizeText),
        'latitude': _lat,
        'longitude': _lng,
        'photoBase64': _photoBase64,
        'ownerId': user.uid,
      };

      if (_farmId == null) {
        // First time: create the farm, then remember its id on the user
        final ref = await db.collection('farms').add({
          ...data,
          'createdAt': FieldValue.serverTimestamp(),
        });
        await db.collection('users').doc(user.uid).set({
          'farmId': ref.id,
        }, SetOptions(merge: true));
      } else {
        // Edit: update the existing farm
        await db.collection('farms').doc(_farmId).update({
          ...data,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;
      if (Navigator.canPop(context)) {
        Navigator.pop(context); // opened from the app: go back
      } else {
        // first time after Register: nothing to go back to
        Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (r) => false);
      }
    } catch (_) {
      _say((l) => l.authGenericError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return AuthLayout(
      // Back arrow only when opened from inside the app (not after Register)
      showBack: Navigator.canPop(context),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthHeading(title: l.farmSetupTitle, subtitle: l.farmSetupSubtitle),
            const SizedBox(height: 20),
            if (_photo != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image(
                  image: _photo!,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 12),
            ],
            OutlinedButton.icon(
              onPressed: _choosePhoto,
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(_photo == null ? l.addFarmPhoto : l.changePhoto),
            ),
            if (_photo != null)
              TextButton.icon(
                onPressed: _removePhoto,
                icon: const Icon(Icons.delete_outline),
                label: Text(l.removePhoto),
              ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _farmName,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: l.farmName,
                prefixIcon: const Icon(Icons.agriculture),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l.enterFarmName : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: ValueKey(_farmType),
              initialValue: _farmType,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l.farmType,
                prefixIcon: const Icon(Icons.category_outlined),
              ),
              items: [
                for (final code in farmTypeCodes)
                  DropdownMenuItem(
                    value: code,
                    child: Text(farmTypeLabel(l, code)!),
                  ),
              ],
              onChanged: (v) => setState(() => _farmType = v),
              validator: (v) => v == null ? l.selectFarmType : null,
            ),
            const SizedBox(height: 12),
            // The farmer types a village or city NAME here (not numbers)
            TextFormField(
              key: _locationKey,
              controller: _location,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: l.locationField,
                prefixIcon: const Icon(Icons.location_on_outlined),
                // Shows after the GPS button worked
                helperText: (_lat != null && _lng != null)
                    ? l.locationGpsSaved
                    : null,
              ),
              validator: (v) {
                final t = (v ?? '').trim();
                if (t.isEmpty || looksLikeCoordinates(t)) {
                  return l.enterLocation;
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _locating ? null : _useGps,
              icon: _locating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location),
              label: Text(l.useGps),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _size,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                LengthLimitingTextInputFormatter(8),
              ],
              decoration: InputDecoration(
                labelText: l.farmSize,
                prefixIcon: const Icon(Icons.square_foot),
              ),
              // Optional: empty is fine, but if typed it must be a number > 0
              validator: (v) {
                final t = (v ?? '').trim().replaceAll(',', '.');
                if (t.isEmpty) return null;
                final n = double.tryParse(t);
                return (n == null || n <= 0) ? l.enterValidSize : null;
              },
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.onAccent,
                      ),
                    )
                  : Text(l.saveFarm),
            ),
          ],
        ),
      ),
    );
  }
}
