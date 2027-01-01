import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../feed_module/feed_module.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/locale_controller.dart';
import '../animals/add_animal_screen.dart';
import '../animals/animal_store.dart';
import '../animals/animals_screen.dart';
import '../vaccination/vaccination_screen.dart';
import '../vaccination/vaccination_store.dart';
import '../vaccination/vaccines_due_screen.dart';
import 'dashboard_profile.dart';
import 'home_tab.dart';
import 'profile_tab.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _tab = 0;
  DashboardProfile? _profile;

  // The id of the farmer's farm (null until it is loaded or if there is none).
  String? _farmId;

  // true when the farm could not be loaded (for example no internet).
  bool _loadFailed = false;

  // Did the farmer add any feed? null = we are still checking.
  bool? _hasFeed;

  // true when the farmer finished the getting started guide, or closed it.
  bool _guideHidden = false;

  @override
  void initState() {
    super.initState();

    final user = FirebaseAuth.instance.currentUser;

    _profile = DashboardProfile(
      name: user?.displayName ?? '',
      email: user?.email ?? '',
      phone: '',
      loaded: false,
    );

    // One language switch for the whole app (also used by the feed module).
    FeedModule.shareLanguage(LocaleController.locale, LocaleController.set);

    _load();
    _loadDashboardRecords();
  }

  // Load animal and vaccination records for the dashboard.
  Future<void> _loadDashboardRecords() async {
    try {
      await AnimalStore.loadAnimals();
    } catch (e) {
      debugPrint('Could not load dashboard animals: $e');
    }

    try {
      await VaccinationStore.loadVaccinations();
    } catch (e) {
      debugPrint('Could not load dashboard vaccinations: $e');
    }
  }

  // Load the farmer's information and farm information from Firestore.
  Future<void> _load() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    // Get the newest account data (for example after an email change).
    try {
      await user.reload();
    } catch (e) {
      debugPrint('Could not refresh the account: $e');
    }

    Map<String, dynamic>? userData;
    Map<String, dynamic>? farmData;
    String? farmId;
    var failed = false;

    try {
      final db = FirebaseFirestore.instance;

      final userDoc = await db.collection('users').doc(user.uid).get();
      userData = userDoc.data();

      // Email changed? Keep the saved copy the same.
      final authEmail = user.email;
      if (authEmail != null &&
          userData != null &&
          userData['email'] != authEmail) {
        try {
          await db.collection('users').doc(user.uid).set({
            'email': authEmail,
          }, SetOptions(merge: true));
        } catch (e) {
          debugPrint('Could not save the new email: $e');
        }
      }

      final farms = await db
          .collection('farms')
          .where('ownerId', isEqualTo: user.uid)
          .limit(1)
          .get();

      if (farms.docs.isNotEmpty) {
        farmData = farms.docs.first.data();
        farmId = farms.docs.first.id;
      }
    } catch (e) {
      failed = true;
      debugPrint('Could not load dashboard profile: $e');
    }

    // Loading failed: keep what we have and show the Retry message.
    if (failed) {
      if (!mounted) return;

      setState(() {
        _loadFailed = true;
      });
      return;
    }

    ImageProvider? photo;

    final base64Photo = farmData?['photoBase64'] as String?;

    if (base64Photo != null && base64Photo.isNotEmpty) {
      try {
        photo = MemoryImage(base64Decode(base64Photo));
      } catch (e) {
        debugPrint('Could not load farm photo: $e');
      }
    }

    if (!mounted) return;

    setState(() {
      _loadFailed = false;
      _farmId = farmId;
      _guideHidden = userData?['gettingStartedDone'] == true;

      // No farm yet, so there cannot be any feed.
      if (farmId == null) _hasFeed = false;

      _profile = DashboardProfile(
        name: (userData?['name'] as String?) ?? user.displayName ?? '',
        email: user.email ?? (userData?['email'] as String?) ?? '',
        phone: (userData?['phone'] as String?) ?? '',
        farmName: farmData?['name'] as String?,
        farmLocation: farmData?['location'] as String?,
        farmType: farmData?['farmType'] as String?,
        farmPhoto: photo,
      );
    });

    if (farmId != null) {
      // Tell the feed module which farm to read.
      FeedModule.init(farmId: farmId);
      _checkFeed();
    }
  }

  // Check if the farmer has added any feed (feedItems is the feed module's data).
  Future<void> _checkFeed() async {
    final farmId = _farmId;

    if (farmId == null) return;

    try {
      final result = await FirebaseFirestore.instance
          .collection('feedItems')
          .where('farmId', isEqualTo: farmId)
          .limit(1)
          .get();

      if (!mounted) return;

      setState(() {
        _hasFeed = result.docs.isNotEmpty;
      });
    } catch (e) {
      debugPrint('Could not check feed: $e');
    }
  }

  // Remember that the guide is finished or closed (saved on the user).
  Future<void> _hideGuide() async {
    if (_guideHidden) return;

    setState(() {
      _guideHidden = true;
    });

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'gettingStartedDone': true,
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Could not save the guide state: $e');
    }
  }

  // Try loading everything again.
  void _retry() {
    _load();
    _loadDashboardRecords();
  }

  // Open the farm profile or farm setup screen.
  Future<void> _openFarm() async {
    final hasFarm = _profile?.hasFarm ?? false;

    await Navigator.pushNamed(
      context,
      hasFarm ? '/farm-profile' : '/farm-setup',
    );

    if (mounted) {
      _load();
    }
  }

  // Open the edit profile screen.
  Future<void> _editProfile() async {
    await Navigator.pushNamed(context, '/edit-profile');

    if (mounted) {
      _load();
    }
  }

  // Ask "Are you sure?" before logging out.
  Future<void> _confirmLogout() async {
    final l = AppLocalizations.of(context)!;

    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l.lgTitle),
          content: Text(l.lgBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l.logout),
            ),
          ],
        );
      },
    );

    if (yes == true) {
      await _logout();
    }
  }

  // Sign out the current user.
  Future<void> _logout() async {
    await FeedModule.stop();
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
  }

  // Open a screen without replacing the dashboard.
  void _openScreen(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  // Switch to the Feed tab.
  void _openFeedTab() {
    setState(() {
      _tab = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final p = _profile;

    return PopScope(
      // On Home the back button closes the app. On the other tabs it goes to Home.
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        setState(() {
          _tab = 0;
        });

        // Back on Home: check again if feed was added.
        _checkFeed();
      },
      child: Scaffold(
        body: IndexedStack(
          index: _tab,
          children: [
            // Tab 0: Home.
            HomeTab(
              profile: p,
              loadFailed: _loadFailed,
              hasFeed: _hasFeed,
              guideHidden: _guideHidden,
              onHideGuide: _hideGuide,
              onRetry: _retry,
              onOpenFarm: _openFarm,
              onOpenFeed: _openFeedTab,

              // Khadija's Reminders screen (low feed and due vaccines).
              onOpenReminders: () {
                _openScreen(const RemindersScreen());
              },

              onAddAnimal: () {
                _openScreen(const AddAnimalScreen());
              },

              // Opens as its own screen, so it keeps the back arrow.
              onOpenAnimals: () {
                _openScreen(const AnimalsScreen());
              },

              onOpenVaccination: () {
                _openScreen(const VaccinationScreen());
              },

              onOpenDueVaccines: () {
                _openScreen(const VaccinesDueScreen());
              },
            ),

            // Tab 1: Animals (Minahal's part). It is a bottom tab: no back arrow.
            const AnimalsScreen(showBack: false),

            // Tab 2: Feed module (Khadija's part).
            const FeedModule(),

            // Tab 3: Profile.
            ProfileTab(
              profile: p,
              onOpenFarm: _openFarm,
              onEditProfile: _editProfile,
              onLogout: _confirmLogout,
            ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (index) {
            setState(() {
              _tab = index;
            });

            // Coming back to Home: check again if feed was added.
            if (index == 0) _checkFeed();
          },
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: l.home,
            ),
            NavigationDestination(
              icon: const Icon(Icons.pets_outlined),
              selectedIcon: const Icon(Icons.pets),
              label: l.animals,
            ),
            NavigationDestination(
              icon: const Icon(Icons.grass),
              selectedIcon: const Icon(Icons.grass),
              label: l.feed,
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person),
              label: l.profile,
            ),
          ],
        ),
      ),
    );
  }
}
