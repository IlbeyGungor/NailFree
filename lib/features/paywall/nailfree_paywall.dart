import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../app/nailfree_logo.dart';
import '../../app/theme.dart';
import '../../core/iap/storekit_service.dart';
import '../../l10n/app_localizations.dart';

class NailFreeAccessGate extends StatefulWidget {
  const NailFreeAccessGate({
    super.key,
    required this.child,
    required this.onSafety,
    required this.onPrivacy,
    this.onPreview,
    this.planPreview,
    this.onEvent,
    this.onAccessLost,
  });

  final Widget child;
  final VoidCallback onSafety;
  final VoidCallback onPrivacy;
  final VoidCallback? onPreview;
  final Widget? planPreview;
  final void Function(String)? onEvent;
  final VoidCallback? onAccessLost;

  @override
  State<NailFreeAccessGate> createState() => _NailFreeAccessGateState();
}

enum _StoreMessage { unavailable, error, pending, restoredNone }

class _NailFreeAccessGateState extends State<NailFreeAccessGate>
    with WidgetsBindingObserver {
  static const _monthly = String.fromEnvironment(
    'NAILFREE_MONTHLY_PRODUCT_ID',
    defaultValue: kDebugMode ? 'local.nailfree.monthly' : '',
  );
  static const _yearly = String.fromEnvironment(
    'NAILFREE_YEARLY_PRODUCT_ID',
    defaultValue: kDebugMode ? 'local.nailfree.yearly' : '',
  );
  static const _lifetime =
      String.fromEnvironment('NAILFREE_LIFETIME_PRODUCT_ID');
  static const _practiceFirst = bool.fromEnvironment(
    'NAILFREE_PAYWALL_PRACTICE_FIRST',
  );
  static const _candidates = [_monthly, _yearly, _lifetime];

  final _store = StoreKitService();
  late final _configured = _candidates.where((id) => id.isNotEmpty).toSet();
  Timer? _timer;
  bool _checking = true;
  bool _entitled = false;
  bool _busy = false;
  bool _recordedWall = false;
  bool _waitingForPurchase = false;
  int _checkGeneration = 0;
  _StoreMessage? _message;
  List<StoreProductInfo> _products = const [];
  String? _selectedProductId;
  bool get _hasStore => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_hasStore) {
      _store.observeEntitlementChanges(() => unawaited(_refresh()));
      _timer = Timer.periodic(const Duration(minutes: 1), (_) {
        if (_entitled &&
            WidgetsBinding.instance.lifecycleState ==
                AppLifecycleState.resumed) {
          unawaited(_refresh());
        }
      });
    }
    unawaited(_prepare());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_hasStore) _store.observeEntitlementChanges(null);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _hasStore) {
      unawaited(_refresh());
    }
  }

  Future<void> _refresh() async {
    final generation = ++_checkGeneration;
    try {
      final ids = _hasStore && _configured.isNotEmpty
          ? await _store.getActiveEntitlements()
          : const <String>[];
      if (!mounted || generation != _checkGeneration) return;
      final hadAccess = _entitled;
      setState(() {
        _entitled = ids.any(_configured.contains);
        _checking = false;
      });
      _accessChanged(hadAccess);
    } on PlatformException {
      _verificationFailed(generation);
    } on MissingPluginException {
      _verificationFailed(generation);
    }
  }

  void _verificationFailed(int generation) {
    if (!mounted || generation != _checkGeneration) return;
    final hadAccess = _entitled;
    setState(() {
      _entitled = false;
      _checking = false;
      _message = _StoreMessage.unavailable;
    });
    _accessChanged(hadAccess);
  }

  void _accessChanged(bool hadAccess) {
    if (_entitled) {
      if (_waitingForPurchase) {
        _waitingForPurchase = false;
        widget.onEvent?.call('purchase_completed');
      }
      return;
    }
    if (!_recordedWall) {
      _recordedWall = true;
      widget.onEvent?.call('paywall_viewed');
    }
    if (hadAccess) {
      widget.onAccessLost?.call();
      unawaited(_prepare());
    }
  }

  bool _correctProduct(StoreProductInfo product) {
    if (product.id.isEmpty || product.displayPrice.isEmpty) return false;
    if (product.id == _lifetime) return product.productType == 'nonConsumable';
    return product.productType == 'subscription' &&
        product.periodValue == 1 &&
        ((product.id == _monthly && product.periodUnit == 'month') ||
            (product.id == _yearly && product.periodUnit == 'year'));
  }

  Future<void> _prepare() async {
    await _refresh();
    if (!mounted || _entitled) return;
    await _perform(() async {
      final products = await _loadProducts();
      if (!mounted) return;
      final eligible = products.where(_correctProduct).toList()
        ..sort((a, b) =>
            _candidates.indexOf(a.id).compareTo(_candidates.indexOf(b.id)));
      if (kDebugMode && _hasStore) {
        final received = products.map(
          (product) => '${product.id} (${product.productType}, '
              '${product.periodValue} ${product.periodUnit})',
        );
        debugPrint('[NailFree StoreKit] Requested: $_configured. '
            'StoreKit returned: ${received.toList()}. '
            'Accepted: ${eligible.map((product) => product.id).toList()}.');
      }
      setState(() {
        _products = eligible;
        _message = eligible.isEmpty ? _StoreMessage.unavailable : null;
      });
    });
  }

  Future<List<StoreProductInfo>> _loadProducts() async {
    if (!_hasStore || _configured.isEmpty) return const [];
    try {
      return await _store.fetchProducts(_configured.toList());
    } on PlatformException catch (error) {
      if (kDebugMode) {
        debugPrint('[NailFree StoreKit] Fetch failed: ${error.code} '
            '${error.message}');
      }
      rethrow;
    } on MissingPluginException {
      if (kDebugMode) {
        debugPrint('[NailFree StoreKit] Native channel unavailable.');
      }
      rethrow;
    }
  }

  Future<void> _perform(Future<void> Function() action) async {
    if (_busy || !mounted) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await action();
    } on PlatformException {
      _show(_StoreMessage.error);
    } on MissingPluginException {
      _show(_StoreMessage.unavailable);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _show(_StoreMessage message) {
    if (mounted) setState(() => _message = message);
  }

  Future<void> _purchase(StoreProductInfo product) => _perform(() async {
        widget.onEvent?.call('purchase_started');
        switch (await _store.purchase(product.id)) {
          case StorePurchaseStatus.purchased:
            _waitingForPurchase = true;
            await _refresh();
            if (!_entitled) _show(_StoreMessage.pending);
          case StorePurchaseStatus.pending:
            _waitingForPurchase = true;
            _show(_StoreMessage.pending);
          case StorePurchaseStatus.cancelled:
            break;
          case StorePurchaseStatus.failed:
          case StorePurchaseStatus.unverified:
            _show(_StoreMessage.error);
        }
      });

  Future<void> _restore() => _perform(() async {
        await _store.restorePurchases();
        await _refresh();
        if (!_entitled && _message == null) _show(_StoreMessage.restoredNone);
      });

  @override
  Widget build(BuildContext context) {
    if (_entitled) return widget.child;
    final l10n = AppLocalizations.of(context);
    final theme = CupertinoTheme.of(context);
    final message = switch (_message) {
      _StoreMessage.unavailable => l10n.paywallUnavailable,
      _StoreMessage.error => l10n.paywallError,
      _StoreMessage.pending => l10n.paywallPending,
      _StoreMessage.restoredNone => l10n.paywallRestoredNone,
      null => null,
    };
    final canRetry = _hasStore &&
        _configured.isNotEmpty &&
        _products.isEmpty &&
        !_checking &&
        !_busy &&
        (_message == _StoreMessage.unavailable ||
            _message == _StoreMessage.error);
    final selected = _products
            .where((product) => product.id == _selectedProductId)
            .firstOrNull ??
        _products.firstOrNull;
    String priceLabel(StoreProductInfo product) => switch (product.periodUnit) {
          'month' => l10n.paywallMonthly(product.displayPrice),
          'year' => l10n.paywallYearly(product.displayPrice),
          _ => l10n.paywallLifetime(product.displayPrice),
        };
    final surface =
        CupertinoDynamicColor.resolve(AppTheme.glassSurface, context);
    final border = CupertinoDynamicColor.resolve(AppTheme.glassBorder, context);
    final secondary = CupertinoDynamicColor.resolve(
      CupertinoColors.secondaryLabel,
      context,
    );
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        leading: NailFreeLogo.wordmark(),
      ),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
              children: [
                const Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: NailFreeLogo.mark(height: 48),
                ),
                const SizedBox(height: 18),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.paywallTitle,
                    style: theme.textTheme.navLargeTitleTextStyle.copyWith(
                      fontSize: 32,
                      height: 1.12,
                      letterSpacing: -0.6,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _practiceFirst
                      ? l10n.paywallPracticeFirst
                      : l10n.paywallBenefits,
                  style: TextStyle(color: secondary, fontSize: 16, height: 1.4),
                ),
                const SizedBox(height: 22),
                for (final product in _products)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Semantics(
                      selected: product.id == selected?.id,
                      inMutuallyExclusiveGroup: true,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: product.id == selected?.id ? surface : null,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: product.id == selected?.id
                                ? theme.primaryColor
                                : border,
                            width: product.id == selected?.id ? 1.5 : 1,
                          ),
                        ),
                        child: CupertinoButton(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 13,
                          ),
                          onPressed: _busy
                              ? null
                              : () {
                                  setState(
                                      () => _selectedProductId = product.id);
                                },
                          child: Row(
                            children: [
                              Icon(
                                product.id == selected?.id
                                    ? CupertinoIcons.check_mark_circled_solid
                                    : CupertinoIcons.circle,
                                size: 23,
                                color: product.id == selected?.id
                                    ? theme.primaryColor
                                    : secondary,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      switch (product.periodUnit) {
                                        'month' => l10n.paywallMonthlyPlan,
                                        'year' => l10n.paywallYearlyPlan,
                                        _ => l10n.paywallLifetimePlan,
                                      },
                                      style: theme.textTheme.textStyle.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      priceLabel(product),
                                      style: TextStyle(
                                          color: secondary, fontSize: 14),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                if (selected != null) ...[
                  const SizedBox(height: 6),
                  CupertinoButton.filled(
                    borderRadius: BorderRadius.circular(16),
                    onPressed:
                        _busy || _checking ? null : () => _purchase(selected),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.paywallContinue,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          priceLabel(selected),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (selected.periodUnit != null)
                    Text(
                      l10n.paywallBilling,
                      style: TextStyle(
                          color: secondary, fontSize: 13, height: 1.4),
                    ),
                ],
                if (_busy || _checking)
                  const Padding(
                    padding: EdgeInsets.all(14),
                    child: CupertinoActivityIndicator(),
                  ),
                if (message != null)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: CupertinoDynamicColor.resolve(
                        CupertinoColors.secondarySystemGroupedBackground,
                        context,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(liveRegion: true, child: Text(message)),
                          if (canRetry)
                            CupertinoButton(
                              padding: EdgeInsets.zero,
                              onPressed: _prepare,
                              child: Text(l10n.paywallRetry),
                            ),
                        ],
                      ),
                    ),
                  ),
                if (widget.planPreview != null || widget.onPreview != null) ...[
                  const SizedBox(height: 20),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (widget.planPreview case final preview?) preview,
                          if (widget.onPreview case final onPreview?)
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: CupertinoButton(
                                padding: EdgeInsets.zero,
                                onPressed: onPreview,
                                child: Text(l10n.previewPlan),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                if (_hasStore) ...[
                  CupertinoListSection.insetGrouped(
                    margin: EdgeInsets.zero,
                    backgroundColor: CupertinoColors.transparent,
                    children: [
                      CupertinoListTile(
                        title: Text(l10n.restorePurchases),
                        trailing: const CupertinoListTileChevron(),
                        onTap: _busy ? null : _restore,
                      ),
                      CupertinoListTile(
                        title: Text(l10n.paywallManage),
                        trailing: const CupertinoListTileChevron(),
                        onTap: _busy
                            ? null
                            : () => _perform(_store.manageSubscriptions),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                CupertinoListSection.insetGrouped(
                  margin: EdgeInsets.zero,
                  backgroundColor: CupertinoColors.transparent,
                  children: [
                    if (_hasStore)
                      CupertinoListTile(
                        title: Text(l10n.paywallTerms),
                        trailing: const CupertinoListTileChevron(),
                        onTap: _busy
                            ? null
                            : () => _perform(_store.openStandardTerms),
                      ),
                    CupertinoListTile(
                      title: Text(l10n.paywallPrivacy),
                      trailing: const CupertinoListTileChevron(),
                      onTap: widget.onPrivacy,
                    ),
                    CupertinoListTile(
                      title: Text(l10n.paywallSafety),
                      trailing: const CupertinoListTileChevron(),
                      onTap: widget.onSafety,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
