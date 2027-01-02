import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/app_buttom_nav.dart';
import 'petugas_beranda_tab.dart';
import 'petugas_profile_tab.dart';
import 'petugas_riwayat_tab.dart';
import '../state/petugas_state.dart';

/// Kerangka aplikasi petugas: menu bawah selalu tampil.
class PetugasHomePage extends StatefulWidget {
  final AppUser user;
  const PetugasHomePage({super.key, required this.user});

  @override
  State<PetugasHomePage> createState() => _PetugasHomePageState();
}

class _PetugasHomePageState extends State<PetugasHomePage> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    PetugasState.instance.start();
  }

  @override
  void dispose() {
    PetugasState.instance.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          PetugasBerandaTab(user: widget.user),
          const PetugasRiwayatTab(),
          PetugasProfilTab(user: widget.user),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        index: _index,
        onTap: (i) => setState(() => _index = i),
        icons: const [
          Icons.home_outlined,
          Icons.access_time,
          Icons.person_outline,
        ],
        labels: const ['Beranda', 'Riwayat', 'Profil'],
      ),
    );
  }
}
