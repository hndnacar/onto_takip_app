import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:onko_takip_app/kemoradyo.dart';
import 'package:onko_takip_app/profilSayfasi.dart';
import 'package:onko_takip_app/tedaviTakipModül.dart';
import 'package:onko_takip_app/ayniYolculuktayiz.dart';
import 'package:onko_takip_app/doktorTakvimi.dart';
import 'package:onko_takip_app/miniBilişselOyunlar.dart';
import 'package:onko_takip_app/googleMaps.dart';
import 'package:onko_takip_app/ana_sayfa.dart';

class RaporBelgelerSayfasi extends StatefulWidget {
  const RaporBelgelerSayfasi({super.key});

  @override
  State<RaporBelgelerSayfasi> createState() => _RaporBelgelerSayfasiState();
}

class _RaporBelgelerSayfasiState extends State<RaporBelgelerSayfasi> {
  int _secilenIndeks = 1;
  int? _seciliRaporIndeks;
  bool _isAnalyzing = false;

  final String _uid = FirebaseAuth.instance.currentUser!.uid;
  final TextEditingController _raporAdiController = TextEditingController();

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

  // --- NLP ANALİZ MOTORU ---
  void _executeNlpPipeline(Map<String, dynamic> raporData) {
    String rawText = raporData['icerik'].toString().toLowerCase();
    List<String> tokens = rawText.split(RegExp(r'\s+|[.,!?;]'));
    
    List<String> metabolicEntities = ["metabolik", "fdg", "tutulum", "suv", "aktivite", "pet"];
    List<String> recoveryEntities = ["normal", "remi̇syon", "gerileme", "stabil", "küçülme"];
    List<String> criticalEntities = ["metastaz", "lezyon", "malign", "kitle", "şüpheli"];

    List<String> detectedMetabolic = tokens.where((t) => metabolicEntities.contains(t)).toSet().toList();
    List<String> detectedRecovery = tokens.where((t) => recoveryEntities.contains(t)).toSet().toList();
    List<String> detectedCritical = tokens.where((t) => criticalEntities.contains(t)).toSet().toList();

    String analizOzeti = "";
    List<String> onerilenSorular = [];

    if (detectedCritical.isNotEmpty) {
      analizOzeti = "NLP Analizi: Metinde kritik klinik varlıklar (${detectedCritical.join(', ')}) tespit edildi.";
      onerilenSorular = ["Bu kitle/lezyon boyutlarında bir değişim var mı?", "Biyopsi gerekecek mi?"];
    } else if (detectedMetabolic.isNotEmpty) {
      analizOzeti = "NLP Analizi: Hücresel aktivite terimleri (${detectedMetabolic.join(', ')}) yoğunlukta.";
      onerilenSorular = ["SUV max değerleri normal mi?", "Aktif tutulum bölgeleri ne durumda?"];
    } else if (detectedRecovery.isNotEmpty) {
      analizOzeti = "NLP Analizi: Pozitif klinik seyir belirteçleri (${detectedRecovery.join(', ')}) saptandı.";
      onerilenSorular = ["Beslenme planı değişmeli mi?", "Kontrol süreleri uzatılabilir mi?"];
    } else {
      analizOzeti = "NLP Analizi: Spesifik bir risk veya iyileşme grubu baskın değil.";
      onerilenSorular = ["Raporun ana sonucu nedir?", "Değerlerim normal mi?"];
    }
    _showNlpResultDialog(analizOzeti, onerilenSorular);
  }

