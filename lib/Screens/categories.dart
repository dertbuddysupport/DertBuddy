import 'package:flutter/material.dart';

// 1. VERİ HAVUZUMUZ (Aynen Korundu)
final Map<String, List<String>> dertKategorileri = {
  'Aile': ['Anne', 'Baba', 'Kardeş', 'Üçüncü Dereceden Akrabalar'],
  'Para': ['Maddi Sıkıntılar', 'Parayı Nasıl Değerlendireceğini Bilememe'],
  'İş': ['Mobbing', 'Terfi Alamama'],
  'İlişki': [
    'Aşk Acısı',
    'Ayrılık',
    'Açılamama',
    'Ghosting',
    'Gaslighting',
    'Situationship',
    'Lovebombing',
  ],
  'Sağlık': ['Sağlık Sorunları', 'Bağışıklık Düşüklüğü'],
  'Eğitim': ['Okul', 'Sınav', 'Ders', 'Zorbalık'],
  'Derdini Seviyim :)': ['Durduk Yere Gelen İç Daralması', 'Sebepsiz Hüzün'],
};

// 2. İKON EŞLEŞTİRMELERİ (S harfi hatası düzeltildi!)
final Map<String, IconData> kategoriIkonlari = {
  'Aile': Icons.people_outline,
  'Para': Icons.payments_outlined,
  'İş': Icons.work_outline,
  'İlişki': Icons.favorite_border,
  'Sağlık': Icons.health_and_safety_outlined,
  'Eğitim': Icons.school_outlined,
  'Derdini Seviyim :)': Icons.sentiment_very_dissatisfied_outlined, //
};

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final anaKategoriler = dertKategorileri.keys.toList();

    return Scaffold(
      backgroundColor: Colors
          .grey
          .shade50, // Hafif kırık beyaz arka plan arka kartları patlatır
      appBar: AppBar(
        title: const Text(
          'Sana en uygun kategoriyi seç, eşleş, dertleş!', //
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: Colors.white,
            fontSize: 16,
          ),
        ),
        backgroundColor: Colors.indigo.shade200,
        centerTitle: true,
        elevation: 0,
      ),
      // Tüm ekranı yatayda iki ana parçaya bölüyoruz
      body: Row(
        children: [
          // ==========================================
          // SOL TARAF: ALT ALTA DİZİLEN KATLANIR KARTLAR MENÜSÜ
          // ==========================================
          Container(
            width: 350, // Sol menünün ideal genişliği
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                right: BorderSide(color: Colors.grey.shade200, width: 1),
              ),
            ),
            child: ListView.builder(
              itemCount: anaKategoriler.length,
              padding: const EdgeInsets.all(12),
              itemBuilder: (context, index) {
                final kategoriAdi = anaKategoriler[index];
                final ikon =
                    kategoriIkonlari[kategoriAdi] ?? Icons.help_outline;
                final altKategoriler = dertKategorileri[kategoriAdi] ?? [];

                return Card(
                  elevation: 1,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Theme(
                    // Alt çizgileri ve gereksiz efektleri temizlemek için temayı sıfırlıyoruz
                    data: Theme.of(
                      context,
                    ).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      leading: Icon(
                        ikon,
                        color: Colors.indigo.shade300,
                        size: 24,
                      ),
                      title: Text(
                        kategoriAdi,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Colors.black87,
                        ),
                      ),
                      // Sağdaki küçük aşağı ok simgesi
                      trailing: Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.grey.shade400,
                      ),
                      // Kart genişlediğinde içinden çıkacak alt kategoriler:
                      children: altKategoriler.map((altKategori) {
                        return Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            // ignore: deprecated_member_use
                            color: Colors.indigo.shade50.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ListTile(
                            title: Text(
                              altKategori,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                            trailing: Icon(
                              Icons.arrow_forward_ios,
                              size: 12,
                              color: Colors.indigo.shade200,
                            ),
                            dense: true,
                            onTap: () {
                              // Buraya tıklandığında ne olacağını ileride yazacağız (Örn: Eşleşme tetiklenecek)
                              (
                                '$kategoriAdi -> $altKategori seçildi. Sağ tarafta eşleşme başlayabilir!',
                              );
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                );
              },
            ),
          ),

          // ==========================================
          // SAĞ TARAF: GELECEKTEKİ EŞLEŞME ALANI (Şu an Boş ve Hazır)
          // ==========================================
          Expanded(
            child: Container(
              color: Colors.grey.shade50,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.diversity_3_outlined,
                      size: 64,
                      color: Colors.indigo.shade100,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Sol taraftan bir alt kategori seçtiğinde\neşleşme detayları burada görünecek.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
