import 'package:flutter/material.dart';
import 'package:onko_takip_app/kayit_ol.dart';
import 'package:onko_takip_app/ana_sayfa.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:onko_takip_app/sifre_sifirlama.dart';

class GirisYapSayfasi extends StatefulWidget {
  const GirisYapSayfasi({super.key});

  @override
  State<GirisYapSayfasi> createState() => _GirisYapSayfasiState();
}

class _GirisYapSayfasiState extends State<GirisYapSayfasi> {
  final _emailController = TextEditingController();
  final _sifreController = TextEditingController();
  
  // İşlem devam ederken butonu pasif yapmak ve loading göstermek için
  bool _yukleniyor = false;

  Future<void> girisYap() async {
    // Boş alan kontrolü
    if (_emailController.text.trim().isEmpty || _sifreController.text.trim().isEmpty) {
      _hataGoster("Lütfen tüm alanları doldurun.");
      return;
    }

    setState(() {
      _yukleniyor = true;
    });

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _sifreController.text.trim(),
      ).timeout(const Duration(seconds: 15)); // 15 saniye içinde cevap gelmezse durdur

      // Başarılı giriş
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AnaSayfa()),
        );
      }
    } on FirebaseAuthException catch (e) {
      // Firebase özel hataları
      String mesaj = "Bir hata oluştu.";
      
      // Güncel Firebase hata kodları
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        mesaj = "E-posta veya şifre hatalı. Lütfen bilgilerinizi kontrol edin.";
      } else if (e.code == 'wrong-password') {
        mesaj = "Hatalı şifre girdiniz.";
      } else if (e.code == 'invalid-email') {
        mesaj = "Geçersiz bir e-posta formatı.";
      } else if (e.code == 'too-many-requests') {
        mesaj = "Çok fazla başarısız deneme. Lütfen bir süre bekleyip tekrar deneyin.";
      } else if (e.code == 'network-request-failed') {
        mesaj = "İnternet bağlantınızda bir sorun var.";
      }
      
      _hataGoster(mesaj);
    } catch (e) {
      // Diğer tüm hatalar (zaman aşımı vb.)
      _hataGoster("Bağlantı zaman aşımına uğradı veya bir sorun oluştu.");
    } finally {
      // Hata olsa da olmasa da yükleme durumunu kapat
      if (mounted) {
        setState(() {
          _yukleniyor = false;
        });
      }
    }
  }

  // Hata mesajı için Alert Dialog
  void _hataGoster(String mesaj) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Giriş Hatası"),
        content: Text(mesaj),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Tamam", style: TextStyle(color: Colors.deepPurple)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _sifreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.deepPurple),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          children: [
            const Icon(Icons.health_and_safety, size: 80, color: Colors.deepPurple),
            const SizedBox(height: 20),
            const Text(
              "Tekrar Hoş Geldiniz",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const Text(
              "Lütfen bilgilerinizi girerek oturum açın.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 40),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'E-posta',
                prefixIcon: const Icon(Icons.email_outlined),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15)),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _sifreController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Şifre',
                prefixIcon: const Icon(Icons.lock_outline),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15)),
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _yukleniyor ? null : girisYap, // İşlem varken butonu kilitle
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  disabledBackgroundColor: Colors.deepPurple.withOpacity(0.6),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                ),
                child: _yukleniyor 
                  ? const SizedBox(
                      height: 20, 
                      width: 20, 
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                    )
                  : const Text(
                      "Giriş Yap",
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
              ),
            ),
              TextButton(
                onPressed: () {
                  // Şifre sıfırlama sayfasına yönlendir
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SifreSifirlamaSayfasi()),
                  );
                },
                child: const Text(
                  "Şifreni mi unuttun?", 
                  style: TextStyle(color: Colors.deepPurple),
                ),
              ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Hesabın yok mu?"),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const KayitOlSayfasi()),
                    );
                  },
                  child: const Text(
                    "Kayıt ol.",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}