import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../state/petugas_nav.dart';
import '../state/petugas_state.dart';
import '../widgets/app_buttom_nav.dart';
import 'petugas_beranda_tab.dart';
import 'petugas_profile_tab.dart';
import 'petugas_riwayat_tab.dart';

/// Kerangka aplikasi petugas: menu bawah selalu tampil.
class PetugasHomePage extends StatefulWidget {
  final AppUser user;
  const PetugasHomePage({super.key, required this.user});

  @override
  State<PetugasHomePage> createState() => _PetugasHomePageState();
}

class _PetugasHomePageState extends State<PetugasHomePage> {
  @override
  void initState() {
    super.initState();
    PetugasNav.tab.value = 0;
    PetugasState.instance.start();
  }

  @override
  void dispose() {
    PetugasState.instance.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: PetugasNav.tab,
      builder: (context, index, _) => Scaffold(
        body: IndexedStack(
          index: index,
          children: [
            PetugasBerandaTab(user: widget.user),
            const PetugasRiwayatTab(),
            PetugasProfilTab(user: widget.user),
          ],
        ),
        bottomNavigationBar: AppBottomNav(
          index: index,
          onTap: (i) => PetugasNav.tab.value = i,
          icons: const [
            Icons.home_outlined,
            Icons.access_time,
            Icons.person_outline,
          ],
          labels: const ['Beranda', 'Riwayat', 'Profil'],
        ),
      ),
    );
  }
}
