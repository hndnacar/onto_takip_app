import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:onko_takip_app/profilSayfasi.dart';
import 'package:onko_takip_app/tedaviTakipModül.dart';
import 'package:onko_takip_app/raporBelgeler.dart';
import 'package:onko_takip_app/ayniYolculuktayiz.dart';
import 'package:onko_takip_app/doktorTakvimi.dart';
import 'package:onko_takip_app/miniBilişselOyunlar.dart';
import 'package:onko_takip_app/googleMaps.dart';
import 'package:onko_takip_app/ana_sayfa.dart'; // Anasayfa importu eklendi
import 'package:intl/intl.dart';

class KemoRadyoSayfasi extends StatefulWidget {
  const KemoRadyoSayfasi({super.key});

  @override
  State<KemoRadyoSayfasi> createState() => _KemoRadyoSayfasiState();
}

class _KemoRadyoSayfasiState extends State<KemoRadyoSayfasi> {
  int _secilenIndeks = 0;
  final String _userId = FirebaseAuth.instance.currentUser?.uid ?? "anonim";

  final _baslikController = TextEditingController();
  final _notController = TextEditingController();
  final _doktorNotuController = TextEditingController();
  final _toplamKemoController = TextEditingController();
  final _toplamRadyoController = TextEditingController();

