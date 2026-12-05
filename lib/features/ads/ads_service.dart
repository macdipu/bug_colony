/// Where a rewarded ad can be offered. Every placement only makes a level
/// easier; none is needed to progress (CLAUDE.md §5).
enum AdPlacement {
  /// Once per level: extra food (SimConfig.supplyFood).
  supplyDrop,
}

/// Rewarded ads behind an interface (CLAUDE.md §3). Placements hide while
/// [available] is false, so a build without an ad network, or offline,
/// plays exactly the same minus the optional bonus.
abstract class AdsService {
  bool get available;

  /// Shows a rewarded ad. Completes with true only when the network's
  /// reward callback fired; closing early, errors and no fill give false.
  Future<bool> showRewarded(AdPlacement placement);
}

/// Default until an ad SDK is chosen (owner decision, see
/// progress/MEMORY.md): never offers ads.
class NoAdsService implements AdsService {
  const NoAdsService();

  @override
  bool get available => false;

  @override
  Future<bool> showRewarded(AdPlacement placement) async => false;
}

/// Test double: records requests and answers with [rewardNext].
class FakeAdsService implements AdsService {
  FakeAdsService({this.available = true, this.rewardNext = true});

  @override
  bool available;

  /// What the next [showRewarded] completes with.
  bool rewardNext;

  final List<AdPlacement> shown = [];

  @override
  Future<bool> showRewarded(AdPlacement placement) async {
    shown.add(placement);
    return rewardNext;
  }
}
