import '../models/food_product.dart';

class ChatGPTPromptService {
  static String _display(Object? value) {
    if (value == null || value.toString().trim().isEmpty) {
      return 'Tidak tersedia';
    }

    return value.toString();
  }

  static String generatePrompt(FoodProduct product) {
    return '''
Analisis produk makanan berikut:

Nama: ${_display(product.name)}
Merek: ${_display(product.brand)}
Energi: ${_display(product.energyKcal)} kkal
Protein: ${_display(product.protein)} g
Karbohidrat: ${_display(product.carbohydrates)} g
Lemak: ${_display(product.fat)} g
Komposisi: ${_display(product.ingredients)}

Berikan jawaban singkat dan jelas dengan format:

1. **Ringkasan:** Apakah produk ini termasuk pilihan yang cukup baik untuk dikonsumsi? Jelaskan secara singkat.
2. **Hal yang perlu diperhatikan:** Sebutkan kandungan atau komposisi yang perlu diperhatikan beserta alasannya.
3. **Alternatif:** Jika memungkinkan, rekomendasikan 2-3 produk sejenis dari merek lain dengan komposisi atau nutrisi yang lebih baik.

Gunakan bahasa Indonesia yang sederhana.
Nilai berdasarkan data yang tersedia dan jangan mengarang informasi.
Jika data tidak cukup, sampaikan keterbatasannya.
Jangan memberikan klaim kesehatan yang belum terbukti.
Untuk rekomendasi alternatif, jangan mengarang nama produk yang tidak dapat dipastikan.
''';
  }
}
