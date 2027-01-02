import 'package:flutter/material.dart';

import '../models/cleaning_order.dart';
import '../services/auth_service.dart';
import '../state/app_state.dart';
import '../widgets/active_order_card.dart';
import '../widgets/app_buttom_nav.dart';
import '../widgets/chat_sheet.dart';
import 'akun_tab.dart';
import 'bantuan_tab.dart';
import 'beranda_tab.dart';
import 'create_order_page.dart';
import '../services/order_repository.dart';

/// Kerangka utama: menu bawah selalu tampil, isi tiap tab tetap terjaga.
class HomePage extends StatefulWidget {
  final AppUser user;
  const HomePage({super.key, required this.user});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    OrderRepository.customerEmail = widget.user.email;
    OrderRepository.customerName = widget.user.name;
  }

  Future<void> _onOrderCreated(CleaningOrder order) async {
    AppState.instance.setActiveOrder(order);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Pesanan berhasil dibuat')));
    await openOrderDetail(context, order);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          BerandaTab(user: widget.user),
          CreateOrderPage(
            user: widget.user,
            onChat: () => showChatSheet(context),
            showBack: false,
            onCreated: _onOrderCreated,
          ),
          BantuanTab(
            user: widget.user,
            onOpenOrders: () => setState(() => _index = 1),
            onOpenProfile: () => setState(() => _index = 3),
          ),
          AkunTab(
            user: widget.user,
            onOpenHelp: () => setState(() => _index = 2),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        index: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}
