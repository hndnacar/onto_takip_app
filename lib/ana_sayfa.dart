import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import 'dart:math';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

// Mevcut importlarını koru
import 'package:onko_takip_app/kemoradyo.dart';
import 'package:onko_takip_app/profilSayfasi.dart'; 
import 'package:onko_takip_app/tedaviTakipModül.dart';
import 'package:onko_takip_app/raporBelgeler.dart';
import 'package:onko_takip_app/ayniYolculuktayiz.dart';
import 'package:onko_takip_app/doktorTakvimi.dart';
import 'package:onko_takip_app/miniBilişselOyunlar.dart';
import 'package:onko_takip_app/googleMaps.dart';
import 'package:onko_takip_app/services/gemini_service.dart';

class AnaSayfa extends StatefulWidget {
  const AnaSayfa({super.key});

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> with TickerProviderStateMixin {
  int _secilenIndeks = 1;
  final String? _uid = FirebaseAuth.instance.currentUser?.uid;

  List<Map<String, dynamic>> _mesajlar = [
    {"sender": "ai", "text": "Merhaba, ben senin yol arkadaşınım. Bugün içinden geçenleri bana anlatmak ister misin? ✨"}
  ];

  bool _yukleniyor = false;

  final TextEditingController _duyguController = TextEditingController();
  final TextEditingController _pismanlikController = TextEditingController();
  final TextEditingController _zorDonemController = TextEditingController();

  late final Stream<DocumentSnapshot> _userStream = FirebaseFirestore.instance
      .collection('kullanicilar')
      .doc(_uid)
      .snapshots();

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('tr_TR', null);
  }

