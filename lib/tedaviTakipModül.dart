import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

// Importlar
import 'package:onko_takip_app/kemoradyo.dart';
import 'package:onko_takip_app/profilSayfasi.dart';
import 'package:onko_takip_app/raporBelgeler.dart';
import 'package:onko_takip_app/ayniYolculuktayiz.dart';
import 'package:onko_takip_app/doktorTakvimi.dart';
import 'package:onko_takip_app/miniBilişselOyunlar.dart';
import 'package:onko_takip_app/googleMaps.dart';
import 'package:onko_takip_app/ana_sayfa.dart'; 

class TedaviTakipSayfasi extends StatefulWidget {
  const TedaviTakipSayfasi({super.key});

  @override
  State<TedaviTakipSayfasi> createState() => _TedaviTakipSayfasiState();
}

class _TedaviTakipSayfasiState extends State<TedaviTakipSayfasi> {
  int _secilenIndeks = 1; 
  final String _uid = FirebaseAuth.instance.currentUser!.uid;

  // --- Çıkış Onay Dialogu ---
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

  // --- Veri Kaydetme Fonksiyonu ---
  Future<void> _veriyiKaydet(String fieldName, String value, String collectionName) async {
    final docRef = FirebaseFirestore.instance.collection('tedavi_takip').doc(_uid);
    await docRef.set({fieldName: value, 'son_guncelleme': FieldValue.serverTimestamp()}, SetOptions(merge: true));
    await docRef.collection(collectionName).add({
      'deger': value,
      'tarih': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _veriyiSil(String collectionName, String docId) async {
    await FirebaseFirestore.instance
        .collection('tedavi_takip').doc(_uid)
        .collection(collectionName).doc(docId).delete();
  }

  // --- UI Bileşenleri (Dialoglar) ---
  void _showAddDialog(String title, String fieldName, String collectionName, {TextInputType keyboardType = TextInputType.text}) {
    TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("$title Güncelle"),
        content: TextField(
          controller: controller, 
          keyboardType: keyboardType,
          decoration: InputDecoration(hintText: "$title giriniz...", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("İptal")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
            onPressed: () async {
              if (controller.text.trim().isNotEmpty) {
                await _veriyiKaydet(fieldName, controller.text.trim(), collectionName);
                if (mounted) Navigator.pop(context);
              }
            },
            child: const Text("Kaydet"),
          )
        ],
      ),
    );
  }

  void _showHistoryList(String title, String collectionName) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
              const SizedBox(height: 15),
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
              const Divider(),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('tedavi_takip').doc(_uid).collection(collectionName)
                      .orderBy('tarih', descending: true).snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                    var docs = snapshot.data!.docs;
                    if (docs.isEmpty) return const Center(child: Text("Henüz bir kayıt bulunmuyor."));
                    
                    return ListView.builder(
                      controller: scrollController,
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        var doc = docs[index];
                        DateTime? t = (doc['tarih'] as Timestamp?)?.toDate();
                        return ListTile(
                          leading: const CircleAvatar(backgroundColor: Colors.deepPurple, child: Icon(Icons.history, size: 20, color: Colors.white)),
                          title: Text(doc['deger'], style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(t != null ? DateFormat('dd/MM/yyyy HH:mm').format(t) : "İşleniyor..."),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                            onPressed: () => _veriyiSil(collectionName, doc.id),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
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
          title: const Text("Tedavi Takip Modülü", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
          backgroundColor: Colors.white, centerTitle: true, elevation: 0,
          iconTheme: const IconThemeData(color: Colors.deepPurple),
        ),
        body: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance.collection('tedavi_takip').doc(_uid).snapshots(),
          builder: (context, snapshot) {
            var data = snapshot.data?.data() as Map<String, dynamic>? ?? {};

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildInfoCard(
                    title: "Klinik Bilgiler",
                    icon: Icons.local_hospital,
                    children: [
                      _buildHistoryRow("Kanser Türü", data['kanserTuru'] ?? "Girilmemiş", "kanserTuru", "kanser_gecmisi"),
                      _buildHistoryRow("Hastalık Evresi", data['suankiEvre'] ?? "Girilmemiş", "suankiEvre", "evre_gecmisi"),
                      _buildHistoryRow("Tedavi Protokolü", data['tedaviTuru'] ?? "Belirlenmemiş", "tedaviTuru", "tur_gecmisi"),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildInfoCard(
                    title: "Fiziksel Parametreler",
                    icon: Icons.monitor_weight_outlined,
                    children: [
                      _buildHistoryRow("Vücut Ağırlığı (kg)", data['kilo'] ?? "--", "kilo", "kilo_takibi", keyboardType: TextInputType.number),
                      _buildHistoryRow("Su Tüketimi (Litre)", data['su'] ?? "--", "su", "su_takibi", keyboardType: TextInputType.number),
                      _buildHistoryRow("İştah Durumu", data['istah'] ?? "Normal", "istah", "istah_takibi"),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildActionCard(
                    title: "İlaç Rehberim",
                    subtitle: "Kullanılan tüm ilaçların listesi",
                    icon: Icons.medication,
                    onTap: () => _showHistoryList("İlaç Geçmişi", "ilac_gecmisi"),
                    onEditTap: () => _showAddDialog("Yeni İlaç", "son_ilac", "ilac_gecmisi"),
                  ),
                  const SizedBox(height: 12),
                  _buildActionCard(
                    title: "Yan Etki & Semptom",
                    subtitle: "Bulantı, halsizlik vb. kayıtlar",
                    icon: Icons.coronavirus_outlined,
                    color: Colors.orange.shade50, iconColor: Colors.orange,
                    onTap: () => _showHistoryList("Semptom Kayıtları", "yan_etki_gecmisi"),
                    onEditTap: () => _showAddDialog("Semptom", "son_yan_etki", "yan_etki_gecmisi"),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            );
          },
        ),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }

  // --- Tasarım Widgetları ---

  Widget _buildInfoCard({required String title, required IconData icon, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(color: Colors.deepPurple.withOpacity(0.05), borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
            child: Row(
              children: [
                Icon(icon, size: 20, color: Colors.deepPurple),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple, fontSize: 15)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryRow(String label, String value, String field, String col, {TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.w500))),
          Row(
            children: [
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(width: 4),
              IconButton(visualDensity: VisualDensity.compact, icon: const Icon(Icons.history, size: 20, color: Colors.blueGrey), onPressed: () => _showHistoryList(label, col)),
              IconButton(visualDensity: VisualDensity.compact, icon: const Icon(Icons.edit_note, size: 22, color: Colors.deepPurple), onPressed: () => _showAddDialog(label, field, col, keyboardType: keyboardType)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard({required String title, required String subtitle, required IconData icon, required VoidCallback onTap, required VoidCallback onEditTap, Color color = Colors.white, Color iconColor = Colors.deepPurple}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color, 
          borderRadius: BorderRadius.circular(20), 
          border: Border.all(color: Colors.deepPurple.withOpacity(0.1)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)]
        ),
        child: Row(
          children: [
            CircleAvatar(radius: 25, backgroundColor: iconColor.withOpacity(0.1), child: Icon(icon, color: iconColor, size: 30)),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                ],
              ),
            ),
            IconButton(icon: const Icon(Icons.add_box_rounded, color: Colors.deepPurple, size: 28), onPressed: onEditTap),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance.collection('kullanicilar').doc(_uid).snapshots(),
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
                  child: Icon(Icons.person, size: 40, color: Colors.deepPurple)
                ),
                accountName: Text(adSoyad, style: const TextStyle(fontWeight: FontWeight.bold)),
                accountEmail: Text(FirebaseAuth.instance.currentUser?.email ?? ""),
              );
            }
          ),
          _yanMenuEleman(Icons.home, "Anasayfa", () {
            Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const AnaSayfa()), (route) => false);
          }),
          _yanMenuEleman(Icons.medical_services_outlined, "Tedavi Takip Modülü", () => Navigator.pop(context)),
          _yanMenuEleman(Icons.folder_shared_outlined, "Rapor & Belgeler", () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (context) => const RaporBelgelerSayfasi()));
          }),
          _yanMenuEleman(Icons.people_alt_outlined, "Aynı Yolculuktayız", () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (context) => const AyniYolculuktayizSayfasi()));
          }),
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
          _yanMenuEleman(Icons.logout, "Çıkış Yap", () async {
            bool onay = await _cikisOnayiAl();
            if (onay) {
              await FirebaseAuth.instance.signOut();
              if (mounted) Navigator.pushNamedAndRemoveUntil(context, "/giris", (route) => false);
            }
          }, renk: Colors.redAccent),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _yanMenuEleman(IconData ikon, String baslik, VoidCallback onTap, {Color renk = Colors.black87}) {
    return ListTile(leading: Icon(ikon, color: renk), title: Text(baslik, style: TextStyle(color: renk, fontWeight: FontWeight.w500)), onTap: onTap);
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
      selectedItemColor: Colors.deepPurple, unselectedItemColor: Colors.grey, type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: "Kemo&Radyo"),
        BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: "Ana Sayfa"),
        BottomNavigationBarItem(icon: Icon(Icons.person_pin), label: "Profilim"),
      ],
    );
  }
}