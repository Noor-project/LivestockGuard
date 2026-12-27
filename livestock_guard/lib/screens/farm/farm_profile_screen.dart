import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/farm_types.dart';
import '../../widgets/app_card.dart';

class FarmProfileScreen extends StatefulWidget {
  const FarmProfileScreen({super.key});

  @override
  State<FarmProfileScreen> createState() => _FarmProfileScreenState();
}

class _FarmProfileScreenState extends State<FarmProfileScreen> {
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _farm;
  late final Future<DocumentSnapshot<Map<String, dynamic>>> _owner;

  @override
  void initState() {
    super.initState();
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'none';
    final db = FirebaseFirestore.instance;
    // snapshots() = a stream: the screen updates by itself when data changes
    _farm = db
        .collection('farms')
        .where('ownerId', isEqualTo: uid)
        .limit(1)
        .snapshots();
    _owner = db.collection('users').doc(uid).get();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.farmProfile)),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _farm,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text(l.authGenericError));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snap.data!.docs;
          if (docs.isEmpty) return const _EmptyFarm();
          return _FarmBody(data: docs.first.data(), owner: _owner);
        },
      ),
    );
  }
}

// Shown when the farmer has not added a farm yet
class _EmptyFarm extends StatelessWidget {
  const _EmptyFarm();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.agriculture, size: 64, color: scheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
              l.noFarmYet,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l.noFarmSub,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.pushNamed(context, '/farm-setup'),
              child: Text(l.addYourFarm),
            ),
          ],
        ),
      ),
    );
  }
}

class _FarmBody extends StatelessWidget {
  const _FarmBody({required this.data, required this.owner});

  final Map<String, dynamic> data;
  final Future<DocumentSnapshot<Map<String, dynamic>>> owner;

  String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;

    final name = (data['name'] as String?) ?? '';
    final location = (data['location'] as String?) ?? '';
    final type = farmTypeLabel(l, data['farmType'] as String?);
    final size = data['size'] as num?;
    final sizeText = size == null
        ? null
        : (size == size.roundToDouble()
              ? size.toInt().toString()
              : size.toString());
    final lat = (data['latitude'] as num?)?.toDouble();
    final lng = (data['longitude'] as num?)?.toDouble();
    final created = (data['createdAt'] as Timestamp?)?.toDate();

    ImageProvider? photo;
    final b64 = data['photoBase64'] as String?;
    if (b64 != null && b64.isNotEmpty) {
      try {
        photo = MemoryImage(base64Decode(b64));
      } catch (_) {}
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Photo (or a plain picture if there is none)
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            height: 190,
            width: double.infinity,
            child: photo != null
                ? Image(image: photo, fit: BoxFit.cover)
                : Container(
                    color: scheme.primaryContainer,
                    child: Icon(
                      Icons.agriculture,
                      size: 64,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          name,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (type != null) _Chip(icon: Icons.category_outlined, text: type),
            if (sizeText != null)
              _Chip(icon: Icons.square_foot, text: l.farmSizeValue(sizeText)),
          ],
        ),
        const SizedBox(height: 20),
        AppCard(
          child: Column(
            children: [
              _InfoRow(
                icon: Icons.location_on_outlined,
                label: l.location,
                value: location.isEmpty ? l.notSet : location,
                note: (lat != null && lng != null)
                    ? '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}'
                    : null,
              ),
              const Divider(height: 1),
              // Owner details come from the users collection
              FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                future: owner,
                builder: (context, snap) {
                  final u = snap.data?.data();
                  final auth = FirebaseAuth.instance.currentUser;
                  final ownerName =
                      (u?['name'] as String?) ?? auth?.displayName ?? '';
                  final phone = (u?['phone'] as String?) ?? '';
                  final email = (u?['email'] as String?) ?? auth?.email ?? '';
                  return Column(
                    children: [
                      _InfoRow(
                        icon: Icons.person_outline,
                        label: l.owner,
                        value: ownerName.isEmpty ? l.notSet : ownerName,
                      ),
                      const Divider(height: 1),
                      _InfoRow(
                        icon: Icons.phone_outlined,
                        label: l.phoneNumber,
                        value: phone.isEmpty ? l.notSet : phone,
                      ),
                      const Divider(height: 1),
                      _InfoRow(
                        icon: Icons.email_outlined,
                        label: l.email,
                        value: email.isEmpty ? l.notSet : email,
                      ),
                    ],
                  );
                },
              ),
              if (created != null) ...[
                const Divider(height: 1),
                _InfoRow(
                  icon: Icons.event_outlined,
                  label: l.createdOn,
                  value: _date(created),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () => Navigator.pushNamed(context, '/farm-setup'),
          icon: const Icon(Icons.edit_outlined),
          label: Text(l.editFarm),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: scheme.onPrimaryContainer),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: scheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.note,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Icon(icon, color: scheme.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
                if (note != null)
                  Text(
                    note!,
                    style: TextStyle(
                      fontSize: 13,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
