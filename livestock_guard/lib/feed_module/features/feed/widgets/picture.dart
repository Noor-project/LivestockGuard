import 'package:flutter/material.dart';
import '../../../core/ui.dart';
import '../feed_constants.dart';
import '../animal_kinds.dart';

/// Photo of a feed or an animal; an icon for the farmer's own feed.
class Picture extends StatelessWidget {
  final String kind;
  final double size;

  /// Address of the farmer's own photo of the animal. While it loads, without
  /// internet, or when there is none, the ready-made picture is shown.
  final String photo;
  const Picture(this.kind, {super.key, this.size = 56, this.photo = ''});

  @override
  Widget build(BuildContext context) {
    final known = feedKindOf(kind) != null || kAnimalKinds.any((a) => a.key == kind);
    if (!known) return SoftIcon(Icons.inventory_2_outlined, size: size);
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.16),
        child: photo.isEmpty
            ? _ready()
            : Image.network(photo,
                width: size,
                height: size,
                fit: BoxFit.cover,
                cacheWidth: (size * 4).round(), // small, so a big photo opens fast
                loadingBuilder: (context, child, progress) => progress == null ? child : _ready(),
                errorBuilder: (context, error, stack) => _ready()),
      ),
    );
  }

  Widget _ready() => Image.asset('assets/feed/$kind.jpg',
      width: size,
      height: size,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.medium,
      errorBuilder: (context, error, stack) => SoftIcon(Icons.image_outlined, size: size));
}
