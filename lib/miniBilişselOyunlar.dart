import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import 'dart:math';
import 'package:onko_takip_app/kemoradyo.dart';
import 'package:onko_takip_app/profilSayfasi.dart';
import 'package:onko_takip_app/tedaviTakipModül.dart';
import 'package:onko_takip_app/raporBelgeler.dart';
import 'package:onko_takip_app/ayniYolculuktayiz.dart';
import 'package:onko_takip_app/doktorTakvimi.dart';
import 'package:onko_takip_app/googleMaps.dart';
import 'package:onko_takip_app/ana_sayfa.dart';

class MiniBiliselOyunlarSayfasi extends StatefulWidget {
  const MiniBiliselOyunlarSayfasi({super.key});

  @override
  State<MiniBiliselOyunlarSayfasi> createState() => _MiniBiliselOyunlarSayfasiState();
}

class _MiniBiliselOyunlarSayfasiState extends State<MiniBiliselOyunlarSayfasi> {
  int _secilenIndeks = 1;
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
          title: const Text("Eğlence Vakti",
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.deepPurple),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Zihnini Dinç Tut 🧠", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 10),
              const Text("Bilişsel egzersizler yaparak odaklanmanı artırabilirsin.", style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 30),

              _oyunButonu("Hafıza Oyunu", Icons.psychology, Colors.orange, () => _oyunuBaslatDialog(context, "Hafıza Oyunu", "Kartları aklında tut ve eşlerini bul! Yanlış deneme hakkın kısıtlıdır.", const HafizaOyunu())),
              _oyunButonu("Dikkat Testi", Icons.remove_red_eye_outlined, Colors.blue, () => _oyunuBaslatDialog(context, "Dikkat Testi", "Farklı olan rengi 30 saniye içinde kaç kez bulabilirsin?", const DikkatTesti())),
              _oyunButonu("Kelime Egzersizi", Icons.abc, Colors.green, () => _oyunuBaslatDialog(context, "Kelime Egzersizi", "Karışık harflerden anlamlı kelimeyi tahmin et!", const KelimeEgzersizi())),
              _oyunButonu("Mit mi Gerçek mi?", Icons.question_mark_rounded, Colors.pink, () => _oyunuBaslatDialog(context, "Mit mi Gerçek mi?", "Onkoloji hakkındaki doğru bilinen yanlışları test et!", const MitGercekOyunu())),
              _oyunButonu("Hız Testi", Icons.speed, Colors.purple, () => _oyunuBaslatDialog(context, "Hız Testi", "Ekran YEŞİL olduğunda en hızlı şekilde dokun!", const HizTesti())),
            ],
          ),
        ),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }

  void _oyunuBaslatDialog(BuildContext context, String baslik, String aciklama, Widget oyunSayfasi) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(baslik),
        content: Text(aciklama),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Vazgeç")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => oyunSayfasi));
            },
            child: const Text("BAŞLA"),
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
                currentAccountPicture: const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.person, size: 40, color: Colors.deepPurple)),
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
              _yanMenuEleman(Icons.event_note, "Doktor Takvimi", () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const DoktorTakvimiSayfasi()));
              }),
              _yanMenuEleman(Icons.videogame_asset_outlined, "Mini & Bilişsel Oyunlar", () => Navigator.pop(context)),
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

  Widget _yanMenuEleman(IconData ikon, String baslik, VoidCallback onTap, {Color renk = Colors.black87}) {
    return ListTile(leading: Icon(ikon, color: renk), title: Text(baslik, style: TextStyle(color: renk, fontWeight: FontWeight.w500)), onTap: onTap);
  }

  Widget _oyunButonu(String baslik, IconData ikon, Color renk, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
            border: Border.all(color: renk.withOpacity(0.2), width: 1),
          ),
          child: Row(
            children: [
              Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: renk.withOpacity(0.1), borderRadius: BorderRadius.circular(15)), child: Icon(ikon, color: renk, size: 30)),
              const SizedBox(width: 20),
              Expanded(child: Text(baslik, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87))),
              const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// OYUN SINIFLARI (HAFIZA, DIKKAT, KELİME, MİT, HIZ)
// ==========================================

// 1. HAFIZA OYUNU
class HafizaOyunu extends StatefulWidget {
  const HafizaOyunu({super.key});
  @override
  State<HafizaOyunu> createState() => _HafizaOyunuState();
}