  // --- PDF SEÇME VE OKUMA ---
  Future<void> _pdfSecVeOku() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );

    if (result != null) {
      setState(() => _isAnalyzing = true);
      try {
        final List<int> bytes = result.files.first.bytes ?? await File(result.files.first.path!).readAsBytes();
        final PdfDocument document = PdfDocument(inputBytes: bytes);
        String text = PdfTextExtractor(document).extractText();
        document.dispose();

        if (text.trim().isEmpty) throw "PDF metni okunamadı.";
        await _raporuKaydet(text);
        
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Belge NLP Veritabanına Eklendi.")));
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Hata: $e"), backgroundColor: Colors.red));
      } finally {
        setState(() => _isAnalyzing = false);
      }
    }
  }

  Future<void> _raporuKaydet(String extractedText) async {
    String etiket = extractedText.toLowerCase().contains("metabolik") ? "Metabolik Analiz" : "Genel Rapor";
    await FirebaseFirestore.instance.collection('raporlar').doc(_uid).collection('kullanici_raporlari').add({
      'ad': _raporAdiController.text.isEmpty ? "Rapor ${DateTime.now().hour}:${DateTime.now().minute}" : _raporAdiController.text,
      'icerik': extractedText,
      'sonuc': etiket,
      'tarih_str': "${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}",
      'tarih': FieldValue.serverTimestamp(),
    });
    _raporAdiController.clear();
  }

  void _showNlpResultDialog(String analiz, List<String> sorular) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(children: [Icon(Icons.psychology, color: Colors.deepPurple), SizedBox(width: 10), Text("NLP Çıkarımı")]),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Semantik Analiz Özeti:", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text(analiz, style: const TextStyle(fontSize: 13)),
              const SizedBox(height: 15),
              const Text("Doktora Sorulacak Sorular:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
              const SizedBox(height: 5),
              ...sorular.map((s) => Padding(padding: const EdgeInsets.symmetric(vertical: 4.0), child: Text("• $s", style: const TextStyle(fontSize: 12)))),
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("Kapat"))],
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
          title: const Text("Rapor & Belgeler", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.deepPurple),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _raporEkleDialog(context),
          backgroundColor: Colors.deepPurple,
          child: const Icon(Icons.picture_as_pdf, color: Colors.white),
        ),
        body: Column(
          children: [
            if (_isAnalyzing) const LinearProgressIndicator(color: Colors.deepPurple),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('raporlar').doc(_uid).collection('kullanici_raporlari').orderBy('tarih', descending: true).snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("Henüz rapor eklenmemiş."));

                  return ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: snapshot.data!.docs.length,
                    itemBuilder: (context, index) {
                      var data = snapshot.data!.docs[index].data() as Map<String, dynamic>;
                      bool isSelected = _seciliRaporIndeks == index;

                      return GestureDetector(
                        onTap: () => setState(() => _seciliRaporIndeks = index),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 15),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.deepPurple.shade50 : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: isSelected ? Colors.deepPurple : Colors.deepPurple.withOpacity(0.1)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(data['ad'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
                              const Divider(height: 20),
                              _raporSatiri("Tarih:", data['tarih_str']),
                              _raporSatiri("Sınıflandırma:", data['sonuc']),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _seciliRaporIndeks == null ? null : () {
                    FirebaseFirestore.instance.collection('raporlar').doc(_uid).collection('kullanici_raporlari').orderBy('tarih', descending: true).get().then((snap) {
                      _executeNlpPipeline(snap.docs[_seciliRaporIndeks!].data());
                    });
                  },
                  icon: const Icon(Icons.analytics_outlined),
                  label: const Text("BELGEYİ NLP İLE ÇÖZÜMLE"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }

  void _raporEkleDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Rapor Yükle"),
        content: TextField(controller: _raporAdiController, decoration: const InputDecoration(labelText: "Belge Adı")),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("İptal")),
          ElevatedButton(onPressed: () { Navigator.pop(context); _pdfSecVeOku(); }, child: const Text("PDF Seç")),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('kullanicilar').doc(_uid).snapshots(),
        builder: (context, snapshot) {
          String userName = "Yükleniyor...";
          if (snapshot.hasData && snapshot.data!.exists) {
            userName = snapshot.data!.get('ad') + " " + snapshot.data!.get('soyad');
          }

          return Column(
            children: [
              UserAccountsDrawerHeader(
                decoration: const BoxDecoration(color: Colors.deepPurple),
                currentAccountPicture: const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.person, size: 40, color: Colors.deepPurple)),
                accountName: Text(userName, style: const TextStyle(fontWeight: FontWeight.bold)),
                accountEmail: Text(FirebaseAuth.instance.currentUser?.email ?? "Kullanıcı"),
              ),
              _yanMenuEleman(Icons.home, "Anasayfa", () {
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const AnaSayfa()), (route) => false);
              }),
              _yanMenuEleman(Icons.medical_services_outlined, "Tedavi Takip Modülü", () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const TedaviTakipSayfasi()));
              }),
              _yanMenuEleman(Icons.folder_shared_outlined, "Rapor & Belgeler", () => Navigator.pop(context)),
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
          );
        },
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
        BottomNavigationBarItem(icon: Icon(Icons.home), label: "Ana Sayfa"),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profilim"),
      ],
    );
  }

  Widget _raporSatiri(String baslik, String deger) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black87, fontSize: 14),
          children: [
            TextSpan(text: "$baslik ", style: const TextStyle(fontWeight: FontWeight.bold)),
            TextSpan(text: deger),
          ],
        ),
      ),
    );
  }
}