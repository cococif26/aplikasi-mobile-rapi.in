import 'package:flutter/material.dart';

import '../screens/chat_page.dart';
import '../theme.dart';

const kNamaPetugas = ['Andi Pratama', 'Siti Rahma', 'Dimas Fadli'];

/// Panel pilih petugas, lalu membuka chat.
void showChatSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Chat petugas',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.green,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Pilih petugas untuk mengirim pesan.',
              style: TextStyle(fontSize: 13, color: AppColors.textMuted),
            ),
            const SizedBox(height: 12),
            for (final n in kNamaPetugas)
              ListTile(
                contentPadding: EdgeInsets.zero,
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => ChatPage(petugasName: n)),
                  );
                },
                leading: CircleAvatar(
                  backgroundColor: AppColors.greenSoft,
                  child: Text(
                    n[0],
                    style: const TextStyle(
                      color: AppColors.green,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                title: Text(
                  n,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.green,
                  ),
                ),
                subtitle: const Text(
                  'Petugas Rapi.in',
                  style: TextStyle(fontSize: 12.5),
                ),
                trailing: const Icon(
                  Icons.chat_bubble_outline,
                  color: AppColors.green,
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
