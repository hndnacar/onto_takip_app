import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:onko_takip_app/kemoradyo.dart';
import 'package:onko_takip_app/profilSayfasi.dart';
import 'package:onko_takip_app/tedaviTakipModül.dart';
import 'package:onko_takip_app/raporBelgeler.dart';
import 'package:onko_takip_app/ayniYolculuktayiz.dart';
import 'package:onko_takip_app/miniBilişselOyunlar.dart';
import 'package:onko_takip_app/googleMaps.dart';
import 'package:onko_takip_app/ana_sayfa.dart';

class DoktorTakvimiSayfasi extends StatefulWidget {
  const DoktorTakvimiSayfasi({super.key});

  @override
  State<DoktorTakvimiSayfasi> createState() => _DoktorTakvimiSayfasiState();
}

class _DoktorTakvimiSayfasiState extends State<DoktorTakvimiSayfasi> {
  int _secilenIndeks = 1;
  DateTime _secilenGun = DateTime.now();
  final String _uid = FirebaseAuth.instance.currentUser!.uid;

  // --- ÇIKIŞ ONAY DİALOGU ---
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

  // --- FIRESTORE'A RANDEVU EKLEME ---
  Future<void> _randevuKaydet(String dr, String hastane, String saat) async {
    await FirebaseFirestore.instance
        .collection('kullanicilar')
        .doc(_uid)
        .collection('randevular')
        .add({
      "doktorAd": dr,
      "brans": "Genel Randevu",
      "hastane": hastane,
      "saat": saat,
      "tarih": Timestamp.fromDate(_secilenGun),
    });
  }

