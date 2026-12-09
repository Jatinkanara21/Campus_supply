import 'package:flutter/material.dart';

/// Shared responsive navigation & footer widgets for customer-facing Campus Supply screens.
class CustomerBottomNav extends StatelessWidget {
  const CustomerBottomNav({super.key});

  static const _ink = Color(0xFF172554);
  static const _blue = Color(0xFF2563EB);
  static const _border = Color(0xFFE2E8F0);
  static const _softBlue = Color(0xFFEAF2FF);

  static bool useDesktopNav(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 900;

  /// Reusable desktop AppBar navigation actions (`Home`, `Shop`, `Bundles`, `Wishlist`, `Cart`, `Profile`).
  static List<Widget> desktopActions(BuildContext context, {String? activeRoute}) {
    if (!useDesktopNav(context)) return const <Widget>[];
    final current = activeRoute ?? ModalRoute.of(context)?.settings.name;

    Widget item(String label, String route, IconData icon) {
      final active = current == route;
      return Padding(
        padding: const EdgeInsets.only(right: 4),
        child: TextButton.icon(
          onPressed: active
              ? null
              : () => Navigator.of(context).pushNamedAndRemoveUntil(
                    route,
                    (_) => false,
                  ),
          icon: Icon(icon, size: 16, color: active ? _blue : _ink),
          label: Text(
            label,
            style: TextStyle(
              color: active ? _blue : _ink,
              fontSize: 12,
              fontWeight: active ? FontWeight.w900 : FontWeight.w700,
            ),
          ),
          style: TextButton.styleFrom(
            backgroundColor: active ? _softBlue : Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      );
    }

    return [
      item('Home', '/home', Icons.home_outlined),
      item('Shop', '/shop', Icons.grid_view_rounded),
      item('Bundles', '/bundles', Icons.auto_awesome_outlined),
      item('Wishlist', '/wishlist', Icons.favorite_border_rounded),
      item('Cart', '/cart', Icons.shopping_cart_outlined),
      item('Profile', '/profile', Icons.person_outline_rounded),
      const SizedBox(width: 12),
    ];
  }

  static const _routes = <String>[
    '/home',
    '/shop',
    '/cart',
    '/wishlist',
    '/profile',
  ];

  int _selectedIndex(String? routeName) {
    switch (routeName) {
      case '/home':
        return 0;
      case '/shop':
      case '/bundles':
      case '/product':
      case '/product-detail':
        return 1;
      case '/cart':
      case '/checkout':
        return 2;
      case '/wishlist':
        return 3;
      case '/profile':
      case '/orders':
      case '/about':
      case '/faq':
      case '/contact':
        return 4;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (useDesktopNav(context)) {
      return const SizedBox.shrink();
    }

    final routeName = ModalRoute.of(context)?.settings.name;
    final selectedIndex = _selectedIndex(routeName);

    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: _border)),
          boxShadow: [
            BoxShadow(
              color: Color(0x0A172554),
              blurRadius: 16,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: NavigationBar(
              height: 68,
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.white,
              indicatorColor: _softBlue,
              elevation: 0,
              selectedIndex: selectedIndex,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: (index) {
                if (routeName == _routes[index]) return;
                Navigator.of(context).pushNamedAndRemoveUntil(
                  _routes[index],
                  (route) => false,
                );
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined, color: _ink),
                  selectedIcon: Icon(Icons.home_rounded, color: _blue),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.grid_view_rounded, color: _ink),
                  selectedIcon: Icon(Icons.grid_view_rounded, color: _blue),
                  label: 'Categories',
                ),
                NavigationDestination(
                  icon: Icon(Icons.shopping_cart_outlined, color: _ink),
                  selectedIcon: Icon(Icons.shopping_cart_rounded, color: _blue),
                  label: 'Cart',
                ),
                NavigationDestination(
                  icon: Icon(Icons.favorite_border_rounded, color: _ink),
                  selectedIcon: Icon(Icons.favorite_rounded, color: _blue),
                  label: 'Wishlist',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded, color: _ink),
                  selectedIcon: Icon(Icons.person_rounded, color: _blue),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact desktop navigation bar actions for secondary customer pages.
class CustomerDesktopNavBar extends StatelessWidget {
  const CustomerDesktopNavBar({super.key, this.activeRoute});

  final String? activeRoute;

  static const _ink = Color(0xFF172554);
  static const _blue = Color(0xFF2563EB);
  static const _softBlue = Color(0xFFEAF2FF);
  static const _border = Color(0xFFE2E8F0);

  @override
  Widget build(BuildContext context) {
    final current = activeRoute ?? ModalRoute.of(context)?.settings.name;

    Widget navChip(String label, String route, IconData icon) {
      final active = current == route;
      return Padding(
        padding: const EdgeInsets.only(left: 4),
        child: TextButton.icon(
          onPressed: active
              ? null
              : () => Navigator.of(context).pushNamedAndRemoveUntil(
                    route,
                    (r) => false,
                  ),
          icon: Icon(icon, size: 16, color: active ? _blue : _ink),
          label: Text(
            label,
            style: TextStyle(
              color: active ? _blue : _ink,
              fontSize: 12.5,
              fontWeight: active ? FontWeight.w900 : FontWeight.w700,
            ),
          ),
          style: TextButton.styleFrom(
            backgroundColor: active ? _softBlue : Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false),
            borderRadius: BorderRadius.circular(10),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Row(
                children: [
                  Icon(Icons.shopping_bag_rounded, color: _blue, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Campus Supply',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          navChip('Home', '/home', Icons.home_outlined),
          navChip('Shop', '/shop', Icons.grid_view_rounded),
          navChip('Bundles', '/bundles', Icons.auto_awesome_outlined),
          navChip('Wishlist', '/wishlist', Icons.favorite_border_rounded),
          navChip('Cart', '/cart', Icons.shopping_cart_outlined),
          navChip('Orders', '/orders', Icons.receipt_long_outlined),
          navChip('Profile', '/profile', Icons.person_outline_rounded),
        ],
      ),
    );
  }
}

/// Clean responsive site footer for customer storefront and info pages.
class CustomerFooter extends StatelessWidget {
  const CustomerFooter({super.key});

  static const _ink = Color(0xFF172554);
  static const _blue = Color(0xFF2563EB);
  static const _muted = Color(0xFF64748B);
  static const _border = Color(0xFFE2E8F0);

  @override
  Widget build(BuildContext context) {
    final current = ModalRoute.of(context)?.settings.name;

    Widget link(String label, String route) {
      final isCurrent = current == route;
      return TextButton(
        onPressed: isCurrent ? null : () => Navigator.pushNamed(context, route),
        style: TextButton.styleFrom(
          foregroundColor: isCurrent ? _blue : _ink,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
        child: Text(label),
      );
    }

    return Container(
      margin: const EdgeInsets.only(top: 32),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 680;
          final brand = const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.shopping_bag_rounded, color: _blue, size: 18),
              SizedBox(width: 8),
              Text(
                'Campus Supply',
                style: TextStyle(color: _ink, fontSize: 13.5, fontWeight: FontWeight.w900),
              ),
              SizedBox(width: 8),
              Text(
                '•  Student Essentials, Simplified',
                style: TextStyle(color: _muted, fontSize: 11.5),
              ),
            ],
          );

          final links = Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              link('Home', '/home'),
              link('Shop', '/shop'),
              link('Bundles', '/bundles'),
              link('About', '/about'),
              link('FAQ', '/faq'),
              link('Contact', '/contact'),
            ],
          );

          if (wide) {
            return Row(
              children: [
                Expanded(child: brand),
                links,
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              brand,
              const SizedBox(height: 10),
              links,
            ],
          );
        },
      ),
    );
  }
}
