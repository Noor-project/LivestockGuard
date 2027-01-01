import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import 'add_animal_screen.dart';
import 'animal_store.dart';
import 'animal_details_screen.dart';

class AnimalsScreen extends StatefulWidget {
  const AnimalsScreen({super.key, this.onBackToHome, this.showBack = true});

  final VoidCallback? onBackToHome;
  final bool showBack;

  @override
  State<AnimalsScreen> createState() => _AnimalsScreenState();
}

class _AnimalsScreenState extends State<AnimalsScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedSpecies = 'All';

  List<AnimalRecord> get _animals => AnimalStore.animals.value;

  static const List<Map<String, String>> _categories = [
    {'species': 'Cattle', 'image': 'assets/images/cattle.png'},
    {'species': 'Buffalo', 'image': 'assets/images/buffalo.png'},
    {'species': 'Goat', 'image': 'assets/images/goat.png'},
  ];

  @override
  void initState() {
    super.initState();
    AnimalStore.animals.addListener(_onAnimalsChanged);
  }

  void _onAnimalsChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    AnimalStore.animals.removeListener(_onAnimalsChanged);
    _searchController.dispose();
    super.dispose();
  }

  int _countFor(String species) {
    return _animals.where((animal) => animal.species == species).length;
  }

  List<AnimalRecord> get _filteredAnimals {
    final query = _searchController.text.trim().toLowerCase();

    if (query.isNotEmpty) {
      return _animals.where((animal) {
        final matchesName = animal.name.toLowerCase().contains(query);
        final matchesTag = animal.tag.toLowerCase().contains(query);

        return matchesName || matchesTag;
      }).toList();
    }

    return _animals.where((animal) {
      return _selectedSpecies == 'All' || animal.species == _selectedSpecies;
    }).toList();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openAddAnimal() async {
    await Navigator.push<AnimalRecord>(
      context,
      MaterialPageRoute<AnimalRecord>(builder: (_) => const AddAnimalScreen()),
    );
  }

  Future<void> _openAnimalDetails(AnimalRecord animal) async {
    final l = AppLocalizations.of(context)!;

    final deleted = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => AnimalDetailsScreen(animal: animal),
      ),
    );

    if (!mounted) return;

    if (deleted == true) {
      _showMessage(l.animalDeleted);
    }
  }

  void _goBack() {
    if (widget.onBackToHome != null) {
      widget.onBackToHome!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      _showMessage(AppLocalizations.of(context)!.myAnimals);
    }
  }

  String _categoryName(String species, AppLocalizations l) {
    switch (species) {
      case 'Cattle':
        return l.cattle;
      case 'Buffalo':
        return l.buffaloes;
      case 'Goat':
        return l.goats;
      default:
        return species;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final animals = _filteredAnimals;
    final colors = Theme.of(context).colorScheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.primary,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        floatingActionButton: FloatingActionButton(
          onPressed: _openAddAnimal,
          tooltip: l.addAnimal,
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          child: const Icon(Icons.add_rounded, size: 28),
        ),
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: false,
                floating: false,
                snap: false,
                automaticallyImplyLeading: false,
                toolbarHeight: 84,
                backgroundColor: AppColors.primary,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                titleSpacing: 0,
                title: Padding(
                  // Keep the title aligned when the back arrow is hidden.
                  padding: EdgeInsets.only(
                    left: widget.showBack ? 0 : 18,
                    right: 18,
                  ),
                  child: Row(
                    children: [
                      if (widget.showBack) ...[
                        _HeaderButton(
                          icon: Icons.arrow_back_rounded,
                          onTap: _goBack,
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              // Capitalize "Animals" in the header.
                              l.myAnimals,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 23,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              l.manageLivestock,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _animals.length == 1
                            ? l.animalOnFarm(_animals.length)
                            : l.animalsOnFarm(_animals.length),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: _categories.map((category) {
                          final species = category['species']!;
                          final selected = _selectedSpecies == species;

                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(
                                right: 8,
                                bottom: 10,
                              ),
                              child: _AnimalCategoryCard(
                                name: _categoryName(species, l),
                                imagePath: category['image']!,
                                count: _countFor(species),
                                selected: selected,
                                onTap: () {
                                  setState(() {
                                    _selectedSpecies = selected
                                        ? 'All'
                                        : species;
                                  });
                                },
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 8),

                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                hintText: l.searchNameOrTag,
                                hintStyle: TextStyle(
                                  fontSize: 13,
                                  color: colors.onSurfaceVariant,
                                ),
                                prefixIcon: Icon(
                                  Icons.search_rounded,
                                  color: colors.onSurfaceVariant,
                                  size: 23,
                                ),
                                filled: true,
                                fillColor: colors.surface,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: colors.outlineVariant,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: colors.outlineVariant,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(
                                    color: AppColors.primary,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 9),
                          PopupMenuButton<String>(
                            initialValue: _selectedSpecies,
                            onSelected: (value) {
                              setState(() {
                                _selectedSpecies = value;
                              });
                            },
                            color: colors.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'All',
                                child: Text(l.allCategories),
                              ),
                              PopupMenuItem(
                                value: 'Cattle',
                                child: Text(l.cattle),
                              ),
                              PopupMenuItem(
                                value: 'Buffalo',
                                child: Text(l.buffaloes),
                              ),
                              PopupMenuItem(
                                value: 'Goat',
                                child: Text(l.goats),
                              ),
                            ],
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 15,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.filter_list_rounded,
                                    color: colors.onSurface,
                                    size: 19,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    _selectedSpecies == 'All'
                                        ? l.allAnimals
                                        : _categoryName(_selectedSpecies, l),
                                    style: TextStyle(
                                      color: colors.onSurface,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: colors.onSurface,
                                    size: 18,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),

                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _selectedSpecies == 'All'
                                  ? l.yourAnimals
                                  : _categoryName(_selectedSpecies, l),
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w900,
                                color: colors.onSurface,
                              ),
                            ),
                          ),
                          Text(
                            '${animals.length} ${l.found}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                    ],
                  ),
                ),
              ),

              if (animals.isEmpty)
                SliverToBoxAdapter(
                  child: _EmptyAnimals(
                    hasSearch:
                        _searchController.text.trim().isNotEmpty ||
                        _selectedSpecies != 'All',
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final animal = animals[index];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _AnimalListItem(
                          animal: animal,
                          onTap: () => _openAnimalDetails(animal),
                        ),
                      );
                    }, childCount: animals.length),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        hoverColor: Colors.white.withValues(alpha: 0.12),
        splashColor: Colors.white.withValues(alpha: 0.16),
        highlightColor: Colors.white.withValues(alpha: 0.08),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, color: Colors.white, size: 26),
        ),
      ),
    );
  }
}

