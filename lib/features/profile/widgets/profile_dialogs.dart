import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ProfileDialogs {
  static Future<String?> showAddTriggerDialog(BuildContext context) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Tambah Pemicu Pribadi',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Contoh: Kopi Susu, Pedas, Cokelat...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }

  static Future<({String condition, String note})?> showEditHealthDialog(
    BuildContext context, {
    required String currentCondition,
    required String currentNote,
  }) async {
    final conditionCtrl = TextEditingController(text: currentCondition);
    final noteCtrl = TextEditingController(text: currentNote);

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Ubah Profil Lambung',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: conditionCtrl,
              decoration: const InputDecoration(
                labelText: 'Kondisi Lambung',
                hintText: 'Contoh: GERD / Maag / Gastritis',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Catatan Khusus',
                hintText: 'Contoh: Mual kalau minum kopi saat perut kosong',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (saved != true) return null;
    return (
      condition: conditionCtrl.text.trim(),
      note: noteCtrl.text.trim(),
    );
  }
}