  // --- YENİ RANDEVU EKLEME DİALOGU ---
  void _randevuEkleDialog() {
    final TextEditingController drController = TextEditingController();
    final TextEditingController hastaneController = TextEditingController();
    final TextEditingController saatController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Randevu Planla"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: drController, decoration: const InputDecoration(hintText: "Doktor Adı")),
            TextField(controller: hastaneController, decoration: const InputDecoration(hintText: "Hastane")),
            TextField(controller: saatController, decoration: const InputDecoration(hintText: "Saat (Örn: 09:00)")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("İptal")),
          ElevatedButton(
            onPressed: () {
              if (drController.text.isNotEmpty) {
                _randevuKaydet(drController.text, hastaneController.text, saatController.text);
                Navigator.pop(context);
              }
            },
            child: const Text("Ekle"),
          ),
        ],
      ),
    );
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
        backgroundColor: const Color(0xFFF8F9FE),
        drawer: _buildDrawer(context),
        appBar: AppBar(
          title: const Text("Doktor Takvimi",
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.deepPurple),
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                ),
                child: Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: const ColorScheme.light(
                      primary: Colors.deepPurple,
                      onPrimary: Colors.white,
                      onSurface: Colors.black,
                    ),
                  ),
                  child: CalendarDatePicker(
                    initialDate: _secilenGun,
                    firstDate: DateTime(2024),
                    lastDate: DateTime(2030),
                    onDateChanged: (date) {
                      setState(() {
                        _secilenGun = date;
                      });
                    },
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 25.0),
                child: Row(
                  children: [
                    Icon(Icons.event_available, color: Colors.deepPurple, size: 20),
                    SizedBox(width: 10),
                    Text("Seçili Tarihteki Randevular",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
                  ],
                ),
              ),
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('kullanicilar')
                    .doc(_uid)
                    .collection('randevular')
                    .orderBy('saat')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) return const Center(child: Text("Bir hata oluştu"));
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data!.docs.where((doc) {
                    DateTime randevuTarihi = (doc['tarih'] as Timestamp).toDate();
                    return randevuTarihi.day == _secilenGun.day &&
                        randevuTarihi.month == _secilenGun.month &&
                        randevuTarihi.year == _secilenGun.year;
                  }).toList();

                  if (docs.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(40.0),
                      child: Text("Bu tarihte randevu bulunmuyor."),
                    );
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      var data = docs[index].data() as Map<String, dynamic>;
                      return _buildRandevuKarti(
                        doktorAd: data["doktorAd"] ?? "",
                        brans: data["brans"] ?? "",
                        hastane: data["hastane"] ?? "",
                        saat: data["saat"] ?? "",
                        tarih: "${_secilenGun.day}.${_secilenGun.month}.${_secilenGun.year}",
                        docId: docs[index].id,
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _randevuEkleDialog,
          backgroundColor: Colors.deepPurple,
          child: const Icon(Icons.add, color: Colors.white),
        ),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance.collection('kullanicilar').doc(_uid).snapshots(),
          builder: (context, snapshot) {
            String adSoyad = "Yükleniyor...";
            if (snapshot.hasData && snapshot.data!.exists) {
              var data = snapshot.data!.data() as Map<String, dynamic>;
              adSoyad = "${data['ad'] ?? ''} ${data['soyad'] ?? ''}";
            }

            return Column(
              children: [
                UserAccountsDrawerHeader(
                  decoration: const BoxDecoration(color: Colors.deepPurple),
                  currentAccountPicture: const CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, size: 40, color: Colors.deepPurple),
                  ),
                  accountName: Text(adSoyad, style: const TextStyle(fontWeight: FontWeight.bold)),
                  accountEmail: Text(FirebaseAuth.instance.currentUser?.email ?? "Kullanıcı"),
                ),
                _yanMenuEleman(Icons.home, "Anasayfa", () {
                  Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const AnaSayfa()), (route) => false);
                }),
                _yanMenuEleman(Icons.medical_services_outlined, "Tedavi Takip Modülü", () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const TedaviTakipSayfasi()));
                }),
                _yanMenuEleman(Icons.folder_shared_outlined, "Rapor & Belgeler", () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const RaporBelgelerSayfasi()));
                }),
                _yanMenuEleman(Icons.people_alt_outlined, "Aynı Yolculuktayız", () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const AyniYolculuktayizSayfasi()));
                }),
                _yanMenuEleman(Icons.event_note, "Doktor Takvimi", () => Navigator.pop(context)),
                _yanMenuEleman(Icons.videogame_asset_outlined, "Mini & Bilişsel Oyunlar", () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const MiniBiliselOyunlarSayfasi()));
                }),
                _yanMenuEleman(Icons.map_outlined, "Google Maps", () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const GoogleMapsSayfasi()));
                }),
                const Spacer(),
                const Divider(),
                _yanMenuEleman(Icons.logout, "Çıkış Yap", _cikisYap, renk: Colors.redAccent),
                const SizedBox(height: 10),
              ],
            );
          }
      ),
    );
  }

  Widget _yanMenuEleman(IconData ikon, String baslik, VoidCallback onTap, {Color renk = Colors.black87}) {
    return ListTile(
      leading: Icon(ikon, color: renk),
      title: Text(baslik, style: TextStyle(color: renk, fontWeight: FontWeight.w500)),
      onTap: onTap,
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _secilenIndeks,
      onTap: (index) {
        if (index == 1) {
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const AnaSayfa()), (route) => false);
        } else if (index == 0) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const KemoRadyoSayfasi()));
        } else if (index == 2) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ProfilSayfasi()));
        }
      },
      selectedItemColor: Colors.deepPurple,
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: "Kemo&Radyo"),
        BottomNavigationBarItem(icon: Icon(Icons.home), label: "Anasayfa"),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profilim"),
      ],
    );
  }

  Widget _buildRandevuKarti({
    required String doktorAd,
    required String brans,
    required String hastane,
    required String saat,
    required String tarih,
    required String docId,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.deepPurple.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.deepPurple.shade50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(saat, style: const TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(doktorAd, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                Text("$brans - $hastane", style: const TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 5),
                Text("Tarih: $tarih", style: const TextStyle(color: Colors.blueGrey, fontSize: 12, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () {
              FirebaseFirestore.instance
                  .collection('kullanicilar')
                  .doc(_uid)
                  .collection('randevular')
                  .doc(docId)
                  .delete();
            },
          ),
        ],
      ),
    );
  }
}