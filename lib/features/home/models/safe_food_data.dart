import 'package:flutter/material.dart';

class SafeFoodItem {
  final String title;
  final String note;
  final String tag;
  final IconData icon;

  const SafeFoodItem(this.title, this.note, this.tag, this.icon);

  static List<SafeFoodItem> byCondition(String condition) {
    final c = condition.toLowerCase();
    if (c.contains('gerd') || c.contains('asam lambung')) {
      return const [
        SafeFoodItem('Oatmeal Hangat', 'Serat larut serap asam lambung', 'Aman Pagi', Icons.rice_bowl_rounded),
        SafeFoodItem('Pisang Kepok', 'Rendah asam & lapisi kerongkongan', 'Camilan', Icons.eco_rounded),
        SafeFoodItem('Putih Telur Rebus', 'Protein tinggi ramah untuk GERD', 'Protein', Icons.egg_rounded),
      ];
    }
    return const [
      SafeFoodItem('Sup Ayam Bening', 'Hangat, tanpa santan & minim minyak', 'Makan Siang', Icons.soup_kitchen_rounded),
      SafeFoodItem('Bubur Polos', 'Lembut dan ringan dicerna lambung', 'Sarapan', Icons.breakfast_dining_rounded),
      SafeFoodItem('Kentang Rebus', 'Karbohidrat lembut penenang perut', 'Energi', Icons.food_bank_rounded),
    ];
  }
}