class _HafizaOyunuState extends State<HafizaOyunu> {
  final List<String> _data = ["🍎", "🍎", "🍌", "🍌", "🍇", "🍇", "🍒", "🍒", "🥝", "🥝", "🍍", "🍍"];
  List<bool> _flipped = List.filled(12, false);
  List<int> _selectedIndex = [];
  int _score = 0;
  int _tries = 15;
  bool _isGameOver = false;

  @override
  void initState() {
    super.initState();
    _data.shuffle();
  }

  void _onTap(int index) {
    if (_flipped[index] || _selectedIndex.length >= 2 || _tries <= 0 || _isGameOver) return;

    setState(() {
      _flipped[index] = true;
      _selectedIndex.add(index);
    });

    if (_selectedIndex.length == 2) {
      if (_data[_selectedIndex[0]] == _data[_selectedIndex[1]]) {
        _score += 10;
        _selectedIndex.clear();
        if (!_flipped.contains(false)) _gameOver("Tebrikler! Hepsini buldun. 🏆");
      } else {
        setState(() => _tries--);
        if (_tries <= 0) {
           _gameOver("Maalesef hakkın bitti! 😔");
           return;
        }
        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted) {
            setState(() {
              _flipped[_selectedIndex[0]] = false;
              _flipped[_selectedIndex[1]] = false;
              _selectedIndex.clear();
            });
          }
        });
      }
    }
  }

  void _gameOver(String msg) {
    _isGameOver = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(msg),
        content: Text("Toplam Puanın: $_score"),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text("Menüye Dön"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Puan: $_score | Hak: $_tries"), centerTitle: true),
      body: GridView.builder(
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10),
        itemCount: 12,
        itemBuilder: (context, i) => InkWell(
          onTap: () => _onTap(i),
          child: Container(
            decoration: BoxDecoration(
              color: _flipped[i] ? Colors.white : Colors.deepPurple,
              borderRadius: BorderRadius.circular(15),
              border: _flipped[i] ? Border.all(color: Colors.deepPurple) : null,
            ),
            child: Center(child: Text(_flipped[i] ? _data[i] : "?", style: const TextStyle(fontSize: 30, color: Colors.white))),
          ),
        ),
      ),
    );
  }
}

// 2. DIKKAT TESTI
class DikkatTesti extends StatefulWidget {
  const DikkatTesti({super.key});
  @override
  State<DikkatTesti> createState() => _DikkatTestiState();
}

class _DikkatTestiState extends State<DikkatTesti> {
  int _score = 0;
  int _targetIndex = Random().nextInt(16);
  int _timeLeft = 30;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timeLeft > 0) {
        setState(() => _timeLeft--);
      } else {
        _timer?.cancel();
        _endGame();
      }
    });
  }

  void _nextLevel() {
    setState(() {
      _score++;
      _targetIndex = Random().nextInt(16);
    });
  }

  void _endGame() {
    showDialog(context: context, barrierDismissible: false, builder: (c) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text("Süre Bitti! ⏰"),
      content: Text("Harika bir iş çıkardın! Skorun: $_score"),
      actions: [ElevatedButton(onPressed: () { Navigator.pop(context); Navigator.pop(context); }, child: const Text("Tamam"))],
    ));
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Skor: $_score | Süre: $_timeLeft"), centerTitle: true),
      body: Center(
        child: Wrap(
          spacing: 10, runSpacing: 10,
          children: List.generate(16, (i) => InkWell(
            onTap: () => i == _targetIndex ? _nextLevel() : null,
            child: Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(i == _targetIndex ? 0.7 : 1.0),
                borderRadius: BorderRadius.circular(10)
              ),
            ),
          )),
        ),
      ),
    );
  }
}

// 3. KELİME EGZERSİZİ
class KelimeEgzersizi extends StatefulWidget {
  const KelimeEgzersizi({super.key});
  @override
  State<KelimeEgzersizi> createState() => _KelimeEgzersiziState();
}

class _KelimeEgzersiziState extends State<KelimeEgzersizi> {
  final List<Map<String, String>> _words = [
    {"scrambled": "Ü Ş K R Ü", "original": "ŞÜKÜR"},
    {"scrambled": "Ğ L K S A I", "original": "SAĞLIK"},
    {"scrambled": "U T U M", "original": "UMUT"},
    {"scrambled": "A B S I R", "original": "SABIR"},
  ];
  int _current = 0;
  final TextEditingController _controller = TextEditingController();

  void _check() {
    String input = _controller.text.toUpperCase().trim();
    if (input == _words[_current]["original"]) {
      _sonucDialog(true);
    } else {
      _sonucDialog(false);
    }
  }

