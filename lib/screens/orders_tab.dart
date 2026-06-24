import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:brandsip/theme/app_theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OrdersTab extends StatelessWidget {
  const OrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text(
            'Your Orders',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.silver),
          ),
          bottom: TabBar(
            isScrollable: true,
            indicatorColor: AppColors.primary,
            indicatorWeight: 3,
            dividerColor: Colors.transparent,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white38,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold),
            tabs: const [
              Tab(text: 'Active'),
              Tab(text: 'Delivered'),
              Tab(text: 'Scheduled'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildOrderList(context, 'active'),
            _buildOrderList(context, 'delivered'),
            _buildOrderList(context, 'scheduled'),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderList(BuildContext context, String type) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: Supabase.instance.client
          .from('orders')
          .stream(primaryKey: ['id'])
          .order('created_at', ascending: false),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildShimmerPlaceholder();
        }
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(LucideIcons.wifiOff, size: 40, color: Colors.white24),
                const SizedBox(height: 16),
                const Text(
                  'Connection issues, retrying...',
                  style: TextStyle(color: Colors.white54, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  snapshot.error.toString(),
                  style: const TextStyle(color: Colors.white24, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }
        
        final rawOrders = snapshot.data ?? [];
        final List<Map<String, dynamic>> formattedOrders = [];
        for (var row in rawOrders) {
          formattedOrders.add({
            'id': '#${row['order_number']}',
            'status': row['status']?.toString().toUpperCase() ?? 'PENDING',
            'date': row['created_at']?.toString().split('T').first ?? 'Today',
            'items': '${row['bottle_size']} • ${row['bottle_shape']}',
            'price': '₹${row['total_amount']}',
          });
        }
        
        final List<Map<String, dynamic>> orders;
        if (type == 'delivered') {
          orders = formattedOrders.where((o) => o['status'] == 'DELIVERED').toList();
        } else if (type == 'scheduled') {
          orders = formattedOrders.where((o) => o['status'] == 'SCHEDULED').toList();
        } else {
          // active
          orders = formattedOrders.where((o) => o['status'] != 'DELIVERED' && o['status'] != 'SCHEDULED').toList();
        }

        if (orders.isEmpty) {
          return const Center(
            child: Text(
              'No orders found.',
              style: TextStyle(color: Colors.white54, fontSize: 16),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
          physics: const BouncingScrollPhysics(),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            return _buildOrderCard(context, orders[index], index);
          },
        );
      },
    );
  }

  Widget _buildShimmerPlaceholder() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 3,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          height: 160,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
        )
        .animate(onPlay: (controller) => controller.repeat())
        .shimmer(duration: 1500.ms, color: Colors.white10);
      },
    );
  }

  Widget _buildOrderCard(BuildContext context, Map<String, dynamic> order, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(order['id'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.silver)),
                  Text(order['date'], style: const TextStyle(fontSize: 12, color: Colors.white38)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  order['status'].toUpperCase(),
                  style: const TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Divider(color: Colors.white10),
          ),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(LucideIcons.package, color: Colors.white38),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order['items'], style: const TextStyle(fontWeight: FontWeight.w500)),
                    Text(order['price'], style: const TextStyle(fontSize: 14, color: AppColors.accent, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const Icon(LucideIcons.chevronRight, color: Colors.white24),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: (index * 100).ms).slideY(begin: 0.1);
  }
}
