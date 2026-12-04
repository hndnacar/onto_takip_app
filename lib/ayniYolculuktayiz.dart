import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:onko_takip_app/kemoradyo.dart';
import 'package:onko_takip_app/profilSayfasi.dart';
import 'package:onko_takip_app/tedaviTakipModül.dart';
import 'package:onko_takip_app/raporBelgeler.dart';
import 'package:onko_takip_app/doktorTakvimi.dart';
import 'package:onko_takip_app/miniBilişselOyunlar.dart';
import 'package:onko_takip_app/googleMaps.dart';
import 'package:onko_takip_app/ana_sayfa.dart';

class AyniYolculuktayizSayfasi extends StatefulWidget {
  const AyniYolculuktayizSayfasi({super.key});

  @override
  State<AyniYolculuktayizSayfasi> createState() => _AyniYolculuktayizSayfasiState();
}

class _AyniYolculuktayizSayfasiState extends State<AyniYolculuktayizSayfasi> {
  int _secilenIndeks = 1;
  final String _uid = FirebaseAuth.instance.currentUser!.uid;

  final Stream<QuerySnapshot> _yolculukStream = FirebaseFirestore.instance
      .collection('anonim_hikayeler')
      .orderBy('tarih', descending: true)
      .snapshots();

  Future<bool> _cikisOnayiAl() async {
    return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text("Çıkış Yap"),
            content: const Text("Uygulamadan çıkış yapmak istediğinize emin misiniz?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text("Vazgeç"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                ),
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
          title: const Text(
            "Aynı Yolculuktayız",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple),
          ),
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.deepPurple),
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: _yolculukStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) return const Center(child: Text('Bir hata oluştu'));
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
            if (snapshot.data!.docs.isEmpty) {
              return const Center(child: Text("Henüz paylaşılan bir yolculuk yok."));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                var data = snapshot.data!.docs[index].data() as Map<String, dynamic>;

                return _buildYolculukKarti(
                  rumuz: "Anonim Savaşçı ${index + 1}",
                  // Yolculuk hikayesi anonim_hikayeler koleksiyonundaki 'yolculuk_hikayem' alanından geliyor
                  hikayeNotu: data['yolculuk_hikayem'] ?? "Yolculuk hikayesi henüz eklenmemiş.",
                  yas: data['yas']?.toString() ?? "--",
                  cinsiyet: data['cinsiyet'] ?? "Belirtilmedi",
                );
              },
            );
          },
        ),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }

  Widget _buildYolculukKarti({
    required String rumuz,
    required String hikayeNotu,
    required String yas,
    required String cinsiyet,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 2,
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: Colors.deepPurple.shade50,
          child: const Icon(Icons.shield_moon_outlined, color: Colors.deepPurple),
        ),
        title: Text(rumuz, style: const TextStyle(fontWeight: FontWeight.bold)),
        childrenPadding: const EdgeInsets.all(15),
        expandedAlignment: Alignment.topLeft,
        children: [
          const Divider(),
          Row(
            children: [
              _infoTag(Icons.cake, "$yas Yaş"),
              const SizedBox(width: 10),
              _infoTag(Icons.wc, cinsiyet),
            ],
          ),
          const SizedBox(height: 12),
          // Sadece Yolculuk Hikayem satırı bırakıldı
          _yolculukSatiri(Icons.history_edu, "Yolculuk Hikayem:", hikayeNotu),
          const SizedBox(height: 10),
          const Text(
            "* Bu bilgiler tamamen anonim olarak, diğer hastalara güç vermek amacıyla paylaşılmıştır.",
            style: TextStyle(fontSize: 10, color: Colors.grey, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _infoTag(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.deepPurple.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.deepPurple),
          const SizedBox(width: 5),
          Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _yolculukSatiri(IconData ikon, String baslik, String icerik) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ikon, size: 20, color: Colors.deepPurple.shade300),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(color: Colors.black87, fontSize: 14, height: 1.4),
                children: [
                  TextSpan(
                    text: "$baslik ",
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple),
                  ),
                  TextSpan(text: icerik),
                ],
              ),
            ),
          ),
        ],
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
              _yanMenuEleman(Icons.people_alt_outlined, "Aynı Yolculuktayız", () => Navigator.pop(context)),
              _yanMenuEleman(Icons.event_note, "Doktor Takvimi", () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const DoktorTakvimiSayfasi()));
              }),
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
        },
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
        if (index == 0) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const KemoRadyoSayfasi()));
        } else if (index == 1) {
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const AnaSayfa()), (route) => false);
        } else if (index == 2) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ProfilSayfasi()));
        }
      },
      selectedItemColor: Colors.deepPurple,
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: "Kemo&Radyo"),
        BottomNavigationBarItem(icon: Icon(Icons.home), label: "Ana Sayfa"),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profilim"),
      ],
    );
  }
}