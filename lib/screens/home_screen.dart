import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../widgets/customer_bottom_nav.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../widgets/app_image.dart';
import '../database/firestore_database.dart';
import '../widgets/campus_logo.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const cream = Color(0xFFFAF8F3);
  static const ink = Color(0xFF172554);
  static const blue = Color(0xFF2563EB);
  static const yellow = Color(0xFFFFC66D);
  static const coral = Color(0xFFFF8066);
  static const white = Colors.white;
  static const muted = Color(0xFF64748B);
  static const border = Color(0xFFE2E8F0);
  static const softBlue = Color(0xFFEAF2FF);
  static const softYellow = Color(0xFFFFF7CC);
  static const softCoral = Color(0xFFFFE9E6);
  static const softMint = Color(0xFFE8F7F0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontal = constraints.maxWidth >= 1280
                ? (constraints.maxWidth - 1180) / 2
                : constraints.maxWidth >= 760
                    ? 28.0
                    : 16.0;

            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(horizontal, 16, horizontal, 18),
                  sliver: SliverToBoxAdapter(
                    child: _Header(context),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: horizontal),
                  sliver: SliverToBoxAdapter(
                    child: _Hero(context, wide: constraints.maxWidth >= 760),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(horizontal, 30, horizontal, 0),
                  sliver: SliverToBoxAdapter(
                    child: _SectionHeading(
                      title: 'Shop by category',
                      action: 'View all',
                      onTap: () => Navigator.pushNamed(context, '/shop'),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(horizontal, 14, horizontal, 0),
                  sliver: SliverToBoxAdapter(
                    child: StreamBuilder<List<Map<String, dynamic>>>(
                      stream: FirestoreDatabase.instance.watchCategories(),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return _CategoryMessage(message: 'Could not load categories.');
                        }
                        if (!snapshot.hasData) {
                          return const SizedBox(
                            height: 118,
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        final categories = snapshot.data!;
                        if (categories.isEmpty) {
                          return _CategoryMessage(
                            message: 'No categories yet. Add categories from Admin Dashboard.',
                          );
                        }

                        if (constraints.maxWidth >= 900 && categories.length <= 6) {
                          return Row(
                            children: [
                              for (int i = 0; i < categories.length; i++) ...[
                                if (i > 0) const SizedBox(width: 12),
                                Expanded(
                                  child: _CategoryCard(
                                    imageUrl: (categories[i]['imageUrl'] ?? '').toString().trim(),
                                    icon: _categoryIcon((categories[i]['name'] ?? categories[i]['slug'] ?? 'Category').toString()),
                                    title: (categories[i]['name'] ?? categories[i]['slug'] ?? 'Category').toString(),
                                    background: _categoryBackground(i),
                                    accent: _categoryAccent(i),
                                    onTap: () => Navigator.pushNamed(
                                      context,
                                      '/shop',
                                      arguments: {
                                        'category': (categories[i]['name'] ?? categories[i]['slug'] ?? 'Category').toString(),
                                        'query': '',
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          );
                        }

                        return SizedBox(
                          height: 138,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: categories.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 12),
                            itemBuilder: (_, i) {
                              final category = categories[i];
                              final name = (category['name'] ?? category['slug'] ?? 'Category').toString();
                              return _CategoryCard(
                                imageUrl: (category['imageUrl'] ?? '').toString().trim(),
                                icon: _categoryIcon(name),
                                title: name,
                                background: _categoryBackground(i),
                                accent: _categoryAccent(i),
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  '/shop',
                                  arguments: {'category': name, 'query': ''},
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(horizontal, 30, horizontal, 0),
                  sliver: SliverToBoxAdapter(
                    child: _SectionHeading(
                      title: 'Popular this week',
                      subtitle: 'Made for campus life',
                      action: 'See all',
                      onTap: () => Navigator.pushNamed(context, '/shop'),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: StreamBuilder<List<Map<String, dynamic>>>(
                    stream: FirestoreDatabase.instance.watchProducts(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Padding(
                          padding: EdgeInsets.fromLTRB(horizontal, 18, horizontal, 0),
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: border),
                            ),
                            child: const Text(
                              'Popular products could not load. Please try again shortly.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: muted),
                            ),
                          ),
                        );
                      }
                      if (!snapshot.hasData) {
                        return const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final products = snapshot.data!.take(4).toList();
                      if (products.isEmpty) {
                        return Container(
                          margin: EdgeInsets.fromLTRB(horizontal, 14, horizontal, 0),
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: border),
                          ),
                          child: const Text(
                            'Products will appear here after an admin adds them in Firestore.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: muted),
                          ),
                        );
                      }
                      return Padding(
                        padding: EdgeInsets.fromLTRB(horizontal, 14, horizontal, 0),
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: products.length,
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: constraints.maxWidth >= 900 ? 4 : 2,
                            crossAxisSpacing: 18,
                            mainAxisSpacing: 18,
                            childAspectRatio: constraints.maxWidth >= 900 ? .78 : .68,
                          ),
                          itemBuilder: (_, i) {
                            final p = products[i];
                            return _FirebaseProductCard(
                              product: p,
                              onTap: () => Navigator.pushNamed(context, '/product', arguments: p),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(horizontal, 28, horizontal, 0),
                  sliver: SliverToBoxAdapter(
                    child: _StudentDeal(context),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(horizontal, 30, horizontal, 0),
                  sliver: SliverToBoxAdapter(
                    child: _SectionHeading(
                      title: 'Student bundles',
                      subtitle: 'Less searching. More creating.',
                      action: 'Explore',
                      onTap: () => Navigator.pushNamed(context, '/bundles'),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: StreamBuilder<List<Map<String, dynamic>>>(
                    stream: FirestoreDatabase.instance.watchBundles(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      final bundles = snapshot.data!;
                      if (bundles.isEmpty) {
                        return Padding(
                          padding: EdgeInsets.fromLTRB(horizontal, 14, horizontal, 0),
                          child: const _HomeBundleEmpty(),
                        );
                      }

                      if (constraints.maxWidth >= 900 && bundles.length <= 3) {
                        return Padding(
                          padding: EdgeInsets.fromLTRB(horizontal, 14, horizontal, 0),
                          child: Row(
                            children: [
                              for (int i = 0; i < bundles.length; i++) ...[
                                if (i > 0) const SizedBox(width: 16),
                                Expanded(
                                  child: SizedBox(
                                    height: 300,
                                    child: _HomeBundleCard(bundle: bundles[i]),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      }

                      return Padding(
                        padding: EdgeInsets.fromLTRB(horizontal, 14, horizontal, 0),
                        child: SizedBox(
                          height: 300,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: bundles.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 14),
                            itemBuilder: (_, i) => SizedBox(
                              width: constraints.maxWidth >= 760 ? 330 : 292,
                              child: _HomeBundleCard(bundle: bundles[i]),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(horizontal, 0, horizontal, 28),
                  sliver: const SliverToBoxAdapter(
                    child: CustomerFooter(),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: const CustomerBottomNav(),
    );
  }

  Widget _Header(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;

    return Container(
      padding: EdgeInsets.all(wide ? 20 : 14),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A172554),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: softBlue,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: const CampusLogo(size: 44),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Campus Supply',
                      style: TextStyle(
                        color: ink,
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -.7,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'STUDENT ESSENTIALS, SIMPLIFIED',
                      style: TextStyle(
                        color: muted,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .65,
                      ),
                    ),
                  ],
                ),
              ),
              if (wide) ...[
                _HeaderLink(
                  label: 'Shop',
                  icon: Icons.grid_view_rounded,
                  onTap: () => Navigator.pushNamed(context, '/shop'),
                ),
                _HeaderLink(
                  label: 'Bundles',
                  icon: Icons.auto_awesome_rounded,
                  onTap: () => Navigator.pushNamed(context, '/bundles'),
                ),
              ],
              _CircleButton(
                icon: Icons.favorite_border_rounded,
                onTap: () => Navigator.pushNamed(context, '/wishlist'),
              ),
              const SizedBox(width: 8),
              _CircleButton(
                icon: Icons.shopping_bag_outlined,
                onTap: () => Navigator.pushNamed(context, '/cart'),
              ),
              if (wide) ...[
                const SizedBox(width: 8),
                _CircleButton(
                  icon: Icons.person_outline_rounded,
                  onTap: () => Navigator.pushNamed(context, '/profile'),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            onSubmitted: (value) {
              final query = value.trim();
              if (query.isNotEmpty) {
                Navigator.pushNamed(
                  context,
                  '/shop',
                  arguments: {'query': query, 'category': 'All'},
                );
              }
            },
            decoration: InputDecoration(
              hintText: 'Search stationery, art supplies, tech and more',
              hintStyle: const TextStyle(fontSize: 12, color: muted),
              prefixIcon: const Icon(Icons.search_rounded, color: blue, size: 22),
              suffixIcon: Padding(
                padding: const EdgeInsets.all(5),
                child: FilledButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/shop'),
                  icon: const Icon(Icons.arrow_outward_rounded, size: 15),
                  label: const Text('Browse'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 42),
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              filled: true,
              fillColor: const Color(0xFFF6F8FC),
              contentPadding: const EdgeInsets.symmetric(vertical: 18),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17),
                borderSide: const BorderSide(color: border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17),
                borderSide: const BorderSide(color: border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17),
                borderSide: const BorderSide(color: blue, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _Hero(BuildContext context, {required bool wide}) {
    return StreamBuilder<Map<String, dynamic>>(
      stream: FirestoreDatabase.instance.watchHomeSettings(),
      builder: (context, snapshot) {
        final imageUrl =
            (snapshot.data?['heroImageUrl'] ?? '').toString().trim();
        final imageSource = imageUrl.isNotEmpty
            ? imageUrl
            : 'assets/image/products/backpack.svg';

        final copy = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0x24FFFFFF),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: const Color(0x38FFFFFF)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome_rounded, color: yellow, size: 14),
                  SizedBox(width: 7),
                  Text(
                    'MADE FOR STUDENT LIFE',
                    style: TextStyle(
                      color: white,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Text(
                'Your semester,\nbetter supplied.',
                style: TextStyle(
                  color: white,
                  fontSize: wide ? 39 : 32,
                  height: 1.08,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.0,
                ),
              ),
            ),
            const SizedBox(height: 13),
            const Text(
              'Discover stationery, tech and everyday essentials for class, creative projects and life on campus.',
              style: TextStyle(
                color: Color(0xFFE5EDFF),
                fontSize: 13.5,
                height: 1.6,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/shop'),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                  label: const Text('Shop essentials'),
                  style: FilledButton.styleFrom(
                    backgroundColor: yellow,
                    foregroundColor: ink,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 19,
                      vertical: 16,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/bundles'),
                  icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                  label: const Text('Explore bundles'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: white,
                    side: const BorderSide(color: Color(0x8CFFFFFF)),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 17,
                      vertical: 15,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Wrap(
              spacing: 15,
              runSpacing: 8,
              children: [
                _HeroBenefit(icon: Icons.edit_note_rounded, label: 'Stationery'),
                _HeroBenefit(icon: Icons.devices_rounded, label: 'Study tech'),
                _HeroBenefit(icon: Icons.palette_outlined, label: 'Project supplies'),
              ],
            ),
          ],
        );

        final visual = Container(
          constraints: BoxConstraints(
            minHeight: wide ? 250 : 190,
            maxHeight: wide ? 310 : 230,
          ),
          decoration: BoxDecoration(
            color: const Color(0x18FFFFFF),
            borderRadius: BorderRadius.circular(27),
            border: Border.all(color: const Color(0x36FFFFFF)),
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(10),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: AppImage(
                  source: imageSource,
                  fit: BoxFit.cover,
                  fallback: const _HeroFallbackVisual(),
                ),
              ),
              Positioned(
                right: 2,
                bottom: 2,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xF2FFFFFF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.school_rounded, size: 14, color: blue),
                      SizedBox(width: 6),
                      Text(
                        'READY FOR CAMPUS',
                        style: TextStyle(
                          color: ink,
                          fontSize: 8.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: .5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );

        return Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF111D46),
                Color(0xFF1D4ED8),
                Color(0xFF3978F6),
              ],
            ),
            borderRadius: BorderRadius.circular(32),
            boxShadow: const [
              BoxShadow(
                color: Color(0x262563EB),
                blurRadius: 34,
                offset: Offset(0, 16),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned(
                top: -88,
                right: wide ? 260 : -32,
                child: Container(
                  width: 245,
                  height: 245,
                  decoration: const BoxDecoration(
                    color: Color(0x12FFFFFF),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                bottom: -118,
                right: -30,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: const BoxDecoration(
                    color: Color(0x12FFFFFF),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  wide ? 34 : 20,
                  wide ? 34 : 24,
                  wide ? 34 : 20,
                  wide ? 34 : 24,
                ),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(flex: 6, child: copy),
                          const SizedBox(width: 30),
                          Expanded(flex: 4, child: visual),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          copy,
                          const SizedBox(height: 22),
                          visual,
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  IconData _categoryIcon(String name) {
    final value = name.toLowerCase();
    if (value.contains('pen') || value.contains('pencil')) return Icons.edit_rounded;
    if (value.contains('book') || value.contains('notebook')) return Icons.menu_book_rounded;
    if (value.contains('art') || value.contains('paint') || value.contains('marker')) return Icons.palette_rounded;
    if (value.contains('draft') || value.contains('geometry')) return Icons.straighten_rounded;
    if (value.contains('tech') || value.contains('electronic')) return Icons.devices_rounded;
    if (value.contains('bag')) return Icons.backpack_rounded;
    return Icons.category_rounded;
  }

  Color _categoryBackground(int index) {
    const values = [
      softBlue,
      softYellow,
      softCoral,
      softMint,
      Color(0xFFF0EAFF),
      Color(0xFFE7F7F8),
    ];
    return values[index % values.length];
  }

  Color _categoryAccent(int index) {
    const values = [
      blue,
      Color(0xFF9A7600),
      coral,
      Color(0xFF16805B),
      Color(0xFF7450E8),
      Color(0xFF087F8C),
    ];
    return values[index % values.length];
  }

  Widget _StudentDeal(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 760;

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0x20FFFFFF),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0x36FFFFFF)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.auto_awesome_rounded, size: 13, color: yellow),
              SizedBox(width: 7),
              Text(
                'THE CAMPUS SUPPLY EDIT',
                style: TextStyle(
                  color: white,
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Show up ready\nfor every class.',
          style: TextStyle(
            color: white,
            fontSize: wide ? 29 : 27,
            fontWeight: FontWeight.w900,
            height: 1.1,
            letterSpacing: -.7,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'From everyday stationery to project-day essentials, get your campus kit together in one place.',
          style: TextStyle(
            color: Color(0xFFDCE6FF),
            fontSize: 12,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            FilledButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/shop'),
              icon: const Icon(Icons.arrow_forward_rounded, size: 16),
              label: const Text('Shop essentials'),
              style: FilledButton.styleFrom(
                backgroundColor: yellow,
                foregroundColor: ink,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                textStyle: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
              ),
            ),
            OutlinedButton(
              onPressed: () => Navigator.pushNamed(context, '/bundles'),
              style: OutlinedButton.styleFrom(
                foregroundColor: white,
                side: const BorderSide(color: Color(0x80FFFFFF)),
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
                textStyle: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
              ),
              child: const Text('Explore bundles'),
            ),
          ],
        ),
      ],
    );

    final defaultVisual = Container(
      constraints: BoxConstraints(
        minHeight: wide ? 225 : 190,
        maxHeight: wide ? 250 : 210,
      ),
      decoration: BoxDecoration(
        color: const Color(0x1FFFFFFF),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0x36FFFFFF)),
      ),
      padding: const EdgeInsets.all(16),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 1,
            right: 8,
            child: Container(
              width: 75,
              height: 75,
              decoration: const BoxDecoration(
                color: Color(0x1CFFFFFF),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Container(
            width: 164,
            height: 160,
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFF),
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x22101A40),
                  blurRadius: 22,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            padding: const EdgeInsets.all(13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: softBlue,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(Icons.school_rounded, color: blue, size: 16),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'YOUR CAMPUS KIT',
                        style: TextStyle(
                          color: ink,
                          fontSize: 8.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: .45,
                        ),
                      ),
                    ),
                    const Icon(Icons.verified_rounded, color: Color(0xFF19A66A), size: 17),
                  ],
                ),
                const SizedBox(height: 13),
                Row(
                  children: [
                    _KitIcon(icon: Icons.menu_book_rounded, color: blue, background: softBlue),
                    const SizedBox(width: 8),
                    _KitIcon(icon: Icons.edit_rounded, color: Color(0xFFB17A00), background: softYellow),
                    const SizedBox(width: 8),
                    _KitIcon(icon: Icons.palette_rounded, color: coral, background: softCoral),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  height: 6,
                  width: 112,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDE5F2),
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 6,
                  width: 78,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9EDF5),
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 0,
            bottom: 3,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: yellow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bolt_rounded, color: ink, size: 15),
                  SizedBox(width: 4),
                  Text(
                    'READY TO GO',
                    style: TextStyle(color: ink, fontSize: 8, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );


    final visual = StreamBuilder<Map<String, dynamic>>(
      stream: FirestoreDatabase.instance.watchHomeSettings(),
      builder: (context, snapshot) {
        final imageUrl =
            (snapshot.data?['homeSecondaryBannerImageUrl'] ?? '').toString().trim();
        if (imageUrl.isEmpty) return defaultVisual;

        return Container(
          constraints: BoxConstraints(
            minHeight: wide ? 225 : 190,
            maxHeight: wide ? 250 : 210,
          ),
          decoration: BoxDecoration(
            color: const Color(0x1FFFFFFF),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0x36FFFFFF)),
          ),
          padding: const EdgeInsets.all(16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox.expand(
              child: AppImage(
                source: imageUrl,
                fit: BoxFit.cover,
                fallback: const Center(
                  child: Icon(Icons.broken_image_outlined, color: white, size: 36),
                ),
              ),
            ),
          ),
        );
      },
    );

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF101A3B), Color(0xFF1D3271), Color(0xFF2456B8)],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F172554),
            blurRadius: 25,
            offset: Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            top: -70,
            right: wide ? 170 : -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: const BoxDecoration(
                color: Color(0x12FFFFFF),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(wide ? 28 : 19),
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= 650) {
                  return Row(
                    children: [
                      Expanded(flex: 6, child: copy),
                      const SizedBox(width: 24),
                      Expanded(flex: 4, child: visual),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    copy,
                    const SizedBox(height: 22),
                    Align(alignment: Alignment.center, child: visual),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }  Widget _BottomNav(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: white,
        border: Border(top: BorderSide(color: border)),
      ),
      child: NavigationBar(
        height: 72,
        backgroundColor: white,
        surfaceTintColor: white,
        indicatorColor: softBlue,
        selectedIndex: 0,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined, color: ink),
            selectedIcon: Icon(Icons.home_rounded, color: blue),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_rounded, color: ink),
            selectedIcon: Icon(Icons.grid_view_rounded, color: blue),
            label: 'Categories',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined, color: ink),
            selectedIcon: Icon(Icons.shopping_cart_rounded, color: blue),
            label: 'Cart',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded, color: ink),
            selectedIcon: Icon(Icons.favorite_rounded, color: blue),
            label: 'Wishlist',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded, color: ink),
            selectedIcon: Icon(Icons.person_rounded, color: blue),
            label: 'Profile',
          ),
        ],
        onDestinationSelected: (i) {
          if (i == 1) Navigator.pushNamed(context, '/shop');
          if (i == 2) Navigator.pushNamed(context, '/cart');
          if (i == 3) Navigator.pushNamed(context, '/wishlist');
          if (i == 4) Navigator.pushNamed(context, '/profile');
        },
      ),
    );
  }

  Widget _SectionHeading({
    required String title,
    String? subtitle,
    required String action,
    required VoidCallback onTap,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 4,
          height: subtitle == null ? 30 : 40,
          decoration: BoxDecoration(
            color: blue,
            borderRadius: BorderRadius.circular(99),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: ink,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -.55,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (action.isNotEmpty)
          Material(
            color: softBlue,
            borderRadius: BorderRadius.circular(13),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(13),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      action,
                      style: const TextStyle(
                        color: blue,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_forward_rounded, color: blue, size: 14),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _CategoryCard({
    required String imageUrl,
    required IconData icon,
    required String title,
    required Color background,
    required Color accent,
    required VoidCallback onTap,
  }) {
    return Material(
      color: white,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: 136,
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: border),
            boxShadow: const [
              BoxShadow(
                color: Color(0x07172554),
                blurRadius: 16,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 53,
                height: 53,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: imageUrl.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: _homeAssetImage(imageUrl),
                      )
                    : Icon(icon, color: accent, size: 25),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: ink,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _CategoryMessage({required String message}) {
    return Container(
      height: 118,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: muted, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _ProductCard({
    required IconData icon,
    required String title,
    required String price,
    required String rating,
    required Color accent,
    required String badge,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Icon(icon, color: accent, size: 58),
                    ),
                    Positioned(
                      left: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                        decoration: BoxDecoration(
                          color: ink,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          badge,
                          style: const TextStyle(
                            color: white,
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        width: 31,
                        height: 31,
                        decoration: const BoxDecoration(
                          color: white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.favorite_border_rounded,
                          color: ink,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: ink,
                fontSize: 13,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.star_rounded, color: Color(0xFFF4B400), size: 15),
                const SizedBox(width: 3),
                Text(
                  rating,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  price,
                  style: const TextStyle(
                    color: blue,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _BundleCard({
    required String title,
    required String subtitle,
    required String price,
    required String badge,
    required IconData icon,
    required Color background,
    required Color accent,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 310,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: border),
        ),
        child: Row(
          children: [
            Container(
              width: 92,
              height: double.infinity,
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Icon(icon, size: 43, color: accent),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badge,
                      style: const TextStyle(
                        color: white,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: muted,
                      fontSize: 10.5,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    price,
                    style: const TextStyle(
                      color: blue,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


}


class _HomeBundleCard extends StatelessWidget {
  final Map<String, dynamic> bundle;

  const _HomeBundleCard({required this.bundle});

  @override
  Widget build(BuildContext context) {
    final name = (bundle['name'] ?? bundle['title'] ?? 'Student Bundle').toString();
    final description = (bundle['description'] ?? 'Curated campus essentials.').toString();
    final rawPrice = bundle['price'];
    final price = rawPrice is num ? rawPrice.toDouble() : double.tryParse(rawPrice?.toString() ?? '');

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: HomeScreen.border),
        boxShadow: const [BoxShadow(color: Color(0x08111827), blurRadius: 16, offset: Offset(0, 7))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFF4F6FA),
                borderRadius: BorderRadius.circular(17),
              ),
              clipBehavior: Clip.antiAlias,
              child: _bundleVisual(),
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: Text(
                  (bundle['badge'] ?? 'STUDENT BUNDLE').toString().toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF8A6A00), fontSize: 8.5, fontWeight: FontWeight.w900, letterSpacing: .6),
                ),
              ),
              if ((bundle['discount'] ?? '').toString().trim().isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                  decoration: BoxDecoration(color: HomeScreen.blue, borderRadius: BorderRadius.circular(7)),
                  child: Text(bundle['discount'].toString(), style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w900)),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: HomeScreen.ink, fontSize: 15, fontWeight: FontWeight.w900)),
          const SizedBox(height: 3),
          Text(description, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: HomeScreen.muted, fontSize: 10.5)),
          const SizedBox(height: 6),
          Row(
            children: [
              if (price != null)
                Text('₹${price.toStringAsFixed(0)}', style: const TextStyle(color: HomeScreen.blue, fontSize: 16, fontWeight: FontWeight.w900)),
              const Spacer(),
              SizedBox(
                height: 34,
                child: FilledButton.icon(
                  onPressed: () => _buy(context),
                  icon: const Icon(Icons.shopping_bag_outlined, size: 15),
                  label: const Text('Buy'),
                  style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 11), textStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bundleVisual() {
    final stored = (bundle['imageUrl'] ?? bundle['image'] ?? '').toString().trim();
    final name = (bundle['name'] ?? bundle['title'] ?? '').toString().toLowerCase();
    final fallback = name.contains('architecture')
        ? 'assets/image/products/pen.svg'
        : name.contains('first-year') || name.contains('essential')
            ? 'assets/image/products/notebook.svg'
            : name.contains('exam')
                ? 'assets/image/products/calculator.svg'
                : name.contains('campus') || name.contains('daily')
                    ? 'assets/image/products/backpack.svg'
                    : name.contains('study')
                        ? 'assets/image/products/lamp.svg'
                        : 'assets/image/products/notebook.svg';
    return AppImage(
      source: stored.isNotEmpty ? stored : fallback,
      fit: BoxFit.cover,
      fallback: const Icon(Icons.auto_awesome_rounded, color: HomeScreen.blue, size: 62),
    );
  }

  Future<void> _buy(BuildContext context) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please sign in to buy a bundle.')));
      Navigator.pushNamed(context, '/login');
      return;
    }
    final rawIds = bundle['productIds'];
    final productIds = rawIds is List
        ? rawIds.map((id) => id.toString().trim()).where((id) => id.isNotEmpty).toSet().toList()
        : <String>[];
    if (productIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This bundle needs included products. Please ask the store admin to update it.')),
      );
      return;
    }
    try {
      await FirestoreDatabase.instance.addBundleToCart(uid: uid, bundle: bundle);
      if (!context.mounted) return;
      final name = (bundle['name'] ?? bundle['title'] ?? 'Student Bundle').toString();
      final rawPrice = bundle['price'];
      final price = rawPrice is num ? rawPrice.toDouble() : double.tryParse((rawPrice ?? '').toString()) ?? 0;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('$name added to your bag at ₹${price.toStringAsFixed(0)}.'),
        action: SnackBarAction(label: 'VIEW BAG', onPressed: () => Navigator.pushNamed(context, '/cart')),
      ));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not add bundle: $e')));
    }
  }
}
class _HomeBundleEmpty extends StatelessWidget {
  const _HomeBundleEmpty();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: HomeScreen.border),
      ),
      child: const Text(
        'No student bundles are available yet.',
        textAlign: TextAlign.center,
        style: TextStyle(color: HomeScreen.muted),
      ),
    );
  }
}

Widget _homeAssetImage(String path) {
  return AppImage(
    source: path,
    fit: BoxFit.cover,
    fallback: const _HeroFallbackVisual(),
  );
}

class _HeroFallbackVisual extends StatelessWidget {
  const _HeroFallbackVisual();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          top: 15,
          right: 18,
          child: Container(
            width: 11,
            height: 11,
            decoration: const BoxDecoration(
              color: HomeScreen.yellow,
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          bottom: 17,
          left: 16,
          child: Transform.rotate(
            angle: -0.12,
            child: Container(
              width: 62,
              height: 78,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.edit_rounded,
                    color: HomeScreen.blue,
                    size: 28,
                  ),
                  SizedBox(height: 4),
                  Text(
                    'IDEAS',
                    style: TextStyle(
                      color: HomeScreen.ink,
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: 28,
          left: 18,
          child: Transform.rotate(
            angle: 0.12,
            child: Container(
              width: 57,
              height: 73,
              decoration: BoxDecoration(
                color: HomeScreen.yellow,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: HomeScreen.ink,
                size: 29,
              ),
            ),
          ),
        ),
        Container(
          width: 76,
          height: 82,
          decoration: BoxDecoration(
            color: HomeScreen.ink,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(
            Icons.backpack_rounded,
            color: HomeScreen.yellow,
            size: 48,
          ),
        ),
        const Positioned(
          bottom: 13,
          child: Text(
            'CREATE.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
        ),
      ],
    );
  }
}

class _KitIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;

  const _KitIcon({
    required this.icon,
    required this.color,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 42,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 21),
    );
  }
}

class _HeroBenefit extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeroBenefit({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: HomeScreen.yellow, size: 15),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: HomeScreen.white,
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _FirebaseProductCard extends StatelessWidget {
  final Map<String, dynamic> product;
  final VoidCallback onTap;

  const _FirebaseProductCard({required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final imageUrl = (product['imageUrl'] ?? '').toString().trim();
    final displayImageUrl =
        imageUrl.isNotEmpty ? imageUrl : _fallbackImageUrl(product);

    return Material(
      color: HomeScreen.white,
      elevation: 2,
      shadowColor: const Color(0x12172554),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(25),
        side: const BorderSide(color: HomeScreen.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFEDF3FF), Color(0xFFF8FAFD)],
                    ),
                    borderRadius: BorderRadius.circular(19),
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: AppImage(
                          source: displayImageUrl,
                          fit: BoxFit.cover,
                          fallback: const Icon(
                            Icons.inventory_2_rounded,
                            color: HomeScreen.blue,
                            size: 62,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 10,
                        left: 10,
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .92),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.shopping_bag_outlined,
                            color: HomeScreen.blue,
                            size: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 13),
              Text(
                (product['name'] ?? 'Product').toString(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: HomeScreen.ink,
                  fontSize: 14.5,
                  height: 1.25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 11),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7D6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.star_rounded,
                      color: Color(0xFFE0A000),
                      size: 14,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      (product['rating'] ?? 'New').toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: HomeScreen.muted,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      color: HomeScreen.softBlue,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Text(
                      '₹${product['price'] ?? 0}',
                      maxLines: 1,
                      softWrap: false,
                      style: const TextStyle(
                        color: HomeScreen.blue,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderLink extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderLink({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 17, color: HomeScreen.ink),
      label: Text(
        label,
        style: const TextStyle(
          color: HomeScreen.ink,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleButton({
    required this.icon,
    required this.onTap,
  });



  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: HomeScreen.border),
          ),
          child: Icon(icon, color: HomeScreen.ink, size: 20),
        ),
      ),
    );
  }
}

String _fallbackImageUrl(Map<String, dynamic> product) {
  final value = '${product['name'] ?? ''} ${product['category'] ?? ''}'.toLowerCase();
  if (value.contains('backpack') || value.contains('bag')) return 'assets/image/products/backpack.svg';
  if (value.contains('headphone')) return 'assets/image/products/headphones.svg';
  if (value.contains('bottle') || value.contains('tumbler')) return 'assets/image/products/bottle.svg';
  if (value.contains('calculator')) return 'assets/image/products/calculator.svg';
  if (value.contains('lamp')) return 'assets/image/products/lamp.svg';
  if (value.contains('sleeve')) return 'assets/image/products/sleeve.svg';
  if (value.contains('pen')) return 'assets/image/products/pen.svg';
  return 'assets/image/products/notebook.svg';
}