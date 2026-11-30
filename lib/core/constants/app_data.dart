import 'package:cloud_firestore/cloud_firestore.dart';

class OnboardingStepData {
  final String title;
  final String? subtitle;
  final bool isMultiSelect;
  final bool isChipLayout;
  final bool canSkip;
  final List<OnboardingOption> options;

  const OnboardingStepData({
    required this.title,
    this.subtitle,
    this.isMultiSelect = false,
    this.isChipLayout = false,
    this.canSkip = false,
    required this.options,
  });
}

class OnboardingOption {
  final String label;
  final String key; // Kunci pencocokan trigger ke database produk

  const OnboardingOption({required this.label, required this.key});
}

class AppData {
  // 6 Langkah Pertanyaan Onboarding (Sesuai Screenshot UI Healbite)
  static const List<OnboardingStepData> onboardingSteps = [
    OnboardingStepData(
      title: 'Apa yang paling menggambarkan kondisimu saat ini?',
      isMultiSelect: false,
      options: [
        OnboardingOption(
          label: 'Sudah didiagnosis gangguan lambung',
          key: 'diagnosed',
        ),
        OnboardingOption(
          label: 'Sering nyeri/tidak nyaman di lambung tapi belum ke dokter',
          key: 'undiagnosed_pain',
        ),
        OnboardingOption(
          label: 'Belum ada keluhan, ingin menjaga dan menghindari pemicu',
          key: 'preventive',
        ),
      ],
    ),
    OnboardingStepData(
      title: 'Kondisi lambung apa yang pernah didiagnosis?',
      subtitle: '(Bisa pilih lebih dari satu)',
      isMultiSelect: true,
      options: [
        OnboardingOption(label: 'GERD', key: 'GERD'),
        OnboardingOption(label: 'Gastritis/Maag', key: 'Gastritis/Maag'),
        OnboardingOption(label: 'Dispepsia', key: 'Dispepsia'),
        OnboardingOption(label: 'Lainnya / Lupa nama medisnya', key: 'Lainnya'),
      ],
    ),
    OnboardingStepData(
      title: 'Keluhan apa yang paling sering kamu rasakan?',
      subtitle: '(Bisa pilih lebih dari satu)',
      isMultiSelect: true,
      options: [
        OnboardingOption(
          label: 'Perih atau nyeri di ulu hati',
          key: 'ulu_hati',
        ),
        OnboardingOption(
          label: 'Dada terasa panas (heartburn) atau mulut terasa asam/pahit',
          key: 'heartburn',
        ),
        OnboardingOption(
          label: 'Perut cepat begah, kembung, atau sering sendawa',
          key: 'begah',
        ),
        OnboardingOption(
          label: 'Mual setelah makan pedas, berminyak, atau minum kopi',
          key: 'mual',
        ),
      ],
    ),
    OnboardingStepData(
      title: 'Hal apa yang paling ingin kamu batasi?',
      subtitle: '(Bisa pilih lebih dari satu)',
      isMultiSelect: true,
      options: [
        OnboardingOption(
          label: 'Makanan terlalu pedas & asam',
          key: 'pedas_asam',
        ),
        OnboardingOption(
          label: 'Makanan berminyak, gorengan, atau bersantan',
          key: 'minyak_santan',
        ),
        OnboardingOption(
          label: 'Minuman berkafein (kopi/teh) dan minuman manis kemasan',
          key: 'kafein_manis',
        ),
        OnboardingOption(
          label: 'Makanan instan & pengawet berlebih',
          key: 'instan',
        ),
      ],
    ),
    OnboardingStepData(
      title:
          'Makanan atau minuman apa yang paling sering bikin lambungmu "drama"?',
      isMultiSelect: true,
      isChipLayout: true,
      canSkip: true,
      options: [
        OnboardingOption(label: '🌶️ Makanan Pedas', key: 'pedas'),
        OnboardingOption(label: '🍤 Gorengan / Berminyak', key: 'minyak'),
        OnboardingOption(label: '☕ Kopi & Kafein', key: 'kafein'),
        OnboardingOption(label: '🍜 Mie Instan', key: 'mie_instan'),
        OnboardingOption(label: '🍫 Cokelat & Susu', key: 'susu'),
        OnboardingOption(label: '🥥 Makanan Bersantan', key: 'santan'),
        OnboardingOption(label: '🍋 Makanan/Minuman Asam', key: 'asam'),
        OnboardingOption(label: '🥤 Minuman Bersoda', key: 'soda'),
        OnboardingOption(label: '✨ Belum yakin', key: 'belum_yakin'),
      ],
    ),
    OnboardingStepData(
      title: 'Bagaimana pola makanmu sehari-hari?',
      isMultiSelect: false,
      options: [
        OnboardingOption(
          label: 'Sering beli makan di luar / jajan kantin / online delivery',
          key: 'jajan_luar',
        ),
        OnboardingOption(
          label: 'Sering telat makan karena jadwal kuliah atau kerja padat',
          key: 'telat_makan',
        ),
        OnboardingOption(
          label: 'Sering ngemil makanan kemasan / minum kopi saat begadang',
          key: 'begadang_kopi',
        ),
        OnboardingOption(
          label: 'Lumayan teratur, tapi bingung cek komposisi makanan',
          key: 'bingung_komposisi',
        ),
      ],
    ),
  ];

