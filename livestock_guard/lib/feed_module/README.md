# Feed module (Khadija)

Feed stock, daily need, purchases, and the reminders for low feed and due vaccines. Everything of this part is in
this folder, in `assets/feed` and in `test/feed_module`. Teammates only need this one import:

    import 'feed_module/feed_module.dart';

| Name | Use |
|---|---|
| `await FeedModule.init(farmId: id)` | after login |
| `await FeedModule.stop()` | before logout |
| `FeedModule.shareLanguage(LocaleController.locale)` | the feed follows the language of the app |
| `const FeedModule()` | the page of the Feed tab |
| `openFeed(context, tab: 2)` | opens Stock as its own page |
| `const RemindersScreen()` | the page behind the Reminders tile |
| `const FeedAttention()` | rows for "Needs attention today" |
| `AlertCounts(builder: ...)` | numbers for the cards |

## One list of animals
The farmer adds animals on the Animals page only. The feed reads the collection `animals` live and works out the kind from
species, sex, breed and date of birth (`farm_animals.dart`). The Herd tab asks one thing more: how many give milk, and how much.

| Collection | This module |
|---|---|
| `animals`, `vaccinations` | reads only |
| `feedItems`, `feedPurchases`, `feedUsage`, `feedHerd` (milk), `reminders` | reads and writes, every record has `farmId` |

Colours come from the theme of the app (`context.colors` in `core/app_colors.dart`), so dark mode works everywhere.
Photo licences: PHOTO_CREDITS.md (please keep it).
