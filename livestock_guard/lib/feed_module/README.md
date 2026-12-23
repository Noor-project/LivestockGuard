# Feed module (Khadija)

Feed stock, low feed alerts, animals' daily need, purchases and cost. Everything of this part is in this folder,
in `assets/feed` and in `test/feed_module`. Teammates only need this one import:

    import 'feed_module/feed_module.dart';

| Name | Use |
|---|---|
| `await FeedModule.init()` | in `main()`, after `Firebase.initializeApp` |
| `await FeedModule.init(farmId: id)` | after login |
| `const FeedModule()` | the page of the Schedule tab |
| `openFeed(context)` / `openFeed(context, tab: 2)` | opens Feed / Stock as its own page |
| `const LowFeedNumber(style: ...)` | live number for the "Low feed" card |
| `const FeedAttention()` | low feed rows for "Needs attention today" |

Firestore collections: `feedItems`, `feedPurchases`, `feedUsage`, `feedHerd`. No other collection is read or written.
Settings on the device: `feed_lang`, `feed_mann`. Android channels: `livestockguard/alarms`, `livestockguard/device`.
Photo licences: PHOTO_CREDITS.md (please keep it).
