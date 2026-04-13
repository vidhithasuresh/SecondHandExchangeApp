import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_state.dart';
import 'main.dart';
import 'upload.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _HomeBody();
  }
}

class _HomeBody extends StatefulWidget {
  const _HomeBody();

  @override
  State<_HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<_HomeBody> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = context.watch<AppState>();
    final query = _search.text.trim().toLowerCase();
    final products = state.products.where((p) {
      if (query.isEmpty) return true;
      return p.name.toLowerCase().contains(query) ||
          p.branch.toLowerCase().contains(query) ||
          p.description.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: _UploadFab(
        onPressed: () async {
          await Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => const UploadScreen(),
            ),
          );
        },
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 168,
            pinned: true,
            stretch: true,
            backgroundColor: theme.colorScheme.primary,
            actions: [
              IconButton(
                tooltip: 'My requests',
                onPressed: () {
                  Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => const SellerRequestsScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.inbox_rounded),
              ),
              IconButton(
                tooltip: 'Log out',
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Log out?'),
                      content: const Text(
                        'You can sign in again with your email and password.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Log out'),
                        ),
                      ],
                    ),
                  );
                  if (ok == true && context.mounted) {
                    await context.read<AppState>().logout();
                  }
                },
                icon: const Icon(Icons.logout_rounded),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [
                StretchMode.zoomBackground,
                StretchMode.fadeTitle,
              ],
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.emerald,
                      AppColors.emeraldDark,
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: 36,
                      right: -20,
                      child: _softCircle(Colors.white.withValues(alpha: 0.12), 100),
                    ),
                    Positioned(
                      bottom: -18,
                      left: -12,
                      child: _softCircle(Colors.white.withValues(alpha: 0.08), 120),
                    ),
                    const Positioned(
                      left: 20,
                      right: 20,
                      bottom: 72,
                      child: Text(
                        'Campus marketplace',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: _SearchBar(
                controller: _search,
                onChanged: (_) => setState(() {}),
              ),
            ),
          ),
          if (products.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text(
                    'No listings yet.\nTap the green + to upload your first item.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.slateLight,
                      height: 1.45,
                    ),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.72,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final p = products[index];
                    return _ProductCard(
                      product: p,
                      onTap: () {
                        Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (_) => ProductDetailScreen(product: p),
                          ),
                        );
                      },
                    );
                  },
                  childCount: products.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _softCircle(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _UploadFab extends StatelessWidget {
  const _UploadFab({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 68,
      height: 68,
      child: FloatingActionButton.large(
        onPressed: onPressed,
        backgroundColor: AppColors.emerald,
        foregroundColor: Colors.white,
        elevation: 6,
        child: const Icon(Icons.add_rounded, size: 36),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A0F172A),
            blurRadius: 14,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search by name, branch, or keywords...',
          hintStyle: const TextStyle(color: AppColors.slateLight),
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.slate),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.onTap,
  });

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final soldOut = product.isSoldOut;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 18,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 6,
                      child: _ProductImage(path: product.imagePath, soldOut: soldOut),
                    ),
                    Expanded(
                      flex: 4,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
                                color: AppColors.slate,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 4,
                              runSpacing: 4,
                              children: [
                                for (final b in product.badges.take(2))
                                  _BadgeChip(label: b),
                                if (product.badges.length > 2)
                                  _BadgeChip(
                                    label: '+${product.badges.length - 2}',
                                  ),
                              ],
                            ),
                            const Spacer(),
                            Row(
                              children: [
                                const Icon(
                                  Icons.school_rounded,
                                  size: 14,
                                  color: AppColors.slateLight,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    product.branch,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.slateLight,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (soldOut)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B).withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'Sold out',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  const _BadgeChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.emerald.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: AppColors.emerald.withValues(alpha: 0.35),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: AppColors.emeraldDark,
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  const _ProductImage({required this.path, required this.soldOut});

  final String? path;
  final bool soldOut;

  @override
  Widget build(BuildContext context) {
    final child = path != null && File(path!).existsSync()
        ? Image.file(
            File(path!),
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          )
        : Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF94A3B8),
                  Color(0xFF64748B),
                ],
              ),
            ),
            child: const Icon(
              Icons.image_not_supported_outlined,
              color: Colors.white,
              size: 40,
            ),
          );

    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        if (soldOut)
          Container(
            color: Colors.black.withValues(alpha: 0.45),
          ),
      ],
    );
  }
}