  // Çıkış Onay Diyaloğu
  Future<bool> _cikisOnayiSor() async {
    return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text("Çıkış Yap"),
            content: const Text("Uygulamadan çıkmak istediğinize emin misiniz?"),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("İptal")),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                child: const Text("Evet"),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _tedaviEkle(String tur, int mevcutBiten, int toplamHedef) async {
    int girilenKur = int.tryParse(_baslikController.text) ?? (mevcutBiten + 1);

    if (girilenKur > toplamHedef) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Hata: Maksimum $toplamHedef seans girebilirsiniz!"), backgroundColor: Colors.red),
      );
      return;
    }

    await FirebaseFirestore.instance
        .collection('kullanicilar')
        .doc(_userId)
        .collection('tedavi_gecmisi')
        .add({
      'baslik': "$girilenKur. Seans/Kür",
      'kurNo': girilenKur,
      'not': _notController.text,
      'doktorNotu': _doktorNotuController.text,
      'tur': tur,
      'tarih': DateFormat('dd.MM.yyyy').format(DateTime.now()),
      'kayitTarihi': FieldValue.serverTimestamp(),
    });

    _baslikController.clear();
    _notController.clear();
    _doktorNotuController.clear();
    if (mounted) Navigator.pop(context);
  }

  void _ayarlariGuncelle(int kemoHedef, int radyoHedef, DateTime randevu) {
    _toplamKemoController.text = kemoHedef.toString();
    _toplamRadyoController.text = radyoHedef.toString();
    DateTime secilenTarih = randevu;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text("Tedavi Hedefleri"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _toplamKemoController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Toplam Kemo Kür Sayısı", prefixIcon: Icon(Icons.opacity, color: Colors.pink)),
                ),
                TextField(
                  controller: _toplamRadyoController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Toplam Radyo Seans Sayısı", prefixIcon: Icon(Icons.bolt, color: Colors.blue)),
                ),
                const SizedBox(height: 20),
                ListTile(
                  title: const Text("Sonraki Randevu", style: TextStyle(fontSize: 14)),
                  subtitle: Text(DateFormat('dd MMMM yyyy').format(secilenTarih)),
                  trailing: const Icon(Icons.edit_calendar, color: Colors.deepPurple),
                  onTap: () async {
                    DateTime? pick = await showDatePicker(
                      context: context,
                      initialDate: secilenTarih,
                      firstDate: DateTime.now().subtract(const Duration(days: 30)),
                      lastDate: DateTime(2030),
                    );
                    if (pick != null) setDialogState(() => secilenTarih = pick);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("İptal")),
            ElevatedButton(
              onPressed: () async {
                await FirebaseFirestore.instance.collection('kullanicilar').doc(_userId).set({
                  'toplamKemo': int.tryParse(_toplamKemoController.text) ?? kemoHedef,
                  'toplamRadyo': int.tryParse(_toplamRadyoController.text) ?? radyoHedef,
                  'sonrakiKurTarihi': Timestamp.fromDate(secilenTarih),
                }, SetOptions(merge: true));
                if (mounted) Navigator.pop(context);
              },
              child: const Text("Güncelle"),
            ),
          ],
        ),
      ),
    );
  }

  void _yeniTedaviDialog(int bittiKemo, int bittiRadyo, int hedefKemo, int hedefRadyo) {
    String secilenTur = "Kemoterapi";
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text("Yeni Kayıt Ekle"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: secilenTur,
                  decoration: const InputDecoration(labelText: "Tedavi Türü"),
                  items: ["Kemoterapi", "Radyoterapi"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (val) => setDialogState(() => secilenTur = val!),
                ),
                TextField(
                  controller: _baslikController, 
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Kür/Seans Numarası",
                    hintText: "Örn: ${(secilenTur == "Kemoterapi" ? bittiKemo : bittiRadyo) + 1}",
                  ),
                ),
                TextField(controller: _notController, decoration: const InputDecoration(labelText: "Bugün nasıl hissediyorsun?")),
                TextField(controller: _doktorNotuController, decoration: const InputDecoration(labelText: "Bugün doktor ne dedi?")),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Vazgeç")),
            ElevatedButton(
              onPressed: () => _tedaviEkle(
                secilenTur, 
                secilenTur == "Kemoterapi" ? bittiKemo : bittiRadyo,
                secilenTur == "Kemoterapi" ? hedefKemo : hedefRadyo
              ),
              child: const Text("Kaydet"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final bool cikis = await _cikisOnayiSor();
        if (cikis && context.mounted) {
          Navigator.of(context).pop(); 
        }
      },
      child: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('kullanicilar').doc(_userId).snapshots(),
        builder: (context, userSnap) {
          var userData = userSnap.data?.data() as Map<String, dynamic>?;
          int hedefKemo = userData?['toplamKemo'] ?? 6;
          int hedefRadyo = userData?['toplamRadyo'] ?? 20;
          DateTime sonrakiTarih = (userData?['sonrakiKurTarihi'] as Timestamp?)?.toDate() ?? DateTime.now();

          return Scaffold(
            backgroundColor: const Color(0xFFF8F9FE),
            drawer: _buildAppDrawer(context),
            appBar: AppBar(
              title: const Text("Kemo & Radyo Takvimi", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple, fontSize: 18)),
              backgroundColor: Colors.white,
              elevation: 0,
              centerTitle: true,
              iconTheme: const IconThemeData(color: Colors.deepPurple),
              actions: [
                IconButton(icon: const Icon(Icons.tune), onPressed: () => _ayarlariGuncelle(hedefKemo, hedefRadyo, sonrakiTarih)),
              ],
            ),
            body: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('kullanicilar')
                  .doc(_userId)
                  .collection('tedavi_gecmisi')
                  .orderBy('kayitTarihi', descending: true)
                  .snapshots(),
              builder: (context, listSnap) {
                if (!listSnap.hasData) return const Center(child: CircularProgressIndicator());

                var tedaviler = listSnap.data!.docs;
                int bittiKemo = tedaviler.where((d) => d['tur'] == "Kemoterapi").length;
                int bittiRadyo = tedaviler.where((d) => d['tur'] == "Radyoterapi").length;

                final fark = sonrakiTarih.difference(DateTime.now());
                String kalanMetin = fark.isNegative ? "Tedavi Günü!" : "${fark.inDays}G : ${fark.inHours % 24}S";

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDoubleProgress(bittiKemo, hedefKemo, bittiRadyo, hedefRadyo),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(child: _buildSmallInfoCard("Kalan Süre", kalanMetin, Icons.timer, Colors.orange)),
                          const SizedBox(width: 15),
                          Expanded(child: _buildSmallInfoCard("Sıradaki", DateFormat('dd/MM').format(sonrakiTarih), Icons.calendar_today, Colors.blue)),
                        ],
                      ),
                      const SizedBox(height: 30),
                      const Text("Tedavi Geçmişi", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                      const SizedBox(height: 15),
                      if (tedaviler.isEmpty)
                        const Center(child: Padding(padding: EdgeInsets.all(40), child: Text("Henüz bir kayıt yok."))),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: tedaviler.length,
                        itemBuilder: (context, index) {
                          var doc = tedaviler[index];
                          return _tedaviKarti(
                            doc['baslik'],
                            doc['tarih'],
                            doc['not'],
                            doc.data().toString().contains('doktorNotu') ? doc['doktorNotu'] : "",
                            doc['tur']
                          );
                        },
                      ),
                      const SizedBox(height: 80),
                    ],
                  ),
                );
              },
            ),
            floatingActionButton: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('kullanicilar').doc(_userId).collection('tedavi_gecmisi').snapshots(),
              builder: (context, snap) {
                int bKemo = snap.hasData ? snap.data!.docs.where((d) => d['tur'] == "Kemoterapi").length : 0;
                int bRadyo = snap.hasData ? snap.data!.docs.where((d) => d['tur'] == "Radyoterapi").length : 0;
                return FloatingActionButton.extended(
                  onPressed: () => _yeniTedaviDialog(bKemo, bRadyo, hedefKemo, hedefRadyo),
                  backgroundColor: Colors.deepPurple,
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: const Text("Tedavi Ekle", style: TextStyle(color: Colors.white)),
                );
              }
            ),
            bottomNavigationBar: _buildBottomNav(),
          );
        },
      ),
    );
  }

  Widget _buildDoubleProgress(int bKemo, int hKemo, int bRadyo, int hRadyo) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        children: [
          _progRow("Kemoterapi", bKemo, hKemo, Colors.pink),
          const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider()),
          _progRow("Radyoterapi", bRadyo, hRadyo, Colors.blue),
        ],
      ),
    );
  }

  Widget _progRow(String title, int bitti, int hedef, Color color) {
    double yuzde = hedef > 0 ? (bitti / hedef).clamp(0.0, 1.0) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
            Text("%${(yuzde * 100).toInt()}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: yuzde, backgroundColor: color.withOpacity(0.1), color: color, minHeight: 8, borderRadius: BorderRadius.circular(10)),
        const SizedBox(height: 5),
        Text("$bitti / $hedef Seans Tamamlandı", style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildSmallInfoCard(String title, String val, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withOpacity(0.2))),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          Text(val, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _tedaviKarti(String baslik, String tarih, String not, String drNot, String tur) {
    bool isKemo = tur == "Kemoterapi";
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey.shade100)),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: isKemo ? Colors.pink.shade50 : Colors.blue.shade50,
          child: Icon(isKemo ? Icons.opacity : Icons.bolt, color: isKemo ? Colors.pink : Colors.blue),
        ),
        title: Text(baslik, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(tarih, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (not.isNotEmpty) _detailRow("Ruh Halim:", not, Icons.emoji_emotions_outlined),
                if (drNot.isNotEmpty) _detailRow("Doktor Notu:", drNot, Icons.assignment_ind_outlined),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _detailRow(String label, String text, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.deepPurple),
          const SizedBox(width: 8),
          Expanded(child: RichText(text: TextSpan(
            style: const TextStyle(color: Colors.black87, fontSize: 13),
            children: [
              TextSpan(text: "$label ", style: const TextStyle(fontWeight: FontWeight.bold)),
              TextSpan(text: text),
            ]
          ))),
        ],
      ),
    );
  }

  Widget _buildAppDrawer(BuildContext context) {
    return Drawer(
      child: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('kullanicilar').doc(_userId).snapshots(),
        builder: (context, snapshot) {
          String displayName = "Yükleniyor...";
          if (snapshot.hasData && snapshot.data!.exists) {
            var data = snapshot.data!.data() as Map<String, dynamic>;
            displayName = "${data['ad'] ?? ''} ${data['soyad'] ?? ''}".trim();
            if (displayName.isEmpty) displayName = "Kullanıcı";
          }

          return Column(
            children: [
              UserAccountsDrawerHeader(
                decoration: const BoxDecoration(color: Colors.deepPurple),
                currentAccountPicture: const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.person, size: 40, color: Colors.deepPurple)),
                accountName: Text(displayName, style: const TextStyle(fontWeight: FontWeight.bold)),
                accountEmail: Text(FirebaseAuth.instance.currentUser?.email ?? "Kullanıcı"),
              ),
              _yanMenuEleman(Icons.home, "Anasayfa", () {
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const AnaSayfa()), (route) => false);
              }),
              _yanMenuEleman(Icons.medical_services_outlined, "Tedavi Takip Modülü", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const TedaviTakipSayfasi()))),
              _yanMenuEleman(Icons.folder_shared_outlined, "Rapor & Belgeler", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RaporBelgelerSayfasi()))),
              _yanMenuEleman(Icons.people_alt_outlined, "Aynı Yolculuktayız", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AyniYolculuktayizSayfasi()))),
              _yanMenuEleman(Icons.event_note, "Doktor Takvimi", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const DoktorTakvimiSayfasi()))),
              _yanMenuEleman(Icons.videogame_asset_outlined, "Mini & Bilişsel Oyunlar", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MiniBiliselOyunlarSayfasi()))),
              _yanMenuEleman(Icons.map_outlined, "Google Maps", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const GoogleMapsSayfasi()))),
              const Spacer(), const Divider(),
              _yanMenuEleman(Icons.logout, "Çıkış Yap", () async {
                bool onay = await _cikisOnayiSor();
                if (onay) {
                  await FirebaseAuth.instance.signOut();
                  if (context.mounted) Navigator.pushNamedAndRemoveUntil(context, "/giris", (route) => false);
                }
              }, renk: Colors.redAccent),
              const SizedBox(height: 10),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _secilenIndeks,
      onTap: (index) { 
        if (index == 1) {
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const AnaSayfa()), (route) => false);
        } else if (index == 2) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ProfilSayfasi()));
        } 
      },
      selectedItemColor: Colors.deepPurple, unselectedItemColor: Colors.grey, type: BottomNavigationBarType.fixed,
      items: const [BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: "Kemo&Radyo"), BottomNavigationBarItem(icon: Icon(Icons.home), label: "Ana Sayfa"), BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profilim")],
    );
  }

  Widget _yanMenuEleman(IconData ikon, String baslik, VoidCallback onTap, {Color renk = Colors.black87}) {
    return ListTile(leading: Icon(ikon, color: renk), title: Text(baslik, style: TextStyle(color: renk, fontWeight: FontWeight.w500)), onTap: onTap);
  }
}