import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models/app_user.dart';
import '../models/product.dart';
import '../services/marketplace_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/product_card.dart';
import 'add_product_screen.dart';
import 'enquiries_screen.dart';
import 'product_detail_screen.dart';
import 'role_selection_screen.dart';

class HomeScreen extends StatefulWidget {
  final AppUser user;
  const HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _marketplace = MarketplaceService.instance;
  final _searchController = TextEditingController();
  String _category = 'All';
  bool _showAllAdmin = false;

  static const _categories = ['All', 'Cotton', 'Silk', 'Linen', 'Rayon', 'Denim'];

  String get _role => widget.user.role;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<FabricProduct> get _visibleProducts {
    if (_role == 'customer') {
      return _marketplace.searchApprovedProducts(
        query: _searchController.text,
        category: _category,
      );
    }
    if (_role == 'manufacturer') {
      return _marketplace.manufacturerProducts(widget.user.name);
    }
    return _showAllAdmin ? _marketplace.products : _marketplace.pendingProducts;
  }

  void _switchWorkspace() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
      (_) => false,
    );
  }

  Future<void> _openEnquiries() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EnquiriesScreen(user: widget.user)),
    );
  }

  Future<void> _openAddOrEdit([FabricProduct? product]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddProductScreen(
          manufacturerName: widget.user.name,
          product: product,
        ),
      ),
    );
  }

  Future<void> _openDetail(FabricProduct product) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(
          product: product,
          user: widget.user,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _marketplace,
      builder: (context, _) {
        final products = _visibleProducts;
        final enquiries = _marketplace.enquiriesForUser(widget.user);
        final subtitle = switch (_role) {
          'manufacturer' => 'Manage your fabric catalog and respond to buyer enquiries',
          'admin' => 'Review submitted fabrics and oversee marketplace quality',
          _ => 'Discover verified textile mills and request bulk quotes',
        };

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 16,
            title: Row(
              children: [
                SvgPicture.asset(
                  'assets/svg/fabrichub_logo.svg',
                  width: 30,
                  height: 30,
                ),
                const SizedBox(width: 10),
                const Text(
                  'FabricHub',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 19),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primarySoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    widget.user.roleLabel,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(height: 1, color: AppTheme.border),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: TextButton.icon(
                  onPressed: _openEnquiries,
                  icon: const Icon(Icons.mail_outline_rounded, size: 19),
                  label: Text('Enquiries (${enquiries.length})'),
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Account options',
                onSelected: (value) {
                  if (value == 'switch') _switchWorkspace();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'switch',
                    child: Row(
                      children: [
                        Icon(Icons.swap_horiz_rounded, size: 18),
                        SizedBox(width: 8),
                        Text('Switch workspace'),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 4),
            ],
          ),
          floatingActionButton: _role == 'manufacturer'
              ? FloatingActionButton.extended(
                  onPressed: () => _openAddOrEdit(),
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add Fabric'),
                )
              : null,
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1060),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(subtitle, enquiries.length),
                    const SizedBox(height: 18),
                    if (_role == 'customer') _buildCustomerFilters(),
                    if (_role == 'admin') _buildAdminControls(),
                    const SizedBox(height: 16),
                    if (products.isEmpty)
                      EmptyStateView(
                        title: _role == 'admin' && !_showAllAdmin
                            ? 'All submissions reviewed'
                            : 'No fabrics match your criteria',
                        subtitle: _role == 'admin' && !_showAllAdmin
                            ? 'Switch to All Listings to view the complete marketplace catalog.'
                            : 'Try adjusting your search keywords or selecting another category.',
                        action: _role == 'customer' &&
                                (_searchController.text.isNotEmpty ||
                                    _category != 'All')
                            ? OutlinedButton(
                                onPressed: () => setState(() {
                                  _searchController.clear();
                                  _category = 'All';
                                }),
                                child: const Text('Reset filters'),
                              )
                            : null,
                      )
                    else
                      _buildProductGrid(products),
                    const SizedBox(height: 24),
                    Center(
                      child: OutlinedButton.icon(
                        onPressed: _openEnquiries,
                        icon: const Icon(Icons.mark_email_unread_outlined),
                        label: Text('Manage Enquiries (${enquiries.length})'),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(String subtitle, int enquiryCount) {
    final List<({String label, String value, IconData icon})> metrics;
    if (_role == 'manufacturer') {
      final mine = _marketplace.manufacturerProducts(widget.user.name);
      final activeCount = mine.where((p) => p.status == 'approved').length;
      final pendingCount = mine.where((p) => p.status == 'pending').length;
      metrics = [
        (label: 'Active Listings', value: '$activeCount', icon: Icons.verified_outlined),
        (label: 'Pending Review', value: '$pendingCount', icon: Icons.hourglass_top_rounded),
        (label: 'Enquiries Received', value: '$enquiryCount', icon: Icons.mail_outline_rounded),
      ];
    } else if (_role == 'admin') {
      metrics = [
        (label: 'Pending Approval', value: '${_marketplace.pendingProducts.length}', icon: Icons.pending_actions_rounded),
        (label: 'Approved Catalog', value: '${_marketplace.approvedProducts.length}', icon: Icons.inventory_2_outlined),
        (label: 'Total Enquiries', value: '$enquiryCount', icon: Icons.forum_outlined),
      ];
    } else {
      metrics = [
        (label: 'Verified Fabrics', value: '${_marketplace.approvedProducts.length}', icon: Icons.check_circle_outline_rounded),
        (label: 'My Enquiries', value: '$enquiryCount', icon: Icons.mail_outline_rounded),
      ];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.border),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 680;
              final greeting = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, ${widget.user.name}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              );

              final statRow = Wrap(
                spacing: 10,
                runSpacing: 10,
                children: metrics
                    .map(
                      (m) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(m.icon, size: 18, color: AppTheme.primary),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m.value,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                Text(
                                  m.label,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              );

              if (isWide) {
                return Row(
                  children: [
                    Expanded(child: greeting),
                    const SizedBox(width: 16),
                    statRow,
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  greeting,
                  const SizedBox(height: 14),
                  statRow,
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerFilters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search_rounded),
            hintText: 'Search fabrics, material, category, or mill',
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => setState(() => _searchController.clear()),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _categories
                .map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildAdminControls() {
    return Align(
      alignment: Alignment.centerLeft,
      child: SegmentedButton<bool>(
        segments: [
          ButtonSegment(
            value: false,
            icon: const Icon(Icons.hourglass_empty_rounded, size: 17),
            label: Text('Pending (${_marketplace.pendingProducts.length})'),
          ),
          ButtonSegment(
            value: true,
            icon: const Icon(Icons.inventory_2_outlined, size: 17),
            label: Text('All Listings (${_marketplace.products.length})'),
          ),
        ],
        selected: {_showAllAdmin},
        onSelectionChanged: (selection) =>
            setState(() => _showAllAdmin = selection.first),
      ),
    );
  }

  Widget _buildProductGrid(List<FabricProduct> products) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 740 ? 2 : 1;
        const spacing = 14.0;
        final itemWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: products.map((p) {
            Widget? footer;
            if (_role == 'manufacturer') {
              footer = Row(
                children: [
                  const Text(
                    'Listing actions',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () => _openAddOrEdit(p),
                    icon: const Icon(Icons.edit_outlined, size: 17),
                    label: const Text('Edit listing'),
                  ),
                ],
              );
            } else if (_role == 'admin' && p.status == 'pending') {
              footer = Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        await _marketplace.moderateProduct(p.id, 'reject');
                        messenger.showSnackBar(
                          SnackBar(content: Text('Rejected "${p.name}".')),
                        );
                      },
                      icon: const Icon(Icons.close_rounded, size: 18),
                      label: const Text('Reject'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        await _marketplace.moderateProduct(p.id, 'approve');
                        messenger.showSnackBar(
                          SnackBar(content: Text('Approved "${p.name}".')),
                        );
                      },
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: const Text('Approve'),
                    ),
                  ),
                ],
              );
            }

            return SizedBox(
              width: itemWidth,
              child: ProductCard(
                product: p,
                showStatus: _role != 'customer',
                onTap: () => _openDetail(p),
                footer: footer,
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
