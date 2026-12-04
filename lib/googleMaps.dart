import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

import 'package:onko_takip_app/kemoradyo.dart';
import 'package:onko_takip_app/profilSayfasi.dart';
import 'package:onko_takip_app/tedaviTakipModül.dart';
import 'package:onko_takip_app/raporBelgeler.dart';
import 'package:onko_takip_app/ayniYolculuktayiz.dart';
import 'package:onko_takip_app/doktorTakvimi.dart';
import 'package:onko_takip_app/miniBilişselOyunlar.dart';
import 'package:onko_takip_app/ana_sayfa.dart';

class GoogleMapsSayfasi extends StatefulWidget {
  const GoogleMapsSayfasi({super.key});

  @override
  State<GoogleMapsSayfasi> createState() => _GoogleMapsSayfasiState();
}

class _GoogleMapsSayfasiState extends State<GoogleMapsSayfasi> {
  String get apiKey => dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '';
  GoogleMapController? mapController;
  int _secilenIndeks = 1;
  bool _yukleniyor = false;
  Set<Marker> _markers = {};
  String _aktifSehir = "İstanbul";
  String _kullaniciAdiSoyadi = "Yükleniyor...";

  // Türkiye'nin 81 İli Koordinat Listesi
  final Map<String, LatLng> _sehirVerileri = {
    "Adana": const LatLng(37.0000, 35.3213), "Adıyaman": const LatLng(37.7648, 38.2786),
    "Afyonkarahisar": const LatLng(38.7507, 30.5567), "Ağrı": const LatLng(39.7217, 43.0567),
    "Amasya": const LatLng(40.6484, 35.8358), "Ankara": const LatLng(39.9334, 32.8597),
    "Antalya": const LatLng(36.8969, 30.7133), "Artvin": const LatLng(41.1828, 41.8183),
    "Aydın": const LatLng(37.8560, 27.8416), "Balıkesir": const LatLng(39.6484, 27.8826),
    "Bilecik": const LatLng(40.1426, 29.9795), "Bingöl": const LatLng(38.8854, 40.4980),
    "Bitlis": const LatLng(38.4006, 42.1095), "Bolu": const LatLng(40.7350, 31.6061),
    "Burdur": const LatLng(37.7203, 30.2908), "Bursa": const LatLng(40.1885, 29.0610),
    "Çanakkale": const LatLng(40.1553, 26.4142), "Çankırı": const LatLng(40.6013, 33.6134),
    "Çorum": const LatLng(40.5506, 34.9556), "Denizli": const LatLng(37.7765, 29.0864),
    "Diyarbakır": const LatLng(37.9144, 40.2110), "Edirne": const LatLng(41.6768, 26.5570),
    "Elazığ": const LatLng(38.6810, 39.2264), "Erzincan": const LatLng(39.7500, 39.5000),
    "Erzurum": const LatLng(39.9000, 41.2700), "Eskişehir": const LatLng(39.7767, 30.5206),
    "Gaziantep": const LatLng(37.0662, 37.3833), "Giresun": const LatLng(40.9128, 38.3895),
    "Gümüşhane": const LatLng(40.4608, 39.4814), "Hakkari": const LatLng(37.5833, 43.7333),
    "Hatay": const LatLng(36.2023, 36.1613), "Isparta": const LatLng(37.7648, 30.5566),
    "Mersin": const LatLng(36.8121, 34.6415), "İstanbul": const LatLng(41.0082, 28.9784),
    "İzmir": const LatLng(38.4237, 27.1428), "Kars": const LatLng(40.6167, 43.1000),
    "Kastamonu": const LatLng(41.3887, 33.7827), "Kayseri": const LatLng(38.7312, 35.4787),
    "Kırklareli": const LatLng(41.7333, 27.2167), "Kırşehir": const LatLng(39.1425, 34.1709),
    "Kocaeli": const LatLng(40.8533, 29.8815), "Konya": const LatLng(37.8714, 32.4846),
    "Kütahya": const LatLng(39.4167, 29.9833), "Malatya": const LatLng(38.3552, 38.3093),
    "Manisa": const LatLng(38.6191, 27.4289), "Kahramanmaraş": const LatLng(37.5858, 36.9371),
    "Mardin": const LatLng(37.3122, 40.7350), "Muğla": const LatLng(37.2153, 28.3636),
    "Muş": const LatLng(38.9462, 41.7539), "Nevşehir": const LatLng(38.6244, 34.7144),
    "Niğde": const LatLng(37.9667, 34.6833), "Ordu": const LatLng(40.9839, 37.8764),
    "Rize": const LatLng(41.0201, 40.5234), "Sakarya": const LatLng(40.7569, 30.3789),
    "Samsun": const LatLng(41.2928, 36.3313), "Siirt": const LatLng(37.9333, 41.9433),
    "Sinop": const LatLng(42.0231, 35.1531), "Sivas": const LatLng(39.7477, 37.0179),
    "Tekirdağ": const LatLng(40.9833, 27.5167), "Tokat": const LatLng(40.3167, 36.5500),
    "Trabzon": const LatLng(41.0027, 39.7168), "Tunceli": const LatLng(39.1079, 39.5401),
    "Şanlıurfa": const LatLng(37.1591, 38.7969), "Uşak": const LatLng(38.6823, 29.4082),
    "Van": const LatLng(38.4891, 43.4089), "Yozgat": const LatLng(39.8181, 34.8147),
    "Zonguldak": const LatLng(41.4564, 31.7987), "Aksaray": const LatLng(38.3687, 34.0370),
    "Bayburt": const LatLng(40.2552, 40.2249), "Karaman": const LatLng(37.1759, 33.2287),
    "Kırıkkale": const LatLng(39.8468, 33.5153), "Batman": const LatLng(37.8812, 41.1351),
    "Şırnak": const LatLng(37.5164, 42.4611), "Bartın": const LatLng(41.6344, 32.3375),
    "Ardahan": const LatLng(41.1105, 42.7022), "Iğdır": const LatLng(39.9167, 44.0333),
    "Yalova": const LatLng(40.6551, 29.2769), "Karabük": const LatLng(41.2061, 32.6204),
    "Kilis": const LatLng(36.7184, 37.1212), "Osmaniye": const LatLng(37.0742, 36.2473),
    "Düzce": const LatLng(40.8413, 31.1551),
  };

