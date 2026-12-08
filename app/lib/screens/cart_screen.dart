import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../cart.dart';
import '../controllers/cart_controller.dart';
import '../controllers/loader.dart';
import '../format.dart';
import '../i18n/i18n.dart';
import '../links.dart';
import '../models/spot.dart';
import '../models/wellness.dart';
import '../theme.dart';
import '../widgets/language_menu.dart';
import '../widgets/net_image.dart';
import '../widgets/state_views.dart';

/// 장바구니 (웹 /cart): 담아 둔 제품을 수량과 함께 모아 보여 줍니다. 결제는 없고, 담은 것은 이 기기에만 있습니다.
/// 담은 제품의 이름 · 가격은 서버에서 제품 목록을 받아 맞춰 봅니다. (담은 것이 있을 때만 불러옵니다)
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CartScreen()));

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late final _products = Loader<PageList<WellnessProduct>>(() => AppScope.of(context).api.listProducts(limit: 50)); // 담은 제품을 id 로 찾으려고 최대치를 한 번에
  bool _asked = false;

  @override
  void dispose() {
    _products.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final cart = AppScope.of(context).shell.cart;
    return Scaffold(
      appBar: AppBar(title: Text(s.t('cart.title')), actions: const [LanguageMenu(), SizedBox(width: 8)]),
      body: ListenableBuilder(
        listenable: Listenable.merge([cart, _products]),
        builder: (context, _) {
          if (cart.cart.isNotEmpty && !_asked) {
            _asked = true;
            WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _products.load() : null);
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
            children: [
              CenteredBody(
                maxWidth: 720,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.t(cart.usesAccount ? 'cart.note_account' : 'cart.note'), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                    const SizedBox(height: 16),
                    if (cart.loading) LoadingView(message: s.t('auth.syncing')) else ..._content(context, s, cart),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _content(BuildContext context, Strings s, CartController cart) {
    if (cart.cart.isEmpty) {
      return [EmptyView(title: s.t('cart.empty'), hint: s.t('cart.empty_hint'), icon: Icons.shopping_basket_outlined)];
    }
    final list = _products.data;
    if (list == null) {
      if (_products.error != null) {
        return [
          EmptyView(title: s.t('cart.load_failed'), icon: Icons.cloud_off),
          ErrorView(message: errorText(s, _products.error), onRetry: _products.load),
        ];
      }
      return const [LoadingView()];
    }
    // 담은 순서는 저장된 순서 그대로. 목록에 없는 제품(이제 판매하지 않는 것)은 따로 세어 알려 줍니다
    final lines = <({WellnessProduct product, int qty})>[
      for (final id in cart.cart.keys)
        for (final p in list.items)
          if (p.sourceId == id) (product: p, qty: cart.cart[id] as int),
    ];
    final gone = cart.cart.length - lines.length;
    final sum = cartTotal([for (final l in lines) (price: l.product.price, qty: l.qty)]);
    return [
      for (final l in lines) _Line(product: l.product, qty: l.qty, cart: cart),
      if (gone > 0) Text(s.t('cart.gone', {'n': gone}), style: const TextStyle(fontSize: 13, color: AppColors.muted)),
      const SizedBox(height: 12),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Text(s.t('cart.total'), style: const TextStyle(color: AppColors.muted)),
                const Spacer(),
                Text(s.price(sum.total), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              ]),
              if (sum.unknown > 0)
                Text(s.t('cart.unknown', {'n': sum.unknown}), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              const SizedBox(height: 6),
              Text(s.t('cart.no_checkout'), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            ],
          ),
        ),
      ),
    ];
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.product, required this.qty, required this.cart});
  final WellnessProduct product;
  final int qty;
  final CartController cart;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final p = product;
    final title = s.contentOf('products', p.sourceId)?.title ?? p.title;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            SizedBox(width: 72, child: NetImage(url: p.imageUrl, aspectRatio: 1, radius: 8)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(s.price(p.price), style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                  if (safeMallUrl(p.buyUrl) != null)
                    InkWell(
                      onTap: () => openLink(safeMallUrl(p.buyUrl)!),
                      child: Text(s.t('products.buy'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.secondary)),
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: s.t('cart.less'),
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: () => cart.change(p.sourceId, qty - 1),
            ),
            Text('$qty', style: const TextStyle(fontWeight: FontWeight.w700)),
            IconButton(
              tooltip: s.t('cart.more'),
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.add_circle_outline),
              onPressed: qty >= maxQty ? null : () => cart.change(p.sourceId, qty + 1),
            ),
            IconButton(
              tooltip: '$title — ${s.t('cart.remove')}',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.delete_outline, color: AppColors.muted),
              onPressed: () => cart.change(p.sourceId, 0),
            ),
          ],
        ),
      ),
    );
  }
}
