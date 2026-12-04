import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SifreSifirlamaSayfasi extends StatefulWidget {
  const SifreSifirlamaSayfasi({super.key});

  @override
  State<SifreSifirlamaSayfasi> createState() => _SifreSifirlamaSayfasiState();
}

class _SifreSifirlamaSayfasiState extends State<SifreSifirlamaSayfasi> {
  final _emailController = TextEditingController();
  bool _yukleniyor = false;

  Future<void> _sifreSifirla() async {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      _mesajGoster("Lütfen e-posta adresinizi girin.");
      return;
    }

    setState(() => _yukleniyor = true);

    try {
      // Firebase şifre sıfırlama maili gönderme
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      
      if (mounted) {
        _mesajGoster(
          "Şifre sıfırlama bağlantısı e-posta adresinize gönderildi. Lütfen gelen kutunuzu kontrol edin.",
          baslik: "Başarılı",
          kapatincaGeriDon: true,
        );
      }
    } on FirebaseAuthException catch (e) {
      String mesaj = "Bir hata oluştu.";
      if (e.code == 'user-not-found') {
        mesaj = "Bu e-posta adresiyle kayıtlı bir kullanıcı bulunamadı.";
      } else if (e.code == 'invalid-email') {
        mesaj = "Geçersiz bir e-posta formatı.";
      }
      _mesajGoster(mesaj);
    } catch (e) {
      _mesajGoster("Bağlantı hatası oluştu.");
    } finally {
      if (mounted) setState(() => _yukleniyor = false);
    }
  }

  // Hataları düzelten mesaj gösterme fonksiyonu
  void _mesajGoster(String mesaj, {String baslik = "Hata", bool kapatincaGeriDon = false}) {
    showDialog(
      context: context,
      barrierDismissible: false, // Kullanıcı dışarı tıklayıp kapatamasın
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text(baslik),
        content: Text(mesaj),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Dialog'u kapatır
              if (kapatincaGeriDon) {
                Navigator.pop(context); // Şifre sıfırlama sayfasından Giriş sayfasına döner
              }
            },
            child: const Text("Tamam"),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.deepPurple),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          children: [
            const Icon(Icons.lock_reset, size: 100, color: Colors.deepPurple),
            const SizedBox(height: 20),
            const Text(
              "Şifre Yenileme",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "E-posta adresinizi girdiğinizde size bir şifre sıfırlama bağlantısı göndereceğiz.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 40),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: "E-posta",
                prefixIcon: const Icon(Icons.email_outlined),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _yukleniyor ? null : _sifreSifirla,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: _yukleniyor
                    ? const SizedBox(
                        height: 20, 
                        width: 20, 
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                      )
                    : const Text(
                        "Bağlantı Gönder", 
                        style: TextStyle(color: Colors.white, fontSize: 18)
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}