  @override
  void initState() {
    super.initState();
    _kullaniciAyarlariniYukle();
  }

  Future<void> _kullaniciAyarlariniYukle() async {
    var userDoc = await FirebaseFirestore.instance
        .collection('kullanicilar')
        .doc(FirebaseAuth.instance.currentUser?.uid)
        .get();

    if (userDoc.exists) {
      String? dbSehir = userDoc.data()?['sehir'];
      String? ad = userDoc.data()?['ad'];
      String? soyad = userDoc.data()?['soyad'];

      setState(() {
        if (dbSehir != null && _sehirVerileri.containsKey(dbSehir)) {
          _aktifSehir = dbSehir;
        }
        _kullaniciAdiSoyadi = "${ad ?? ''} ${soyad ?? ''}".trim();
        if (_kullaniciAdiSoyadi.isEmpty) _kullaniciAdiSoyadi = "Kullanıcı";
      });
      _haritaOdakla(_sehirVerileri[_aktifSehir]!);
    }
  }

  Future<bool> _cikisOnayiSor() async {
    return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Çıkış Yap"),
            content: const Text("Uygulamadan çıkmak istediğinize emin misiniz?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text("İptal"),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text("Evet", style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _haritaOdakla(LatLng konum) {
    mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: konum, zoom: 13),
      ),
    );
  }

  Future<void> _birimleriniGoster(String tip) async {
    setState(() {
      _yukleniyor = true;
      _markers.clear();
    });

    LatLng merkez = _sehirVerileri[_aktifSehir]!;
    String type = tip == "Hastane" ? "hospital" : (tip == "Eczane" ? "pharmacy" : "doctor");

    final url = "https://maps.googleapis.com/maps/api/place/nearbysearch/json"
        "?location=${merkez.latitude},${merkez.longitude}"
        "&radius=20000"
        "&type=$type"
        "&key=$apiKey";

    try {
      final response = await http.get(Uri.parse(url));
      final data = json.decode(response.body);

      if (data["results"] != null) {
        Set<Marker> yeniMarkerlar = {};
        for (var place in data["results"]) {
          final lat = place["geometry"]["location"]["lat"];
          final lng = place["geometry"]["location"]["lng"];
          final isim = place["name"] ?? "Bilinmeyen";
          final adres = place["vicinity"] ?? "Adres bilgisi yok";

          double hue = tip == "Hastane"
              ? BitmapDescriptor.hueViolet
              : (tip == "Eczane" ? BitmapDescriptor.hueAzure : BitmapDescriptor.hueOrange);

          yeniMarkerlar.add(
            Marker(
              markerId: MarkerId("$isim$lat"),
              position: LatLng(lat, lng),
              icon: BitmapDescriptor.defaultMarkerWithHue(hue),
              infoWindow: InfoWindow(
                title: isim,
                snippet: adres,
                onTap: () => _randevuDetayPaneliniGoster(isim, adres, tip),
              ),
            ),
          );
        }
        setState(() => _markers = yeniMarkerlar);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Hata: $e")));
    }
    setState(() => _yukleniyor = false);
    _haritaOdakla(merkez);
  }

  void _randevuDetayPaneliniGoster(String isim, String adres, String tip) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: 320,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 60, height: 5, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(20)))),
              const SizedBox(height: 20),
              Text(isim, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
              const SizedBox(height: 20),
              Row(children: [const Icon(Icons.location_on, color: Colors.red), const SizedBox(width: 10), Expanded(child: Text(adres, style: const TextStyle(fontSize: 15)))]),
              const SizedBox(height: 15),
              Row(children: [const Icon(Icons.local_hospital, color: Colors.deepPurple), const SizedBox(width: 10), Text(tip, style: const TextStyle(fontWeight: FontWeight.w500))]),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.directions),
                  label: const Text("Yol Tarifi Al"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Google Maps yönlendirmesi hazırlanıyor...")));
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
    _haritaOdakla(_sehirVerileri[_aktifSehir]!);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final bool cikisYapilsinMi = await _cikisOnayiSor();
        if (cikisYapilsinMi && context.mounted) {
          await FirebaseAuth.instance.signOut();
          Navigator.pushNamedAndRemoveUntil(context, "/giris", (route) => false);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FE),
        drawer: _buildDrawer(context),
        appBar: AppBar(
          title: const Text("Sağlık Haritası", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.deepPurple),
          actions: [
            PopupMenuButton<String>(
              icon: const Icon(Icons.map_outlined),
              onSelected: (val) {
                setState(() {
                  _aktifSehir = val;
                  _markers.clear();
                });
                _haritaOdakla(_sehirVerileri[val]!);
              },
              itemBuilder: (context) {
                // Şehirleri alfabetik sıralayarak listeleme
                List<String> siraliSehirler = _sehirVerileri.keys.toList()..sort();
                return siraliSehirler.map((s) => PopupMenuItem(value: s, child: Text(s))).toList();
              },
            )
          ],
        ),
        body: Stack(
          children: [
            GoogleMap(
              onMapCreated: _onMapCreated,
              initialCameraPosition: CameraPosition(target: _sehirVerileri[_aktifSehir]!, zoom: 10),
              markers: _markers,
              myLocationEnabled: true,
              zoomControlsEnabled: false,
              buildingsEnabled: true,
              mapToolbarEnabled: true,
              compassEnabled: true,
              myLocationButtonEnabled: true,
            ),
            Positioned(
              top: 20,
              left: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _filterChip("Hastaneler", Icons.local_hospital, Colors.purple, () => _birimleriniGoster("Hastane")),
                      _filterChip("Doktorlar", Icons.person_search, Colors.orange, () => _birimleriniGoster("Doktor")),
                      _filterChip("Eczaneler", Icons.medication, Colors.blue, () => _birimleriniGoster("Eczane")),
                    ],
                  ),
                ),
              ),
            ),
            if (_yukleniyor) Container(color: Colors.black26, child: const Center(child: CircularProgressIndicator())),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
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
        ),
      ),
    );
  }

  Widget _filterChip(String label, IconData icon, Color color, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        avatar: Icon(icon, size: 16, color: color),
        label: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        backgroundColor: color.withOpacity(0.1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Colors.deepPurple),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, size: 40, color: Colors.deepPurple),
            ),
            accountName: Text(_kullaniciAdiSoyadi, style: const TextStyle(fontWeight: FontWeight.bold)),
            accountEmail: Text(FirebaseAuth.instance.currentUser?.email ?? "Kullanıcı"),
          ),
          _yanMenuEleman(Icons.home, "Anasayfa", () {
            Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const AnaSayfa()), (route) => false);
          }),
          _yanMenuEleman(Icons.medical_services_outlined, "Tedavi Takip Modülü", () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const TedaviTakipSayfasi()));
          }),
          _yanMenuEleman(Icons.folder_shared_outlined, "Rapor & Belgeler", () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const RaporBelgelerSayfasi()));
          }),
          _yanMenuEleman(Icons.people_alt_outlined, "Aynı Yolculuktayiz", () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const AyniYolculuktayizSayfasi()));
          }),
          _yanMenuEleman(Icons.event_note, "Doktor Takvimi", () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const DoktorTakvimiSayfasi()));
          }),
          _yanMenuEleman(Icons.videogame_asset_outlined, "Mini & Bilişsel Oyunlar", () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const MiniBiliselOyunlarSayfasi()));
          }),
          _yanMenuEleman(Icons.map_outlined, "Google Maps", () => Navigator.pop(context)),
          const Spacer(),
          const Divider(),
          _yanMenuEleman(Icons.logout, "Çıkış Yap", () async {
            bool onay = await _cikisOnayiSor();
            if (onay) {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(context, "/giris", (route) => false);
              }
            }
          }, renk: Colors.redAccent),
          const SizedBox(height: 10),
        ],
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
}