  static Future<void> seedInitialProducts() async {
    final firestore = FirebaseFirestore.instance;
    final productsRef = firestore.collection('products');

    // Cek apakah produk sudah pernah diisi
    final snapshot = await productsRef.limit(1).get();

    if (snapshot.docs.isNotEmpty) return;

    final List<Map<String, dynamic>> sampleProducts = [
      {
        'barcode': '859977005156',
        'name': 'Yogurt Original',
        'subtitle': 'Susu Fermentasi',
        'isPopular': false,
        'calories': 120,
        'protein': 6,
        'carbs': 15,
        'triggers': ['susu'],
        'triggerLabel': 'Susu Fermentasi',
        'aboutFood':
            'Yogurt mengandung probiotik yang membantu menjaga keseimbangan pencernaan.',
        'consumptionTips': 'Konsumsi dalam porsi secukupnya setelah makan.',
      },
      {
        'barcode': '899000100001',
        'name': 'Es Kopi Susu',
        'subtitle': 'Minuman Kopi Kekinian',
        'isPopular': true,
        'calories': 180,
        'protein': 3,
        'carbs': 24,
        'triggers': ['kafein', 'susu'],
        'triggerLabel': 'Kafein + Susu',
        'aboutFood':
            'Kombinasi kafein dan lemak susu dapat menjadi pemicu gejala pada sebagian orang.',
        'consumptionTips': 'Perhatikan respons tubuh terhadap kafein dan susu.',
      },
      {
        'barcode': '899000100002',
        'name': 'Ayam Geprek',
        'subtitle': 'Makanan Pedas & Goreng',
        'isPopular': true,
        'calories': 450,
        'protein': 24,
        'carbs': 42,
        'triggers': ['pedas', 'minyak'],
        'triggerLabel': 'Pedas + Minyak',
        'aboutFood':
            'Cabai dan makanan berminyak dapat memicu gejala pada sebagian orang.',
        'consumptionTips':
            'Sesuaikan tingkat kepedasan dan porsi dengan toleransi tubuh.',
      },
      {
        'barcode': '899000100003',
        'name': 'Mie Instan Goreng',
        'subtitle': 'Makanan Instan',
        'isPopular': true,
        'calories': 380,
        'protein': 8,
        'carbs': 54,
        'triggers': ['mie_instan', 'minyak', 'pedas'],
        'triggerLabel': 'Instan + Minyak',
        'aboutFood':
            'Kandungan bumbu dan lemak dapat menjadi pemicu gejala pada sebagian orang.',
        'consumptionTips': 'Perhatikan porsi dan kandungan bumbu.',
      },
      {
        'barcode': '899000100004',
        'name': 'Biskuit Gandum Oat',
        'subtitle': 'Camilan',
        'isPopular': true,
        'calories': 130,
        'protein': 3,
        'carbs': 20,
        'triggers': [],
        'triggerLabel': 'Tanpa Trigger Tercatat',
        'aboutFood': 'Oat mengandung serat.',
        'consumptionTips': 'Konsumsi sesuai kebutuhan dan toleransi tubuh.',
      },
      {
        'barcode': '899000100005',
        'name': 'Air Mineral pH Tinggi',
        'subtitle': 'Minuman Kemasan',
        'isPopular': false,
        'calories': 0,
        'protein': 0,
        'carbs': 0,
        'triggers': [],
        'triggerLabel': 'Tanpa Trigger Tercatat',
        'aboutFood': 'Air mineral membantu memenuhi kebutuhan cairan tubuh.',
        'consumptionTips': 'Minum secara rutin sepanjang hari.',
      },
      {
        'barcode': '899000100006',
        'name': 'Minuman Soda Rasa Jeruk',
        'subtitle': 'Minuman Berkarbonasi',
        'isPopular': true,
        'calories': 140,
        'protein': 0,
        'carbs': 35,
        'triggers': ['soda', 'asam'],
        'triggerLabel': 'Soda + Asam',
        'aboutFood':
            'Karbonasi dan keasaman dapat memicu gejala pada sebagian orang.',
        'consumptionTips':
            'Perhatikan respons tubuh setelah mengonsumsi minuman berkarbonasi.',
      },
    ];

    final batch = firestore.batch();

    for (final Map<String, dynamic> product in sampleProducts) {
      final String barcode = product['barcode'] as String;
      final docRef = productsRef.doc(barcode);

      batch.set(docRef, product);
    }

    await batch.commit();
  }
}