/// Full product view + purchase request.
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.product});

  final Product product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppState>().products.firstWhere(
          (e) => e.id == widget.product.id,
          orElse: () => widget.product,
        );
    final me = context.read<AppState>().currentUserEmail;
    final isOwn = me == p.sellerEmail;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppColors.emerald,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              background: _ProductImage(path: p.imagePath, soldOut: p.isSoldOut),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          p.name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.slate,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          p.isSoldOut ? 'Sold out' : 'Qty ${p.quantity}',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: p.isSoldOut
                                ? const Color(0xFFDC2626)
                                : AppColors.slate,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final b in p.badges) _BadgeChip(label: b),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Description',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: AppColors.slate,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    p.description.isEmpty ? 'No description.' : p.description,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: AppColors.slateLight,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _DetailRow(
                    icon: Icons.school_rounded,
                    label: 'Branch',
                    value: p.branch,
                  ),
                  const SizedBox(height: 12),
                  _DetailRow(
                    icon: Icons.phone_rounded,
                    label: 'Seller contact',
                    value: p.phone,
                  ),
                  const SizedBox(height: 12),
                  _DetailRow(
                    icon: Icons.alternate_email_rounded,
                    label: 'Listed by',
                    value: p.sellerEmail,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton(
            onPressed: p.isSoldOut || isOwn
                ? null
                : () => _showBuyerDialog(context, p),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.emerald,
              padding: const EdgeInsets.symmetric(vertical: 16),
              disabledBackgroundColor: const Color(0xFFCBD5E1),
            ),
            child: Text(
              isOwn
                  ? 'This is your listing'
                  : p.isSoldOut
                      ? 'Sold out'
                      : 'I want this',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showBuyerDialog(BuildContext context, Product p) async {
    final nameCtrl = TextEditingController();
    final collegeCtrl = TextEditingController();

    final result = await showDialog<Object?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Send a request'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'The seller will see this in My Requests.',
                style: TextStyle(fontSize: 13, color: AppColors.slateLight),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Your name',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: collegeCtrl,
                decoration: const InputDecoration(
                  labelText: 'College / department',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final name = nameCtrl.text.trim();
              final college = collegeCtrl.text.trim();
              if (name.isEmpty || college.isEmpty) {
                Navigator.pop(ctx, 'Please fill in both fields.');
                return;
              }
              final state = context.read<AppState>();
              final msg = await state.claimProduct(
                productId: p.id,
                buyerName: name,
                buyerCollege: college,
              );
              if (!ctx.mounted) return;
              if (msg != null) {
                Navigator.pop(ctx, msg);
              } else {
                Navigator.pop(ctx, true);
              }
            },
            child: const Text('Send request'),
          ),
        ],
      ),
    );

    nameCtrl.dispose();
    collegeCtrl.dispose();

    if (!context.mounted) return;
    if (result == false) return;
    if (result is String) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result)),
      );
      return;
    }
    if (result == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Request sent! The seller can reach you from My Requests.',
          ),
        ),
      );
      Navigator.of(context).pop();
    }
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: AppColors.emerald),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.slateLight,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.slate,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Incoming purchase requests for the logged-in seller.
class SellerRequestsScreen extends StatelessWidget {
  const SellerRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final email = state.currentUserEmail!;
    final list = state.requestsForSeller(email);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My requests'),
        backgroundColor: AppColors.emerald,
        foregroundColor: Colors.white,
      ),
      body: list.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'No requests yet.\nWhen someone taps “I want this” on your listing, their details appear here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.slateLight,
                    fontSize: 16,
                    height: 1.45,
                  ),
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final r = list[i];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.productName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                            color: AppColors.slate,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _DetailRow(
                          icon: Icons.person_outline_rounded,
                          label: 'Buyer',
                          value: r.buyerName,
                        ),
                        const SizedBox(height: 8),
                        _DetailRow(
                          icon: Icons.school_rounded,
                          label: 'College',
                          value: r.buyerCollege,
                        ),
                        const SizedBox(height: 8),
                        _DetailRow(
                          icon: Icons.mail_outline_rounded,
                          label: 'Buyer email',
                          value: r.buyerEmail,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _formatTime(r.createdAt),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.slateLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  String _formatTime(DateTime t) {
    final d = t.toLocal();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} '
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }
}
