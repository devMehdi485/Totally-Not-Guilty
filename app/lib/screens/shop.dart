import 'dart:async';

import 'package:material_ui/material_ui.dart' hide Ink;

import '../core/app.dart';
import '../core/audio.dart';
import '../core/models.dart';
import '../core/payments.dart';
import '../ui/bits.dart';
import '../ui/clock.dart';
import '../ui/kit.dart';
import 'settings.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});
  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  double _burst = -10;

  @override
  void initState() {
    super.initState();
    unawaited(payments.start());
    payments.delivered.addListener(_party);
  }

  @override
  void dispose() {
    payments.delivered.removeListener(_party);
    super.dispose();
  }

  void _party() {
    if (!mounted || payments.delivered.value == null) return;
    audio.play('unlock');
    app.buzz(2);
    setState(() => _burst = Clock.now);
    toast(context, tr('Débloqué ! Les suspects tremblent déjà.', 'Unlocked! The suspects are already shaking.'), color: Pal.mint, fg: Pal.ink);
    payments.delivered.value = null;
  }

  Future<void> _buy(Product p) async {
    if (payments.needsAccount) {
      final ok = await showSheet<bool>(context, (context) => AccountForm(reason: tr('Un compte garde tes achats, ici et sur ton téléphone.', 'An account keeps your purchases, here and on your phone.')));
      if (ok != true || !mounted) return;
    }
    await payments.buy(p);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([app, payments]),
    builder: (context, _) {
      final products = app.catalog!.products;
      final wide = isWide(context);
      final hero = products.first;
      final rest = products.skip(1).toList();
      return GamePage(
        title: tr('Boutique', 'Shop'),
        color: const Color(0xFFFF8A1F),
        maxWidth: 1240,
        child: Stack(
          children: [
            LayoutBuilder(
              builder: (context, box) {
                final cols = box.maxWidth > 760 ? 2 : 1;
                final w = (box.maxWidth - 32 - (cols - 1) * 16) / cols;
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (payments.error != null) Padding(padding: const EdgeInsets.only(bottom: 14), child: InkBox(color: Pal.tomato, child: Text(payments.error!, style: T.body(16, weight: 700)))),
                      PopIn(child: _ProductCard(hero, hero: true, wide: wide, onBuy: () => _buy(hero))),
                      const SizedBox(height: 16),
                      Wrap(spacing: 16, runSpacing: 16, children: [for (final (i, p) in rest.indexed) SizedBox(width: w, child: PopIn(delay: 80 + i * 70, child: _ProductCard(p, wide: wide, onBuy: () => _buy(p))))]),
                      const SizedBox(height: 20),
                      Center(
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          alignment: WrapAlignment.center,
                          children: [
                            InkButton(
                              tr('Retrouver mes achats', 'Restore purchases'),
                              size: BtnSize.small,
                              icon: Glyph.refresh,
                              color: Pal.paper,
                              onTap: () async {
                                await payments.restore().catchError((_) {});
                                if (context.mounted) toast(context, tr('Achats à jour.', 'Purchases are up to date.'));
                              },
                            ),
                            if (app.me?.email == null)
                              InkButton(tr('J’ai déjà un compte', 'I have an account'), size: BtnSize.small, icon: Glyph.person, color: Pal.paper, onTap: () => showSheet<bool>(context, (context) => const AccountForm(login: true))),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        tr('Achat unique, pas d’abonnement, pas de pub. Tu gardes tout sur le web et sur Android avec le même compte.', 'One-time purchase, no subscription, no ads. Keep everything on web and Android with the same account.'),
                        textAlign: TextAlign.center,
                        style: T.body(15, weight: 600),
                      ),
                    ],
                  ),
                );
              },
            ),
            Positioned.fill(child: Burst(since: _burst)),
          ],
        ),
      );
    },
  );
}

class _ProductCard extends StatelessWidget {
  const _ProductCard(this.p, {this.hero = false, required this.wide, required this.onBuy});
  final Product p;
  final bool hero, wide;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final owned = app.owns(p);
    final caseIds = [for (final g in p.grants) if (g.startsWith('case_')) g.substring(5)];
    final art = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: hero && wide ? 2.6 : 2.1,
        child: caseIds.isEmpty
            ? const LineupWall(
                color: Pal.gum,
                step: 40,
                numbers: false,
                child: Row(
                  children: [
                    Expanded(child: SuspectView('kipik', live: false, mood: Mood.panic, stress: .8)),
                    Expanded(child: SuspectView('turbo', live: false, mood: Mood.angry)),
                    Expanded(child: SuspectView('solange', live: false, mood: Mood.smug)),
                  ],
                ),
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final id in caseIds)
                    Expanded(
                      child: FittedBox(fit: BoxFit.cover, clipBehavior: Clip.hardEdge, child: SizedBox(width: 640, height: 400, child: SceneView(id, live: hero))),
                    ),
                ],
              ),
      ),
    );
    final busy = payments.busy == p.sku;
    final button = owned
        ? Tag(tr('C’est à toi', 'It’s yours'), icon: Glyph.check, color: Pal.mint, fg: Pal.ink, size: 18)
        : InkButton(
            // En direct, les prix restent hors champ.
            app.streamer ? tr('Débloquer', 'Unlock') : payments.price(p),
            icon: Glyph.lock,
            color: Pal.mustard,
            busy: busy,
            onTap: payments.available && payments.busy == null ? onBuy : null,
          );
    return InkBox(
      radius: 24,
      stroke: hero ? 5 : 4,
      lift: 7,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          art,
          const SizedBox(height: 12),
          if (hero) Padding(padding: const EdgeInsets.only(bottom: 6), child: Tag(tr('LE MEILLEUR PLAN', 'BEST DEAL'), color: Pal.tomato, fg: Pal.ink)),
          Text(p.name, style: T.shout(hero ? 30 : 23)),
          const SizedBox(height: 4),
          Text(p.text, style: T.body(16)),
          const SizedBox(height: 14),
          Align(alignment: Alignment.centerRight, child: button),
        ],
      ),
    );
  }
}
