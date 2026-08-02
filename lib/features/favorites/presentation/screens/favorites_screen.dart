import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../domain/models/coupon_model.dart';
import 'package:intl/intl.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Box<CouponModel> _favoritesBox = Hive.box<CouponModel>('favorite_coupons');

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  double _calculateTotalSavings(List<CouponModel> coupons) {
    return coupons.fold(0, (sum, item) => sum + (item.originalPrice - item.discountedPrice));
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF0F172A) : Colors.grey[50],
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mis Guardados',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                  ),
                  Text(
                    'Cartera Offline',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.blue[400],
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ),

            // Banner Offline
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isDarkMode ? Colors.blue.withOpacity(0.1) : Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.wifi_off, color: Colors.blue[400], size: 20),
                  const SizedBox(width: 12),
                  ValueListenableBuilder(
                    valueListenable: _favoritesBox.listenable(),
                    builder: (context, Box<CouponModel> box, _) {
                      return Text(
                        'Modo Offline Activo - ${box.length} cupones disponibles',
                        style: TextStyle(
                          color: isDarkMode ? Colors.blue[200] : Colors.blue[800],
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Summary Cards
            ValueListenableBuilder(
              valueListenable: _favoritesBox.listenable(),
              builder: (context, Box<CouponModel> box, _) {
                final coupons = box.values.toList();
                final totalSaved = _calculateTotalSavings(coupons);

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      _buildSummaryCard('Guardados', '${box.length}', Colors.orange, isDarkMode),
                      const SizedBox(width: 12),
                      _buildSummaryCard('Ahorro Total', 'RD\$ ${NumberFormat('#,###').format(totalSaved)}', Colors.green, isDarkMode),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 20),

            // Tabs
            TabBar(
              controller: _tabController,
              labelColor: Colors.orange[800],
              unselectedLabelColor: isDarkMode ? Colors.grey[400] : Colors.grey,
              indicatorColor: Colors.orange[800],
              tabs: const [
                Tab(text: 'Activos'),
                Tab(text: 'Escaneados'),
                Tab(text: 'Vencidos'),
              ],
            ),

            // List
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildCouponList(filterType: 'active'),
                  _buildCouponList(filterType: 'scanned'),
                  _buildCouponList(filterType: 'expired'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, Color color, bool isDarkMode) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDarkMode ? const Color(0xFF1F2937) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDarkMode ? 0.3 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[600], fontSize: 12)),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
      ),
    );
  }

  Widget _buildCouponList({required String filterType}) {
    return ValueListenableBuilder(
      valueListenable: _favoritesBox.listenable(),
      builder: (context, Box<CouponModel> box, _) {
        final now = DateTime.now();
        final coupons = box.values.where((c) {
          final isExpired = c.expirationDate.isBefore(now);
          final scanned = c.isScanned ?? false;
          if (filterType == 'scanned') return scanned;
          if (filterType == 'expired') return isExpired && !scanned;
          return !isExpired && !scanned;
        }).toList();

        if (coupons.isEmpty) {
          String message = 'No tienes cupones aún';
          if (filterType == 'expired') message = 'No tienes cupones vencidos';
          if (filterType == 'scanned') message = 'No has escaneado cupones';

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey[300]),
                const SizedBox(height: 16),
                Text(
                  message,
                  style: TextStyle(color: Colors.grey[500], fontSize: 16),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: coupons.length,
          itemBuilder: (context, index) {
            final coupon = coupons[index];
            return _buildCouponCard(coupon);
          },
        );
      },
    );
  }

  Widget _buildCouponCard(CouponModel coupon) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1F2937) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDarkMode ? 0.3 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Left - Discount Badge
            Container(
              width: 80,
              decoration: BoxDecoration(
                color: Colors.orange[800],
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    coupon.discountPercentage > 0 
                        ? '-${coupon.discountPercentage.toStringAsFixed(0)}%'
                        : 'PROMO',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const Text('OFF', style: TextStyle(color: Colors.white, fontSize: 10)),
                ],
              ),
            ),
            // Middle - Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      coupon.storeName,
                      style: TextStyle(
                        color: isDarkMode ? Colors.orange[300] : Colors.grey[600], 
                        fontSize: 12, 
                        fontWeight: FontWeight.bold
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      coupon.title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold, 
                        fontSize: 14,
                        color: isDarkMode ? Colors.white : Colors.black87
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.calendar_today, size: 12, color: isDarkMode ? Colors.grey[400] : Colors.grey[400]),
                        const SizedBox(width: 4),
                        Text(
                          'Vence: ${DateFormat('dd MMM').format(coupon.expirationDate)}',
                          style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[500], fontSize: 11),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Right - Action
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () => context.push('/coupon/${coupon.id}'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[700],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Ver cupón', style: TextStyle(fontSize: 11)),
                  ),
                  const SizedBox(height: 8),
                  IconButton(
                    onPressed: () => coupon.delete(),
                    icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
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
