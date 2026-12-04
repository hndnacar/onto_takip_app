import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:onko_takip_app/kemoradyo.dart';
import 'package:onko_takip_app/tedaviTakipModül.dart';
import 'package:onko_takip_app/raporBelgeler.dart';
import 'package:onko_takip_app/ayniYolculuktayiz.dart';
import 'package:onko_takip_app/doktorTakvimi.dart';
import 'package:onko_takip_app/miniBilişselOyunlar.dart';
import 'package:onko_takip_app/googleMaps.dart';
import 'package:onko_takip_app/ana_sayfa.dart';

class ProfilSayfasi extends StatefulWidget {
  const ProfilSayfasi({super.key});

  @override
  State<ProfilSayfasi> createState() => _ProfilSayfasiState();
}

class _ProfilSayfasiState extends State<ProfilSayfasi> {
  int _secilenIndeks = 2;
  final user = FirebaseAuth.instance.currentUser;
  final String _yerelProfilResmi = 'assets/images/profil_resmi.png';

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

  Future<void> _veriyiGuncelle(String alanKey, dynamic yeniDeger, {Map<String, dynamic>? tumVeriler}) async {
    try {
      // 1. Kullanıcının kendi profil verisini güncelle
      await FirebaseFirestore.instance.collection("kullanicilar").doc(user?.uid).update({alanKey: yeniDeger});

      // 2. Eğer güncellenen alan "yolculukNotu" ise, anonim hikayeler koleksiyonuna kaydet
      if (alanKey == "yolculukNotu") {
        await FirebaseFirestore.instance.collection("anonim_hikayeler").doc(user?.uid).set({
          'uid': user?.uid,
          'yolculuk_hikayem': yeniDeger, // İstediğin üzere "yolculuk_hikayem" olarak güncellendi
          'tarih': FieldValue.serverTimestamp(),
          'yas': tumVeriler?['yas'] ?? "--",
          'cinsiyet': tumVeriler?['cinsiyet'] ?? "Belirtilmedi",
        }, SetOptions(merge: true)); 
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Bilgileriniz güncellendi."), behavior: SnackBarBehavior.floating),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Güncelleme başarısız oldu.")));
      }
    }
  }

  void _guncellemeDialogGoster(String baslik, String alanKey, String mevcutDeger, Map<String, dynamic> mevcutTumVeri, {int maxLines = 1}) {
    TextEditingController controller = TextEditingController(text: mevcutDeger);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("$baslik Güncelle"),
        content: TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: "Yeni değeri giriniz",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("İptal")),
          ElevatedButton(
            onPressed: () {
              _veriyiGuncelle(alanKey, controller.text.trim(), tumVeriler: mevcutTumVeri);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
            child: const Text("Güncelle"),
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
        final bool cikis = await _cikisOnayiSor();
        if (cikis && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FE),
        drawer: _buildAppDrawer(context),
        appBar: AppBar(
          title: const Text("Profilim", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.deepPurple),
        ),
        body: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance.collection("kullanicilar").doc(user?.uid).snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

            var veri = snapshot.data!.data() as Map<String, dynamic>? ?? {};
            String tamAd = "${veri['ad'] ?? ''} ${veri['soyad'] ?? ''}";
            String yolculukNotu = veri['yolculukNotu'] ?? "Henüz bir hikaye paylaşılmadı...";

            return SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 30),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.deepPurple.shade100, width: 3),
                          ),
                          child: CircleAvatar(
                            radius: 60,
                            backgroundColor: Colors.deepPurple.shade50,
                            backgroundImage: AssetImage(_yerelProfilResmi),
                          ),
                        ),
                        const SizedBox(height: 15),
                        Text(tamAd.trim().isEmpty ? "Kullanıcı" : tamAd, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        Text(user?.email ?? "", style: const TextStyle(color: Colors.grey, fontSize: 14)),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Kişisel Bilgiler", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
                        const SizedBox(height: 15),
                        _profilDetayKarti(Icons.person_outline, "Ad", veri['ad'] ?? "---", "ad", veri),
                        _profilDetayKarti(Icons.person_outline, "Soyad", veri['soyad'] ?? "---", "soyad", veri),
                        _profilDetayKarti(Icons.location_city, "Şehir", veri['sehir'] ?? "---", "sehir", veri),
                        _profilDetayKarti(Icons.cake, "Yaş", veri['yas'] ?? "---", "yas", veri),
                        const SizedBox(height: 30),
                        const Text("Yolculuk Hikayem ✨", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.deepPurple.shade400, Colors.deepPurple.shade700],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [BoxShadow(color: Colors.deepPurple.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))],
                          ),
                          child: Stack(
                            children: [
                              Positioned(right: -10, top: -10, child: Icon(Icons.format_quote, size: 80, color: Colors.white.withOpacity(0.1))),
                              Padding(
                                padding: const EdgeInsets.all(20.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(yolculukNotu, style: const TextStyle(color: Colors.white, fontSize: 15, fontStyle: FontStyle.italic, height: 1.5)),
                                    const SizedBox(height: 15),
                                    Align(
                                      alignment: Alignment.bottomRight,
                                      child: ElevatedButton.icon(
                                        onPressed: () => _guncellemeDialogGoster("Hikayemi", "yolculukNotu", yolculukNotu, veri, maxLines: 5),
                                        icon: const Icon(Icons.edit, size: 16),
                                        label: const Text("Hikayemi Güncelle"),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.white,
                                          foregroundColor: Colors.deepPurple,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }

  Widget _profilDetayKarti(IconData ikon, String baslik, String icerik, String alanKey, Map<String, dynamic> tumVeri) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.deepPurple.shade50, borderRadius: BorderRadius.circular(10)),
            child: Icon(ikon, color: Colors.deepPurple, size: 22),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(baslik, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                Text(icerik, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _guncellemeDialogGoster(baslik, alanKey, icerik, tumVeri),
            icon: const Icon(Icons.edit_note, color: Colors.blueGrey, size: 26),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _secilenIndeks,
      onTap: (index) {
        if (index == 1) {
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const AnaSayfa()), (route) => false);
        }
        if (index == 0) Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const KemoRadyoSayfasi()));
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

  Widget _buildAppDrawer(BuildContext context) {
    return Drawer(
      child: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection("kullanicilar").doc(user?.uid).snapshots(),
        builder: (context, snapshot) {
          String displayName = "Kullanıcı";
          if (snapshot.hasData && snapshot.data!.exists) {
            var data = snapshot.data!.data() as Map<String, dynamic>;
            displayName = "${data['ad'] ?? ''} ${data['soyad'] ?? ''}".trim();
            if (displayName.isEmpty) displayName = "Kullanıcı";
          }

          return Column(
            children: [
              UserAccountsDrawerHeader(
                decoration: const BoxDecoration(color: Colors.deepPurple),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.white,
                  backgroundImage: AssetImage(_yerelProfilResmi),
                ),
                accountName: Text(displayName, style: const TextStyle(fontWeight: FontWeight.bold)),
                accountEmail: Text(user?.email ?? ""),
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
              const Spacer(),
              const Divider(),
              _yanMenuEleman(Icons.logout, "Çıkış Yap", () async {
                bool onay = await _cikisOnayiSor();
                if (onay) {
                  await FirebaseAuth.instance.signOut();
                  if (context.mounted) Navigator.pushReplacementNamed(context, "/giris");
                }
              }, renk: Colors.redAccent),
              const SizedBox(height: 10),
            ],
          );
        },
      ),
    );
  }

  Widget _yanMenuEleman(IconData ikon, String baslik, VoidCallback onTap, {Color renk = Colors.black87}) {
    return ListTile(leading: Icon(ikon, color: renk), title: Text(baslik, style: TextStyle(color: renk, fontWeight: FontWeight.w500)), onTap: onTap);
  }
}