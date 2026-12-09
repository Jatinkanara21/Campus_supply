import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import '../database/firestore_database.dart';
import '../database/firestore_seed.dart';
import '../widgets/app_image.dart';
import '../services/auth_service.dart';
import '../services/image_storage_service.dart';
import 'admin_management_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  static const cream = Color(0xFFFAF8F3);
  static const ink = Color(0xFF172554);
  static const blue = Color(0xFF2563EB);
  static const yellow = Color(0xFFFFC66D);
  static const muted = Color(0xFF64748B);

  bool loading = true;
  bool admin = false;
  bool seedingDemoData = false;
  bool refreshingDashboard = false;
  int _dashboardRefreshVersion = 0;
  String name = 'Admin';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result = await AuthService.isAdmin();
    final userName = await AuthService.userName();
    if (!mounted) return;
    setState(() {
      admin = result;
      name = userName;
      loading = false;
    });
  }

  Future<void> _refreshDashboard() async {
    if (refreshingDashboard) return;
    setState(() => refreshingDashboard = true);

    try {
      final db = FirebaseFirestore.instance;
      await Future.wait<void>([
        db.collection('products')
            .get(const GetOptions(source: Source.server))
            .then<void>((_) {}),
        db.collection('orders')
            .get(const GetOptions(source: Source.server))
            .then<void>((_) {}),
        db.collection('users')
            .get(const GetOptions(source: Source.server))
            .then<void>((_) {}),
      ]);

      if (!mounted) return;
      setState(() => _dashboardRefreshVersion++);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dashboard data refreshed successfully.')),
      );
    } on FirebaseException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not refresh dashboard. ${error.message ?? 'Check your connection and permissions.'}',
          ),
          duration: const Duration(seconds: 5),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not refresh dashboard. Please check your connection and try again.'),
          duration: Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) setState(() => refreshingDashboard = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(
        backgroundColor: cream,
        body: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 30),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Color(0xFFEAF2FF),
                  child: Icon(Icons.shopping_bag_rounded, color: blue, size: 30),
                ),
                SizedBox(height: 18),
                SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(strokeWidth: 2.5, color: blue),
                ),
                SizedBox(height: 14),
                Text(
                  'Loading admin dashboard...',
                  style: TextStyle(color: muted, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (!admin) {
      return Scaffold(
        backgroundColor: cream,
        appBar: AppBar(
          backgroundColor: cream,
          title: const Text('Admin access'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 440),
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF2FF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(Icons.lock_outline_rounded, size: 34, color: blue),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Admin access required',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: ink, fontSize: 23, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Set your Firebase users document role to admin before opening this page.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: muted, height: 1.5),
                  ),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: const Text('Back'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, pageConstraints) {
        final wide = pageConstraints.maxWidth >= 1100;
        return Scaffold(
          backgroundColor: cream,
          drawer: !wide
              ? Drawer(
                  backgroundColor: Colors.white,
                  child: SafeArea(
                    child: SingleChildScrollView(
                      child: _buildSidebar(context, compact: true),
                    ),
                  ),
                )
              : null,
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (wide) SizedBox(width: 238, child: _buildSidebar(context)),
              Expanded(
                child: Column(
                  children: [
                    _buildHeader(context, wide: wide),
                    Expanded(child: _buildDashboardContent(context)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, {required bool wide}) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final compact = screenWidth < 520;

    return Container(
      height: compact ? 76 : 94,
      padding: EdgeInsets.symmetric(horizontal: compact ? 12 : (wide ? 30 : 22)),
      decoration: const BoxDecoration(
        color: cream,
        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Row(
        children: [
          if (!wide)
            Builder(
              builder: (scaffoldContext) => IconButton(
                tooltip: 'Open navigation',
                onPressed: () => Scaffold.of(scaffoldContext).openDrawer(),
                icon: const Icon(Icons.menu_rounded, color: ink),
              ),
            ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!compact)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 3),
                    child: Text(
                      'Admin   /   Overview',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: muted, fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ),
                Text(
                  'Admin dashboard',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ink,
                    fontSize: compact ? 19 : 27,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                    height: 1.1,
                  ),
                ),
                if (!compact)
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text(
                      'A quick look at your campus store.',
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (compact)
            IconButton(
              tooltip: 'Refresh dashboard',
              onPressed: refreshingDashboard ? null : _refreshDashboard,
              icon: refreshingDashboard
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: blue),
                    )
                  : const Icon(Icons.refresh_rounded, color: blue),
            )
          else
            OutlinedButton.icon(
              onPressed: refreshingDashboard ? null : _refreshDashboard,
              icon: refreshingDashboard
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: blue),
                    )
                  : const Icon(Icons.refresh_rounded, size: 18),
              label: Text(refreshingDashboard ? 'Refreshing...' : 'Refresh'),
              style: OutlinedButton.styleFrom(
                foregroundColor: blue,
                backgroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFFB9D0FF)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 14),
                textStyle: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSidebar(BuildContext context, {bool compact = false}) {
    return AdminNavigationSidebar(
      selectedSection: null,
      adminName: name,
      compact: compact,
      onNavigate: (destination) {
        if (destination == null) return;
        void navigate() {
          if (!mounted) return;
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AdminManagementScreen(section: destination)),
          );
        }

        if (compact) {
          Navigator.pop(context);
          WidgetsBinding.instance.addPostFrameCallback((_) => navigate());
        } else {
          navigate();
        }
      },
      onSignOut: () async {
        await AuthService.logout();
        if (!mounted) return;
        Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
      },
    );
  }

  Widget _buildWelcomeBanner(double width) {
    final compact = width < 480;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: EdgeInsets.all(compact ? 18 : 24),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
          ),
        ),
        child: Stack(
          children: [
            if (!compact) ...[
              Positioned(
                right: 30,
                top: -32,
                child: Transform.rotate(
                  angle: -0.7,
                  child: Container(
                    width: 40,
                    height: 150,
                    decoration: BoxDecoration(
                      color: const Color(0x267DB4FF),
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: -4,
                bottom: -48,
                child: Transform.rotate(
                  angle: -0.7,
                  child: Container(
                    width: 32,
                    height: 132,
                    decoration: BoxDecoration(
                      color: const Color(0x267DB4FF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),
            ],
            Row(
              children: [
                Container(
                  width: compact ? 54 : 72,
                  height: compact ? 54 : 72,
                  decoration: const BoxDecoration(color: yellow, shape: BoxShape.circle),
                  child: Icon(
                    Icons.shopping_bag_rounded,
                    color: ink,
                    size: compact ? 27 : 35,
                  ),
                ),
                SizedBox(width: compact ? 13 : 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back,',
                        style: TextStyle(
                          color: const Color(0xFFEAF2FF),
                          fontSize: compact ? 12 : 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$name!',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: compact ? 21 : 28,
                          height: 1.1,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Here's what's happening with Campus Supply today.",
                        maxLines: compact ? 2 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: const Color(0xFFEAF2FF),
                          fontSize: compact ? 11 : 13,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardContent(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      key: ValueKey('dashboard-refresh-$_dashboardRefreshVersion'),
      stream: FirebaseFirestore.instance.collection('products').snapshots(),
      builder: (context, products) {
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance.collection('orders').snapshots(),
          builder: (context, orders) {
            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance.collection('users').snapshots(),
              builder: (context, users) {
                return LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final horizontalPadding = width >= 1100 ? 32.0 : (width >= 700 ? 24.0 : 14.0);
                    final statColumns = width >= 1000 ? 4 : (width < 350 ? 1 : 2);
                    final sideBySide = width >= 1080;

                    return ListView(
                      padding: EdgeInsets.fromLTRB(horizontalPadding, 24, horizontalPadding, 30),
                      children: [
                        _buildWelcomeBanner(width),
                        const SizedBox(height: 22),
                        GridView(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: statColumns,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            mainAxisExtent: statColumns == 1 ? 96 : 124,
                          ),
                          children: [
                            _metric(
                              products.data?.docs.length.toString() ?? '0',
                              'Products',
                              Icons.inventory_2_outlined,
                            ),
                            _metric(
                              orders.data?.docs.length.toString() ?? '0',
                              'Orders',
                              Icons.shopping_cart_outlined,
                            ),
                            _metric(
                              users.data?.docs.length.toString() ?? '0',
                              'Users',
                              Icons.people_outline_rounded,
                            ),
                            _metric('5', 'Modules', Icons.grid_view_rounded),
                          ],
                        ),
                        const SizedBox(height: 22),
                        if (sideBySide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: _buildStoreSetupPanel()),
                              const SizedBox(width: 18),
                              Expanded(child: _buildQuickAccessPanel()),
                            ],
                          )
                        else
                          Column(
                            children: [
                              _buildStoreSetupPanel(),
                              const SizedBox(height: 18),
                              _buildQuickAccessPanel(),
                            ],
                          ),
                      ],
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildStoreSetupPanel() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFDCE6F8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(color: Color(0xFFFFF0BF), shape: BoxShape.circle),
                child: const Icon(Icons.auto_awesome_rounded, color: Color(0xFFB77900), size: 25),
              ),
              const SizedBox(width: 13),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Store setup', style: TextStyle(color: ink, fontSize: 20, fontWeight: FontWeight.w900)),
                    SizedBox(height: 3),
                    Text('Keep your storefront looking its best.', style: TextStyle(color: muted, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _heroSettingsCard(),
          const SizedBox(height: 14),
          _homeSecondaryBannerSettingsCard(),
          const SizedBox(height: 14),
          _shopBannerSettingsCard(),
          const SizedBox(height: 14),
          _buildStarterCatalogCard(),
          const SizedBox(height: 14),
          _buildFacultyDemoDataCard(),
        ],
      ),
    );
  }

  Widget _buildStarterCatalogCard() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 440;
        const titleAndDescription = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Starter catalog', style: TextStyle(color: ink, fontSize: 14, fontWeight: FontWeight.w900)),
            SizedBox(height: 5),
            Text(
              'Add ready-to-use products, categories and bundles.',
              style: TextStyle(color: muted, fontSize: 12, height: 1.4),
            ),
          ],
        );

        return Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FBFF),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFD8E6FF)),
          ),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(color: Color(0xFFE3EEFF), shape: BoxShape.circle),
                          child: const Icon(Icons.inventory_2_outlined, color: blue, size: 25),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(child: titleAndDescription),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed: _seedCatalog,
                        icon: const Icon(Icons.auto_awesome_rounded, size: 17),
                        label: const Text('Seed catalog'),
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: const BoxDecoration(color: Color(0xFFE3EEFF), shape: BoxShape.circle),
                      child: const Icon(Icons.inventory_2_outlined, color: blue, size: 25),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(child: titleAndDescription),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: _seedCatalog,
                      child: const Text('Seed catalog'),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildQuickAccessPanel() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFDCE6F8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Quick access',
            style: TextStyle(color: ink, fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 15),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 430 ? 2 : 1;
              return GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 84,
                ),
                children: [
                  _menu(context, Icons.inventory_2_outlined, 'Products', 'Add, edit and remove items', AdminSection.products),
                  _menu(context, Icons.grid_view_rounded, 'Categories', 'Organize your catalog', AdminSection.categories),
                  _menu(context, Icons.sell_outlined, 'Bundles', 'Curated student essentials', AdminSection.bundles),
                  _menu(context, Icons.shopping_cart_outlined, 'Orders', 'Review and update status', AdminSection.orders),
                  _menu(context, Icons.people_outline_rounded, 'Users', 'Manage accounts and roles', AdminSection.users),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _heroSettingsCard() {
    return _bannerSettingsCard(
      title: 'Home main banner',
      description: 'The main banner at the top of Home. Replace its image without changing the heading or buttons.',
      settingsKey: 'heroImageUrl',
      uploadFolder: 'hero',
      filePrefix: 'home-main-banner',
      icon: Icons.image_rounded,
    );
  }

  Widget _homeSecondaryBannerSettingsCard() {
    return _bannerSettingsCard(
      title: 'Home secondary banner',
      description: 'Controls the visual beside “Show up ready for every class” further down the Home page.',
      settingsKey: 'homeSecondaryBannerImageUrl',
      uploadFolder: 'home-secondary',
      filePrefix: 'home-secondary-banner',
      icon: Icons.auto_awesome_rounded,
    );
  }

  Widget _shopBannerSettingsCard() {
    return _bannerSettingsCard(
      title: 'Shop banner',
      description: 'Controls the visual beside “Find your next campus essential” on the Shop page.',
      settingsKey: 'shopBannerImageUrl',
      uploadFolder: 'shop-banner',
      filePrefix: 'shop-banner',
      icon: Icons.storefront_outlined,
    );
  }

  Widget _bannerSettingsCard({
    required String title,
    required String description,
    required String settingsKey,
    required String uploadFolder,
    required String filePrefix,
    required IconData icon,
  }) {
    return StreamBuilder<Map<String, dynamic>>(
      stream: FirestoreDatabase.instance.watchHomeSettings(),
      builder: (context, snapshot) {
        final imageUrl = (snapshot.data?[settingsKey] ?? '').toString().trim();

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 520;
              final preview = Container(
                width: compact ? 76.0 : 92.0,
                height: compact ? 64.0 : 72.0,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: imageUrl.isEmpty
                    ? Icon(icon, color: blue, size: 30)
                    : _adminAssetImage(imageUrl),
              );

              final details = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    description,
                    style: const TextStyle(color: muted, fontSize: 12, height: 1.4),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        imageUrl.isEmpty ? Icons.auto_awesome_outlined : Icons.check_circle_outline_rounded,
                        size: 15,
                        color: imageUrl.isEmpty ? const Color(0xFF9A6700) : const Color(0xFF15803D),
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          imageUrl.isEmpty ? 'Built-in artwork is active' : 'Custom image is connected',
                          style: TextStyle(
                            color: imageUrl.isEmpty ? const Color(0xFF9A6700) : const Color(0xFF15803D),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              );

              final manageButton = FilledButton.icon(
                onPressed: () => _editBannerImage(
                  title: title,
                  settingsKey: settingsKey,
                  uploadFolder: uploadFolder,
                  filePrefix: filePrefix,
                  currentImageUrl: imageUrl,
                ),
                icon: const Icon(Icons.image_rounded, size: 18),
                label: const Text('Manage image'),
              );

              if (compact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        preview,
                        const SizedBox(width: 12),
                        Expanded(child: details),
                      ],
                    ),
                    const SizedBox(height: 13),
                    Align(alignment: Alignment.centerRight, child: manageButton),
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  preview,
                  const SizedBox(width: 14),
                  Expanded(child: details),
                  const SizedBox(width: 12),
                  manageButton,
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _adminAssetImage(String path) {
    return AppImage(
      source: path,
      fit: BoxFit.cover,
      fallback: const Icon(Icons.broken_image_outlined, color: blue),
    );
  }

  Future<void> _editBannerImage({
    required String title,
    required String settingsKey,
    required String uploadFolder,
    required String filePrefix,
    required String currentImageUrl,
  }) async {
    final controller = TextEditingController(text: currentImageUrl);
    Uint8List? previewBytes;
    bool uploading = false;
    bool saving = false;

    bool isValidImageUrl(String value) {
      final uri = Uri.tryParse(value.trim());
      return uri != null &&
          (uri.scheme == 'http' || uri.scheme == 'https') &&
          uri.host.isNotEmpty;
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          final screenSize = MediaQuery.sizeOf(dialogContext);
          final narrowDialog = screenSize.width < 560;
          final imageUrl = controller.text.trim();

          return AlertDialog(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            insetPadding: EdgeInsets.symmetric(
              horizontal: narrowDialog ? 14 : 32,
              vertical: 20,
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            title: Text(
              title,
              style: const TextStyle(color: ink, fontWeight: FontWeight.w900),
            ),
            content: SizedBox(
              width: narrowDialog ? screenSize.width - 60 : 520,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: screenSize.height * .70),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        height: 170,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F7FC),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFDCE6F8)),
                        ),
                        child: previewBytes != null
                            ? Image.memory(previewBytes!, fit: BoxFit.contain)
                            : imageUrl.isNotEmpty && isValidImageUrl(imageUrl)
                                ? AppImage(
                                    source: imageUrl,
                                    fit: BoxFit.contain,
                                    fallback: const Center(
                                      child: Icon(Icons.broken_image_outlined, color: blue, size: 34),
                                    ),
                                  )
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.image_outlined, color: blue, size: 35),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'Built-in artwork will be used',
                                        style: TextStyle(color: ink, fontWeight: FontWeight.w800, fontSize: 12),
                                      ),
                                      const SizedBox(height: 4),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 12),
                                        child: Text(
                                          'Add an image URL or upload a file to replace this visual.',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(color: muted, fontSize: 11),
                                        ),
                                      ),
                                    ],
                                  ),
                      ),
                      const SizedBox(height: 13),
                      OutlinedButton.icon(
                        onPressed: uploading || saving
                            ? null
                            : () async {
                                try {
                                  final picker = ImagePicker();
                                  final file = await picker.pickImage(
                                    source: ImageSource.gallery,
                                    imageQuality: 90,
                                    maxWidth: 1800,
                                    maxHeight: 1200,
                                  );
                                  if (file == null) return;

                                  final bytes = await file.readAsBytes();
                                  setDialogState(() {
                                    previewBytes = bytes;
                                    uploading = true;
                                  });

                                  final url = await ImageStorageService.upload(
                                    bytes: bytes,
                                    folder: uploadFolder,
                                    fileName: filePrefix + '-' + file.name,
                                  );

                                  controller.text = url;
                                  setDialogState(() => uploading = false);
                                  if (dialogContext.mounted) {
                                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                                      const SnackBar(
                                        content: Text('Image uploaded to the repository. Press Save to connect it to this banner.'),
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  setDialogState(() => uploading = false);
                                  if (dialogContext.mounted) {
                                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                                      SnackBar(content: Text('Image upload failed: ' + e.toString())),
                                    );
                                  }
                                }
                              },
                        icon: uploading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.cloud_upload_outlined),
                        label: Text(uploading ? 'Uploading...' : 'Upload image'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: controller,
                        keyboardType: TextInputType.url,
                        onChanged: (_) => setDialogState(() => previewBytes = null),
                        decoration: const InputDecoration(
                          labelText: 'Public image URL',
                          hintText: 'https://example.com/banner.jpg',
                          prefixIcon: Icon(Icons.link_rounded),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Uploaded files are stored in the Campus Supply GitHub repository under assets/uploaded/. The image URL is saved separately in Firestore at settings/home.',
                        style: TextStyle(color: muted, fontSize: 11.5, height: 1.45),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: uploading || saving
                    ? null
                    : () {
                        controller.clear();
                        setDialogState(() => previewBytes = null);
                      },
                child: const Text('Use built-in artwork'),
              ),
              TextButton(
                onPressed: uploading || saving ? null : () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: uploading || saving
                    ? null
                    : () async {
                        final value = controller.text.trim();
                        if (value.isNotEmpty && !isValidImageUrl(value)) {
                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            const SnackBar(content: Text('Enter a valid public http:// or https:// image URL.')),
                          );
                          return;
                        }

                        setDialogState(() => saving = true);
                        try {
                          await FirestoreDatabase.instance.saveBannerImageSetting(
                            field: settingsKey,
                            imageUrl: value,
                          );
                          if (!dialogContext.mounted) return;
                          Navigator.pop(dialogContext);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(value.isEmpty ? title + ' reset to built-in artwork.' : title + ' saved successfully.')),
                            );
                          }
                        } catch (e) {
                          setDialogState(() => saving = false);
                          if (dialogContext.mounted) {
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(content: Text('Could not save banner settings: ' + e.toString())),
                            );
                          }
                        }
                      },
                child: saving
                    ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Save banner'),
              ),
            ],
          );
        },
      ),
    );

    controller.dispose();
  }

  Widget _buildFacultyDemoDataCard() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 440;
        const details = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Faculty demo data', style: TextStyle(color: ink, fontSize: 14, fontWeight: FontWeight.w900)),
            SizedBox(height: 5),
            Text(
              'Create 5 regular demo logins. Each gets 5 orders (one per status), 3 cart entries and 3 wishlist items.',
              style: TextStyle(color: muted, fontSize: 12, height: 1.45),
            ),
            SizedBox(height: 6),
            Text(
              'Sample-only contact details are used. Existing non-demo records will not be overwritten.',
              style: TextStyle(color: muted, fontSize: 11, height: 1.4),
            ),
          ],
        );

        final button = FilledButton.icon(
          onPressed: seedingDemoData ? null : _seedFacultyDemoData,
          icon: seedingDemoData
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Icon(Icons.people_alt_outlined, size: 17),
          label: Text(seedingDemoData ? 'Preparing demo data...' : 'Create demo data'),
        );

        return Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBF0),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFF4D99A)),
          ),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(color: Color(0xFFFFF0BF), shape: BoxShape.circle),
                          child: const Icon(Icons.school_outlined, color: Color(0xFF946200), size: 25),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(child: details),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Align(alignment: Alignment.centerRight, child: button),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: const BoxDecoration(color: Color(0xFFFFF0BF), shape: BoxShape.circle),
                      child: const Icon(Icons.school_outlined, color: Color(0xFF946200), size: 25),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(child: details),
                    const SizedBox(width: 12),
                    button,
                  ],
                ),
        );
      },
    );
  }

  Future<void> _seedFacultyDemoData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Create faculty demo data?'),
        content: const Text(
          'This creates five Firebase sign-in accounts, plus 25 sample orders, 15 cart entries and 15 wishlist entries. All sample records are labelled demo. Existing non-demo records will not be overwritten.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Create demo data')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => seedingDemoData = true);
    try {
      final summary = await seedFacultyDemoData();
      if (!mounted) return;

      final credentials = summary.accounts
          .map((account) => account.name + '\n' + account.email + '\nPassword: ' + account.password)
          .join('\n\n');
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Faculty demo accounts ready'),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Firebase accounts: ' + summary.accountsCreated.toString() + ' created, ' + summary.accountsReused.toString() + ' reused\n'
                    'Profiles created: ' + summary.profilesCreated.toString() + '\n'
                    'Orders added: ' + summary.ordersCreated.toString() + '\n'
                    'Cart entries added: ' + summary.cartEntriesCreated.toString() + '\n'
                    'Wishlist entries added: ' + summary.wishlistEntriesCreated.toString() + '\n'
                    'Starter catalog records added: ' + summary.catalogRecordsAdded.toString(),
                    style: const TextStyle(height: 1.55, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  const Text('Demo login credentials', style: TextStyle(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  SelectableText(credentials, style: const TextStyle(fontSize: 12, height: 1.55)),
                  const SizedBox(height: 12),
                  const Text(
                    'Shared password for all five accounts: CampusDemo@2026\nThese accounts and addresses are for faculty demonstration only.',
                    style: TextStyle(fontSize: 12, height: 1.5, color: muted),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            FilledButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Done')),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not create faculty demo data: ' + e.toString()), duration: const Duration(seconds: 6)),
      );
    } finally {
      if (mounted) setState(() => seedingDemoData = false);
    }
  }

  Future<void> _seedCatalog() async {
    try {
      final added = await seedStarterCatalog();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            added == 0
                ? 'Starter catalog is already set up. No existing data was changed.'
                : 'Starter catalog added: $added new records.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not seed catalog: $e')),
      );
    }
  }

  Widget _metric(String value, String label, IconData icon) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.white, Color(0xFFF2F6FF)],
      ),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFFDCE6F8)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF2FF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: blue, size: 21),
        ),
        const SizedBox(height: 10),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: ink, fontSize: 23, fontWeight: FontWeight.w900, height: 1.1),
        ),
        const SizedBox(height: 4),
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: muted, fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    ),
  );

  Widget _menu(BuildContext context, IconData icon, String title, String subtitle, AdminSection section) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFE2E8F0)),
    ),
    child: ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminManagementScreen(section: section))),
      leading: CircleAvatar(
        radius: 22,
        backgroundColor: const Color(0xFFEAF2FF),
        child: Icon(icon, color: blue, size: 21),
      ),
      title: Text(title, style: const TextStyle(color: ink, fontWeight: FontWeight.w800, fontSize: 14)),
      subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: muted, fontSize: 12, height: 1.35)),
      trailing: const Icon(Icons.chevron_right_rounded, color: muted),
    ),
  );
}