class _AnimalCategoryCard extends StatelessWidget {
  const _AnimalCategoryCard({
    required this.name,
    required this.imagePath,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final String imagePath;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.13),
            blurRadius: 9,
            spreadRadius: 0,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashColor: AppColors.primary.withValues(alpha: 0.07),
          highlightColor: AppColors.primary.withValues(alpha: 0.04),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? AppColors.primary : colors.outlineVariant,
                width: selected ? 1.2 : 0.8,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 7, 4, 0),
                  child: SizedBox(
                    height: 62,
                    width: double.infinity,
                    child: Image.asset(
                      imagePath,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        debugPrint(
                          'Animal category image failed: '
                          '$imagePath — $error',
                        );

                        return Icon(
                          Icons.pets_rounded,
                          size: 34,
                          color: colors.onSurfaceVariant,
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: colors.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 5),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 3,
                  width: selected ? 42 : 18,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primary
                        : AppColors.primary.withValues(alpha: 0.10),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyAnimals extends StatelessWidget {
  const _EmptyAnimals({required this.hasSearch});

  final bool hasSearch;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
      child: Column(
        children: [
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 190,
            child: Image.asset(
              'assets/images/empty_farm.png',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                debugPrint('EMPTY FARM IMAGE ERROR: $error');

                return Center(
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.pets_rounded,
                      size: 65,
                      color: colors.onSurface,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          Text(
            hasSearch ? l.noAnimalsFound : l.noAnimalsYet,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            hasSearch ? l.tryAnotherSearch : l.addFirstAnimalDescription,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              fontWeight: FontWeight.w500,
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimalListItem extends StatelessWidget {
  const _AnimalListItem({required this.animal, required this.onTap});

  final AnimalRecord animal;
  final VoidCallback onTap;

  String _localizedSpecies(AppLocalizations l, String species) {
    switch (species) {
      case 'Cattle':
        return l.cattle;
      case 'Buffalo':
        return l.buffaloes;
      case 'Goat':
        return l.goats;
      default:
        return species;
    }
  }

  String _localizedSex(AppLocalizations l, String sex) {
    switch (sex.toLowerCase()) {
      case 'male':
        return l.male;
      case 'female':
        return l.female;
      default:
        return sex;
    }
  }

  Widget _photoPlaceholder(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      color: colors.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        Icons.photo_camera_outlined,
        size: 28,
        color: colors.onSurfaceVariant,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 78,
                  height: 78,
                  child: animal.imageBytes != null
                      ? Image.memory(
                          animal.imageBytes!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _photoPlaceholder(context);
                          },
                        )
                      : (animal.imageUrl != null &&
                            animal.imageUrl!.trim().isNotEmpty)
                      ? Image.network(
                          animal.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _photoPlaceholder(context);
                          },
                        )
                      : _photoPlaceholder(context),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      animal.name,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      l.tagWithNumber(animal.tag),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${_localizedSpecies(l, animal.species)} · '
                      '${_localizedSex(l, animal.sex)}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: colors.onSurfaceVariant,
                size: 26,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
