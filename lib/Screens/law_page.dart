import 'package:flutter/material.dart';
import 'package:dertbuddy/Screens/top_nav_bar.dart';

class LawPage extends StatefulWidget {
  const LawPage({super.key});

  @override
  State<LawPage> createState() => _LawPageState();
}

class _LawPageState extends State<LawPage> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _kvkkAccepted = false;
  bool _disclaimerAccepted = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  bool get _canContinue => _kvkkAccepted && _disclaimerAccepted;

  void _acceptAndContinue() {
    if (!_canContinue) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DertBuddyColors.feedBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF23222B),
        elevation: 0,
        title: const Text(
          'Yasal Metinler ve Onay',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(49),
          child: Column(
            children: [
              const Divider(height: 1, color: DertBuddyColors.divider),
              TabBar(
                controller: _tabController,
                labelColor: DertBuddyColors.icon,
                unselectedLabelColor: const Color(0xFF7B788E),
                indicatorColor: DertBuddyColors.banner,
                indicatorWeight: 3,
                labelStyle: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
                tabs: const [
                  Tab(text: 'KVKK Aydınlatma'),
                  Tab(text: 'Sorumluluk Kabulü'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            children: [
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildLegalCard(
                      title: '6698 Sayılı KVKK Kapsamında Aydınlatma Metni',
                      sections: const [
                        (
                          '1. Veri Sorumlusu',
                          'DertBuddy olarak kişisel verilerinizin güvenliğini önemsiyoruz. Verileriniz, 6698 sayılı Kişisel Verilerin Korunması Kanunu ("KVKK") hükümleri uyarınca işlenmektedir.',
                        ),
                        (
                          '2. İşlenen Veriler ve Amaçları',
                          'Hesap oluşturma ve oturum süreçleri, kategori ve ruh hali tercihlerinin uygulanması, dert paylaşımlarının ve eşleşme/mesajlaşma özelliklerinin yürütülmesi, topluluk güvenliğinin sağlanması ve kötüye kullanımın önlenmesi amaçlarıyla işlenir.',
                        ),
                        (
                          '3. Aktarım ve Saklama',
                          'Verileriniz, hizmetin teknik olarak yürütülmesi için gerekli altyapı sağlayıcıları ve yasal yükümlülükler dışında üçüncü kişilerle paylaşılmaz; ilgili mevzuat ve üyelik süresi boyunca korunur.',
                        ),
                        (
                          '4. Haklarınız',
                          'KVKK\'nın 11. maddesi kapsamındaki bilgi talep etme, düzeltme, silme ve itiraz haklarınızı uygulama destek kanalları üzerinden kullanabilirsiniz.',
                        ),
                      ],
                    ),
                    _buildLegalCard(
                      title: 'Sorumluluk Kabul ve Kullanım Koşulları',
                      sections: const [
                        (
                          '1. Profesyonel Destek Niteliğinde Değildir',
                          'DertBuddy bir paylaşım ve eşleşme platformudur; tıbbi, psikolojik, psikiyatrik veya hukuki danışmanlık yerine geçmez. Kendinize veya başkasına zarar verme ya da acil kriz durumlarında lütfen profesyonel sağlık ve acil yardım birimlerine başvurun.',
                        ),
                        (
                          '2. Hakaret, Tehdit Yasağı ve Kullanıcı Sorumluluğu',
                          'Platformu kullanırken herhangi bir şahsa veya kuruma hakaret etmeyeceğimi ve herhangi bir şahsı tehdit etmeyeceğimi kabul ve taahhüt ederim. Paylaştığım tüm gönderi, yorum ve mesajların hukuka ve saygı kurallarına uygunluğundan bizzat sorumluyum; taciz, nefret söylemi, tehdit veya kişisel veri ifşası yasaktır.',
                        ),
                        (
                          '3. Gizlilik ve Kullanıcı Davranışları',
                          'Anonim veya rumuzlu modda dahi kimliğimi ele verebilecek hassas bilgileri paylaşmamam gerektiğini biliyorum. Diğer kullanıcıların sohbet içeriklerini izinsiz kaydetme veya dış platformlarda paylaşma gibi eylemlerden platform doğrudan sorumlu değildir.',
                        ),
                        (
                          '4. Hizmet Sürekliliği ve Hesap Tedbirleri',
                          'Platform bakım, güncelleme veya teknik nedenlerle geçici kesintiler yaşayabilir. Hakaret, tehdit veya topluluk kurallarını ihlal eden içeriklerin kaldırılması ve hesapların kısıtlanması veya kapatılması hakkı saklıdır.',
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Alt Onay Kutuları ve Devam Butonu
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: DertBuddyColors.divider),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CheckboxListTile(
                      value: _kvkkAccepted,
                      onChanged: (val) {
                        setState(() {
                          _kvkkAccepted = val ?? false;
                        });
                      },
                      activeColor: DertBuddyColors.banner,
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'KVKK Aydınlatma Metni\'ni okudum ve anladım.',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF23222B),
                        ),
                      ),
                    ),
                    CheckboxListTile(
                      value: _disclaimerAccepted,
                      onChanged: (val) {
                        setState(() {
                          _disclaimerAccepted = val ?? false;
                        });
                      },
                      activeColor: DertBuddyColors.banner,
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Sorumluluk Kabul metnini okudum; herhangi bir şahsa veya kuruma hakaret etmeyeceğimi ve herhangi bir şahsı tehdit etmeyeceğimi kabul ediyorum.',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF23222B),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _canContinue ? _acceptAndContinue : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: DertBuddyColors.banner,
                          disabledBackgroundColor: DertBuddyColors.cardBorder,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Onayla ve Kayda Devam Et',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLegalCard({
    required String title,
    required List<(String heading, String body)> sections,
  }) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: DertBuddyColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF23222B),
                ),
              ),
              const SizedBox(height: 14),
              const Divider(height: 1, color: DertBuddyColors.divider),
              const SizedBox(height: 14),
              ...sections.map(
                (section) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        section.$1,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF4A4478),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        section.$2,
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.5,
                          color: Color(0xFF3A3945),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