  void _sonucDialog(bool dogruMu) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(dogruMu ? "Harika! ✨" : "Hoppala! 🧐"),
        content: Text(dogruMu ? "Doğru tahmin ettiniz!" : "Bu pek olmadı, tekrar denemek ister misin?"),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              if (dogruMu) {
                setState(() {
                  if (_current < _words.length - 1) {
                    _current++;
                    _controller.clear();
                  } else {
                    Navigator.pop(context);
                  }
                });
              }
            },
            child: Text(dogruMu ? "Sonraki" : "Tekrar Dene"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Kelime Tahmini"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          children: [
            const Text("Harfleri Karıştırılmış Kelime:", style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 10),
            Text(_words[_current]["scrambled"]!, style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, letterSpacing: 5, color: Colors.green)),
            const SizedBox(height: 30),
            TextField(
              controller: _controller,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                hintText: "Cevabınız",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
              onPressed: _check, 
              child: const Text("KONTROL ET")
            )
          ],
        ),
      ),
    );
  }
}

// 4. MİT Mİ GERÇEK Mİ?
class MitGercekOyunu extends StatefulWidget {
  const MitGercekOyunu({super.key});
  @override
  State<MitGercekOyunu> createState() => _MitGercekOyunuState();
}

class _MitGercekOyunuState extends State<MitGercekOyunu> {
  final List<Map<String, dynamic>> _questions = [
    {"q": "Kanser bulaşıcı bir hastalıktır.", "isReal": false},
    {"q": "Düzenli egzersiz risk faktörlerini azaltır.", "isReal": true},
    {"q": "Şeker tüketimi kanserin tek sebebidir.", "isReal": false},
    {"q": "Erken teşhis hayat kurtarır.", "isReal": true},
  ];
  int _index = 0;
  int _trueCount = 0;

  void _answer(bool val) {
    if (val == _questions[_index]["isReal"]) _trueCount++;
    setState(() {
      if (_index < _questions.length - 1) {
        _index++;
      } else {
        _showResult();
      }
    });
  }

  void _showResult() {
    showDialog(context: context, barrierDismissible: false, builder: (c) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text("Test Tamamlandı! 📑"),
      content: Text("Doğru Sayısı: $_trueCount / ${_questions.length}"),
      actions: [ElevatedButton(onPressed: () { Navigator.pop(context); Navigator.pop(context); }, child: const Text("Kapat"))],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Soru: ${_index + 1}/${_questions.length}"), centerTitle: true),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(_questions[_index]["q"], textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500)),
            ),
            const SizedBox(height: 50),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(onPressed: () => _answer(true), style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white), child: const Text("GERÇEK")),
                ElevatedButton(onPressed: () => _answer(false), style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white), child: const Text("MİT")),
              ],
            )
          ],
        ),
      ),
    );
  }
}

// 5. HIZ TESTİ
class HizTesti extends StatefulWidget {
  const HizTesti({super.key});
  @override
  State<HizTesti> createState() => _HizTestiState();
}

class _HizTestiState extends State<HizTesti> {
  bool _isReady = false;
  DateTime? _startTime;
  String _message = "Hazırlan...\nKırmızıdayken Dokunma!";
  Timer? _timer;
  int _bestScore = 9999;

  void _start() {
    setState(() {
      _isReady = false;
      _message = "Bekle...";
    });
    int wait = Random().nextInt(3000) + 2000;
    _timer = Timer(Duration(milliseconds: wait), () {
      if (mounted) {
        setState(() {
          _isReady = true;
          _message = "ŞİMDİ DOKUN!";
          _startTime = DateTime.now();
        });
      }
    });
  }

  void _tap() {
    if (_isReady) {
      final ms = DateTime.now().difference(_startTime!).inMilliseconds;
      if (ms < _bestScore) _bestScore = ms;
      setState(() {
        _message = "Süren: $ms ms\nEn İyi: $_bestScore ms\n(Tekrar Başlat)";
        _isReady = false;
        _startTime = null;
      });
    } else {
      _timer?.cancel();
      setState(() {
        _message = "Çok erken! 🛑\nTekrar dene.";
        _startTime = null;
      });
    }
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          InkWell(
            onTap: _startTime == null ? _start : _tap,
            child: Container(
              color: _isReady ? Colors.green : Colors.redAccent,
              child: Center(
                child: Text(_message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 30, color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
          Positioned(
            top: 40,
            right: 20,
            child: CircleAvatar(
              backgroundColor: Colors.white.withOpacity(0.3),
              child: IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.pop(context)),
            ),
          ),
        ],
      ),
    );
  }
}