  // ÇIKIŞ ONAY DİALOGU
  Future<bool> _cikisOnayiAl() async {
    return await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Çıkış Yap"),
        content: const Text("Uygulamadan çıkış yapmak istediğinize emin misiniz?"),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text("Vazgeç")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text("Çıkış Yap"),
          ),
        ],
      ),
    ) ?? false;
  }

  Future<void> _cikisYap() async {
    bool onay = await _cikisOnayiAl();
    if (onay) {
      await FirebaseAuth.instance.signOut();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, "/giris", (route) => false);
      }
    }
  }

  Future<void> _gunlukNotKaydet() async {
    if (_pismanlikController.text.isEmpty && _zorDonemController.text.isEmpty) {
      _uyariGoster("Lütfen bir şeyler karalayın.");
      return;
    }
    try {
      await FirebaseFirestore.instance.collection("gunluk_notlar").add({
        "uid": _uid,
        "pismanliklar_iyilikler": _pismanlikController.text.trim(),
        "en_zor_donem": _zorDonemController.text.trim(),
        "tarih": FieldValue.serverTimestamp(),
      });
      _pismanlikController.clear();
      _zorDonemController.clear();
      _uyariGoster("Notların güvenle saklandı. ❤️");
    } catch (e) {
      _uyariGoster("Bir hata oluştu.");
    }
  }

  void _uyariGoster(String mesaj) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mesaj), behavior: SnackBarBehavior.floating));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final bool shouldPop = await _cikisOnayiAl();
        if (shouldPop && mounted) {
           await FirebaseAuth.instance.signOut();
           Navigator.pushNamedAndRemoveUntil(context, "/giris", (route) => false);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFF),
        drawer: _buildAppDrawer(context),
        appBar: AppBar(
          title: const Text("OnkoTakip+", style: TextStyle(fontWeight: FontWeight.w800, color: Colors.deepPurple, letterSpacing: 1)),
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.deepPurple),
        ),
        body: StreamBuilder<DocumentSnapshot>(
          stream: _userStream,
          builder: (context, snapshot) {
            String ad = "Kullanıcı";
            if (snapshot.hasData && snapshot.data!.exists) {
              ad = snapshot.data!['ad'] ?? "Kullanıcı";
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Merhaba, $ad ❤️", style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF2D3142))),
                  const Text("Birlikte daha güçlüyüz. Bugün nasılsın?", style: TextStyle(color: Colors.grey, fontSize: 16)),
                  const SizedBox(height: 25),

                  _buildSectionCard(
                    title: "Duygu Asistanı 🤖",
                    child: Column(
                      children: [
                        _buildChatMessages(),
                        const SizedBox(height: 15),
                        _buildModernEmojiSelector(),
                        const SizedBox(height: 15),
                        _buildMessageInputField(),
                        const SizedBox(height: 25),
                        const Align(alignment: Alignment.centerLeft, child: Text("Duygu Geçmişi 📜", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey, fontSize: 14))),
                        const SizedBox(height: 10),
                        _buildDuyguArsivi(),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  _buildSectionCard(
                    title: "Günlük Notlarım 📖",
                    child: Column(
                      children: [
                        _buildModernTextField(_pismanlikController, "Bugünkü İyilikler & Farkındalıklar", Icons.favorite_border),
                        const SizedBox(height: 12),
                        _buildModernTextField(_zorDonemController, "Seni Zorlayan Anlar", Icons.wb_sunny_outlined),
                        const SizedBox(height: 15),
                        _buildFullWidthButton("Notları Kalbine Kaydet", _gunlukNotKaydet),
                        const SizedBox(height: 25),
                        const Align(alignment: Alignment.centerLeft, child: Text("Notlar Geçmişi 🕰️", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey, fontSize: 14))),
                        const SizedBox(height: 10),
                        _buildNotlarGecmisi(),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  _buildSectionCard(
                    title: "Günün Enerjisi ✨",
                    color: Colors.deepPurple.shade50,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _actionIcon(Icons.air, "Nefes", () => _showNefesEgzersizi(context)),
                        _actionIcon(Icons.auto_awesome, "Olumlama", () => _showModernOlumlama(context)),
                        _actionIcon(Icons.psychology_outlined, "Görev", () => _showYaraticiGorev(context)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            );
          },
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _secilenIndeks,
          onTap: (index) {
            if (index == 0) Navigator.push(context, MaterialPageRoute(builder: (context) => const KemoRadyoSayfasi()));
            else if (index == 1) return; 
            else if (index == 2) Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfilSayfasi()));
          },
          selectedItemColor: Colors.deepPurple,
          unselectedItemColor: Colors.grey.shade400,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.calendar_month_rounded), label: "Kemo&Radyo"),
            BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: "Ana Sayfa"),
            BottomNavigationBarItem(icon: Icon(Icons.person_pin), label: "Profilim"),
          ],
        ),
      ),
    );
  }

  // --- YARDIMCI WIDGETLAR ---

  Widget _buildDuyguArsivi() {
    return SizedBox(
      height: 90,
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('duygular').where('uid', isEqualTo: _uid).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: LinearProgressIndicator());
          
          var docs = snapshot.data!.docs.toList();
          docs.sort((a, b) {
            var t1 = a['tarih'] as Timestamp?;
            var t2 = b['tarih'] as Timestamp?;
            if (t1 == null || t2 == null) return 0;
            return t2.compareTo(t1);
          });

          if (docs.isEmpty) return const Text("Henüz veri yok.", style: TextStyle(fontSize: 12, color: Colors.grey));
          
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: docs.length > 7 ? 7 : docs.length,
            itemBuilder: (context, index) {
              var data = docs[index].data() as Map<String, dynamic>;
              String mesaj = data['mesaj'] ?? "";
              Timestamp? t = data['tarih'] as Timestamp?;
              String gun = t != null ? DateFormat('E', 'tr_TR').format(t.toDate()) : "-";
              String emoji = mesaj.contains("😊") ? "😊" : mesaj.contains("😔") ? "😔" : mesaj.contains("😣") ? "😣" : "😴";
              
              return Container(
                margin: const EdgeInsets.only(right: 12),
                width: 60,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [Colors.white, Colors.deepPurple.shade50], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.deepPurple.withOpacity(0.1)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(gun, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
                    const SizedBox(height: 5),
                    Text(emoji, style: const TextStyle(fontSize: 22)),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildNotlarGecmisi() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('gunluk_notlar').where('uid', isEqualTo: _uid).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();
        
        var docs = snapshot.data!.docs.toList();
        docs.sort((a, b) {
          var t1 = a['tarih'] as Timestamp?;
          var t2 = b['tarih'] as Timestamp?;
          if (t1 == null || t2 == null) return 0;
          return t2.compareTo(t1);
        });

        if (docs.isEmpty) return const Text("Henüz not yok.", style: TextStyle(fontSize: 12, color: Colors.grey));

        return Column(
          children: docs.take(3).map((doc) {
            var data = doc.data() as Map<String, dynamic>;
            Timestamp? t = data['tarih'] as Timestamp?;
            String tarihString = t != null ? DateFormat('dd MMMM', 'tr_TR').format(t.toDate()) : "";
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.deepPurple.shade50, borderRadius: BorderRadius.circular(8)),
                    child: Text(tarihString, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
                  ),
                  const SizedBox(width: 15),
                  Expanded(child: Text(data['pismanliklar_iyilikler'] ?? "Not içeriği yok", maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13))),
                  const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildChatMessages() {
    return Container(
      height: 350,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15)],
      ),
      child: ListView.builder(
        itemCount: _mesajlar.length + (_yukleniyor ? 1 : 0),
        itemBuilder: (context, index) {
          if (_yukleniyor && index == _mesajlar.length) {
            return const Padding(
              padding: EdgeInsets.all(12),
              child: Row(children: [SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)), SizedBox(width: 10), Text("Düşünüyorum...", style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic))]),
            );
          }
          final mesaj = _mesajlar[index];
          final isUser = mesaj["sender"] == "user";

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (!isUser) const CircleAvatar(radius: 15, backgroundColor: Colors.deepPurple, child: Icon(Icons.face, size: 18, color: Colors.white)),
                const SizedBox(width: 8),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.deepPurple : Colors.grey.shade100,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(20),
                        topRight: const Radius.circular(20),
                        bottomLeft: Radius.circular(isUser ? 20 : 0),
                        bottomRight: Radius.circular(isUser ? 0 : 20),
                      ),
                    ),
                    child: Text(mesaj["text"], style: TextStyle(color: isUser ? Colors.white : Colors.black87, fontSize: 14, height: 1.4)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildModernEmojiSelector() {
    final emotions = [
      {"emoji": "😊", "label": "Mutlu", "color": Colors.orange},
      {"emoji": "😔", "label": "Üzgün", "color": Colors.blue},
      {"emoji": "😣", "label": "Stresli", "color": Colors.red},
      {"emoji": "😴", "label": "Yorgun", "color": Colors.purple},
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: emotions.map((e) {
        return GestureDetector(
          onTap: () => _duyguAnaliziGonder("Bugün kendimi ${e['label']} hissediyorum ${e['emoji']}"),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: (e['color'] as Color).withOpacity(0.1), shape: BoxShape.circle),
                child: Text(e['emoji'].toString(), style: const TextStyle(fontSize: 26)),
              ),
              const SizedBox(height: 4),
              Text(e['label'].toString(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMessageInputField() {
    return TextField(
      controller: _duyguController,
      decoration: InputDecoration(
        hintText: "Bana her şeyi anlatabilirsin...",
        suffixIcon: IconButton(icon: const Icon(Icons.send_rounded, color: Colors.deepPurple), onPressed: () => _duyguAnaliziGonder(_duyguController.text)),
        filled: true, fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
      ),
    );
  }

  Future<void> _duyguAnaliziGonder(String mesaj) async {
    if (mesaj.trim().isEmpty) return;
    setState(() {
      _mesajlar.add({"sender": "user", "text": mesaj});
      _yukleniyor = true;
    });
    _duyguController.clear();
    try {
      String cevap = await GeminiService.duyguAnalizEt(mesaj);
      await FirebaseFirestore.instance.collection("duygular").add({
        "uid": _uid, "mesaj": mesaj, "cevap": cevap, "tarih": FieldValue.serverTimestamp(),
      });
      if (mounted) {
        setState(() {
          _mesajlar.add({"sender": "ai", "text": cevap});
          _yukleniyor = false;
        });
      }
    } catch (e) {
      setState(() => _yukleniyor = false);
      _uyariGoster("Bağlantı hatası oluştu.");
    }
  }

  void _showModernOlumlama(BuildContext context) {
    List<String> list = [
      "Vücudumun her hücresi sağlıkla parlıyor.",
      "Bu süreçten daha bilge ve güçlü çıkıyorum.",
      "Bugün huzuru ve iyileşmeyi seçiyorum.",
      "Zorluklar beni eğebilir ama asla kıramaz.",
    ];
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.auto_awesome, color: Colors.orange, size: 50),
              const SizedBox(height: 20),
              Text(list[Random().nextInt(list.length)], textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 20),
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("İçselleştirdim"))
            ],
          ),
        ),
      ),
    );
  }

  void _showYaraticiGorev(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Küçük Bir Görev"),
        content: const Text("Şu an etrafında gördüğün 3 mavi nesneye odaklan ve renk tonlarını fark et."),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("Tamam"))],
      ),
    );
  }

  void _showNefesEgzersizi(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Derin Nefes Al", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            _BreathCircle(),
            const SizedBox(height: 20),
            const Text("Daire büyürken nefes al, küçülürken ver."),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("Bitir"))],
      ),
    );
  }

  Widget _buildModernTextField(TextEditingController controller, String label, IconData icon) {
    return TextField(
      controller: controller,
      maxLines: 2,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.deepPurple),
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.grey.shade200)),
      ),
    );
  }

  Widget _buildFullWidthButton(String label, VoidCallback onPressed) {
    return SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: onPressed, style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))), child: Text(label)));
  }

  Widget _buildSectionCard({required String title, required Widget child, Color color = Colors.white}) {
    return Container(
      width: double.infinity, padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(25), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepPurple)), const SizedBox(height: 15), child]),
    );
  }

  Widget _actionIcon(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(children: [
        Container(padding: const EdgeInsets.all(12), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: Icon(icon, color: Colors.deepPurple)),
        const SizedBox(height: 8), Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    );
  }

  // --- YAN MENÜ (DRAWER) GÜNCEL ---
  Widget _buildAppDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          StreamBuilder<DocumentSnapshot>(
            stream: _userStream,
            builder: (context, snapshot) {
              String adSoyad = "Yükleniyor...";
              if (snapshot.hasData && snapshot.data!.exists) {
                var data = snapshot.data!.data() as Map<String, dynamic>;
                adSoyad = "${data['ad'] ?? ''} ${data['soyad'] ?? ''}".trim();
                if (adSoyad.isEmpty) adSoyad = "Kullanıcı";
              }

              return UserAccountsDrawerHeader(
                decoration: const BoxDecoration(color: Colors.deepPurple),
                currentAccountPicture: const CircleAvatar(
                  backgroundColor: Colors.white, 
                  child: Icon(Icons.person, color: Colors.deepPurple, size: 40)
                ),
                accountName: Text(adSoyad, style: const TextStyle(fontWeight: FontWeight.bold)),
                accountEmail: Text(FirebaseAuth.instance.currentUser?.email ?? ""),
              );
            }
          ),
          _yanMenuEleman(Icons.home, "Anasayfa", () => Navigator.pop(context)),
          _yanMenuEleman(Icons.medical_services_outlined, "Tedavi Takip Modülü", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const TedaviTakipSayfasi()))),
          _yanMenuEleman(Icons.folder_shared_outlined, "Rapor & Belgeler", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RaporBelgelerSayfasi()))),
          _yanMenuEleman(Icons.people_alt_outlined, "Aynı Yolculuktayız", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AyniYolculuktayizSayfasi()))),
          _yanMenuEleman(Icons.event_note, "Doktor Takvimi", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const DoktorTakvimiSayfasi()))),
          _yanMenuEleman(Icons.videogame_asset_outlined, "Mini & Bilişsel Oyunlar", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MiniBiliselOyunlarSayfasi()))),
          _yanMenuEleman(Icons.map_outlined, "Google Maps", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const GoogleMapsSayfasi()))),
          const Spacer(),
          const Divider(),
          _yanMenuEleman(Icons.logout, "Çıkış Yap", _cikisYap, renk: Colors.redAccent),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _yanMenuEleman(IconData ikon, String baslik, VoidCallback onTap, {Color renk = Colors.black87}) {
    return ListTile(leading: Icon(ikon, color: renk), title: Text(baslik, style: TextStyle(color: renk, fontWeight: FontWeight.w500)), onTap: onTap);
  }
}

// NEFES EGZERSİZİ YARDIMCI CLASS
class _BreathCircle extends StatefulWidget {
  @override
  State<_BreathCircle> createState() => _BreathCircleState();
}

class _BreathCircleState extends State<_BreathCircle> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);
    _animation = Tween<double>(begin: 1.0, end: 2.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: 100 * _animation.value, height: 100 * _animation.value,
          decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.deepPurple.withOpacity(0.3), border: Border.all(color: Colors.deepPurple, width: 2)),
          child: const Center(child: Icon(Icons.favorite, color: Colors.deepPurple)),
        );
      },
    );
  }
}