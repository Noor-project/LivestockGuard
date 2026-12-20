import 'app_localizations.dart';

// The code is saved in Firestore; the name shown is translated
const farmTypeCodes = ['dairy', 'beef', 'poultry', 'mixed', 'other'];

String? farmTypeLabel(AppLocalizations l, String? code) {
  switch (code) {
    case 'dairy':
      return l.farmTypeDairy;
    case 'beef':
      return l.farmTypeBeef;
    case 'poultry':
      return l.farmTypePoultry;
    case 'mixed':
      return l.farmTypeMixed;
    case 'other':
      return l.farmTypeOther;
    default:
      return null;
  }
}
