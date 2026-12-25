import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:url_launcher/url_launcher.dart';

import 'api.dart';
import 'app.dart';
import 'models.dart';

final payments = Payments();

/// Achats : Google Play sur Android, page de paiement Stripe sur le web.
/// Dans les deux cas, c'est le serveur qui vérifie et débloque.
class Payments extends ChangeNotifier {
  final _prices = <String, ProductDetails>{};
  StreamSubscription<List<PurchaseDetails>>? _sub;
  String? busy;
  String? error;

  /// Dernier achat livré, pour fêter ça à l'écran.
  final delivered = ValueNotifier<String?>(null);

  bool get _android => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> start() async {
    if (!_android || _sub != null) return;
    final store = InAppPurchase.instance;
    _sub = store.purchaseStream.listen(_onPurchases, onError: (_) => _fail('store'));
    try {
      if (!await store.isAvailable()) return;
      final res = await store.queryProductDetails({for (final p in app.catalog!.products) p.sku});
      for (final d in res.productDetails) {
        _prices[d.id] = d;
      }
      notifyListeners();
    } catch (_) {
      // Pas de Play Store sur cet appareil.
    }
  }

  String price(Product p) {
    final d = _prices[p.sku];
    if (d != null) return d.price;
    final v = p.cents / 100;
    return app.french ? '${v.toStringAsFixed(2).replaceAll('.', ',')} €' : '€${v.toStringAsFixed(2)}';
  }

  /// Le web exige un compte : sans lui, un achat serait perdu en changeant de navigateur.
  bool get needsAccount => !_android && !(app.catalog?.testPay ?? false) && app.me?.email == null;

  bool get available => _android ? _prices.isNotEmpty || (app.catalog?.testPay ?? false) : (app.catalog?.stripe ?? false) || (app.catalog?.testPay ?? false);

  Future<void> buy(Product p) async {
    if (busy != null) return;
    busy = p.sku;
    error = null;
    notifyListeners();
    try {
      final d = _prices[p.sku];
      if (d != null) {
        await InAppPurchase.instance.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: d, applicationUserName: app.me?.id));
        return;
      }
      if (!_android && app.catalog!.stripe) {
        final j = await app.api.post('/api/pay/stripe', {'sku': p.sku, 'lang': app.lang});
        await launchUrl(Uri.parse(j['url'] as String), webOnlyWindowName: '_self');
        busy = null;
      } else if (app.catalog!.testPay) {
        app.setMe(await app.api.post('/api/pay/test', {'sku': p.sku}));
        busy = null;
        delivered.value = p.sku;
      } else {
        throw ApiError('payments_unavailable');
      }
    } catch (e) {
      _fail(e is ApiError ? e.code : 'store');
    }
    notifyListeners();
  }

  void _fail(String code) {
    busy = null;
    error = code == 'account_required' ? errorText(ApiError(code)) : tr('Le paiement n’a pas abouti. Rien n’a été débité.', 'The payment didn’t go through. You weren’t charged.');
    notifyListeners();
  }

  Future<void> _onPurchases(List<PurchaseDetails> list) async {
    for (final p in list) {
      switch (p.status) {
        case PurchaseStatus.purchased || PurchaseStatus.restored:
          try {
            app.setMe(await app.api.post('/api/pay/google', {'sku': p.productID, 'token': p.verificationData.serverVerificationData}));
            if (p.pendingCompletePurchase) await InAppPurchase.instance.completePurchase(p);
            delivered.value = p.productID;
            busy = null;
          } on ApiError catch (_) {
            // Non confirmé : Google Play représentera l'achat au prochain lancement.
            error = tr('Achat bien reçu par Google Play. Il se débloquera dès que le serveur répond.', 'Google Play has your purchase. It will unlock as soon as the server answers.');
            busy = null;
          }
        case PurchaseStatus.error:
          _fail('store');
        case PurchaseStatus.canceled:
          busy = null;
        case PurchaseStatus.pending:
          break;
      }
    }
    notifyListeners();
  }

  /// Retrouve les achats : Google Play sur Android, compte partout.
  Future<void> restore() async {
    if (_android) {
      try {
        await InAppPurchase.instance.restorePurchases(applicationUserName: app.me?.id);
      } catch (_) {
        // Le compte prend le relais.
      }
    }
    await app.refreshMe();
  }

  /// Retour de la page de paiement : le déblocage arrive par le serveur, parfois avec quelques secondes de retard.
  Future<bool> settle() async {
    final before = app.me?.grants.length ?? 0;
    for (var i = 0; i < 8; i++) {
      await app.refreshMe().catchError((_) {});
      if ((app.me?.grants.length ?? 0) > before) return true;
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    return false;
  }
}
