import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:onko_takip_app/main.dart'; // GirişSayfasi'nın burada olduğunu varsayıyorum

class KayitOlSayfasi extends StatefulWidget {
  const KayitOlSayfasi({super.key});

  @override
  State<KayitOlSayfasi> createState() => _KayitOlSayfasiState();
}

class _KayitOlSayfasiState extends State<KayitOlSayfasi> {
  // Controllerlar
  final _adController = TextEditingController();
  final _soyadController = TextEditingController();
  final _yasController = TextEditingController();
  final _emailController = TextEditingController();
  final _sifreController = TextEditingController();

  String? _secilenCinsiyet;
  String? _secilenSehir;
  bool _sifreGizli = true;
  bool _yukleniyor = false;

  // Türkiye iller listesi
  final List<String> _iller = [
    "Adana", "Adıyaman", "Afyonkarahisar", "Ağrı", "Amasya", "Ankara", "Antalya", "Artvin", "Aydın", "Balıkesir",
    "Bilecik", "Bingöl", "Bitlis", "Bolu", "Burdur", "Bursa", "Çanakkale", "Çankırı", "Çorum", "Denizli",
    "Diyarbakır", "Edirne", "Elazığ", "Erzincan", "Erzurum", "Eskişehir", "Gaziantep", "Giresun", "Gümüşhane", "Hakkari",
    "Hatay", "Isparta", "Mersin", "İstanbul", "İzmir", "Kars", "Kastamonu", "Kayseri", "Kırklareli", "Kırşehir",
    "Kocaeli", "Konya", "Kütahya", "Malatya", "Manisa", "Kahramanmaraş", "Mardin", "Muğla", "Muş", "Nevşehir",
    "Niğde", "Ordu", "Rize", "Sakarya", "Samsun", "Siirt", "Sinop", "Sivas", "Tekirdağ", "Tokat", "Trabzon",
    "Tunceli", "Şanlıurfa", "Uşak", "Van", "Yozgat", "Zonguldak", "Aksaray", "Bayburt", "Karaman", "Kırıkkale",
    "Batman", "Şırnak", "Bartın", "Ardahan", "Iğdır", "Yalova", "Karabük", "Kilis", "Osmaniye", "Düzce"
  ];

  Future<void> kayitOl() async {
    if (_emailController.text.isEmpty ||
        _sifreController.text.isEmpty ||
        _adController.text.isEmpty ||
        _secilenSehir == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen tüm alanları doldurun!")),
      );
      return;
    }

    setState(() => _yukleniyor = true);

    try {
      // 🔥 Firebase Auth kayıt
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim().toLowerCase(),
        password: _sifreController.text.trim(),
      );

      String uid = userCredential.user!.uid;

      // 🔥 Firestore kayıt
      await FirebaseFirestore.instance.collection("kullanicilar").doc(uid).set({
        "ad": _adController.text.trim(),
        "soyad": _soyadController.text.trim(),
        "cinsiyet": _secilenCinsiyet ?? "Belirtilmedi",
        "sehir": _secilenSehir,
        "yas": _yasController.text.trim(),
        "email": _emailController.text.trim().toLowerCase(),
        "olusturmaTarihi": FieldValue.serverTimestamp(),
      });

      _showSuccessDialog();
    } on FirebaseAuthException catch (e) {
      String hataMesaji = "Kayıt sırasında hata oluştu.";
      if (e.code == 'email-already-in-use') {
        hataMesaji = "Bu e-posta adresi zaten kullanımda.";
      } else if (e.code == 'weak-password') {
        hataMesaji = "Şifre en az 6 karakter olmalı.";
      } else if (e.code == 'invalid-email') {
        hataMesaji = "Geçersiz e-posta adresi.";
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(hataMesaji)));
    } finally {
      setState(() => _yukleniyor = false);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return const AlertDialog(
          title: Text("Kayıt Başarılı! ✅", textAlign: TextAlign.center),
          content: Text("Hesabınız başarıyla oluşturuldu. Giriş yapabilirsiniz.", textAlign: TextAlign.center),
        );
      },
    );

    Future.delayed(const Duration(seconds: 2), () {
      Navigator.of(context).pop();
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const GirisSayfasi()),
        (route) => false,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.deepPurple),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Yeni Hesap Oluştur",
          style: TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        child: Column(
          children: [
            const Icon(Icons.person_add_rounded, size: 70, color: Colors.deepPurple),
            const SizedBox(height: 10),
            const Text(
              "Aramıza Katıl!",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 25),
            
            _buildTextField(_adController, "Ad", Icons.person_outline),
            _buildTextField(_soyadController, "Soyad", Icons.person_outline),

            // Cinsiyet Dropdown
            _buildDropdownField(
              hint: "Cinsiyet Seçiniz",
              value: _secilenCinsiyet,
              items: ["Kadın", "Erkek", "Belirtmek İstemiyorum"],
              onChanged: (val) => setState(() => _secilenCinsiyet = val),
            ),

            // Şehir Dropdown (GÜNCELLENDİ)
            _buildDropdownField(
              hint: "Yaşadığın Şehir",
              value: _secilenSehir,
              items: _iller,
              onChanged: (val) => setState(() => _secilenSehir = val),
            ),

            _buildTextField(_yasController, "Yaş", Icons.cake_outlined, keyboardType: TextInputType.number),
            _buildTextField(_emailController, "E-posta", Icons.email_outlined, keyboardType: TextInputType.emailAddress),
            
            // Şifre Alanı (GÜNCELLENDİ: Göz ikonu eklendi)
            Padding(
              padding: const EdgeInsets.only(bottom: 15),
              child: TextField(
                controller: _sifreController,
                obscureText: _sifreGizli,
                decoration: InputDecoration(
                  labelText: "Şifre",
                  prefixIcon: const Icon(Icons.lock_outline, color: Colors.deepPurple),
                  suffixIcon: IconButton(
                    icon: Icon(_sifreGizli ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
                    onPressed: () => setState(() => _sifreGizli = !_sifreGizli),
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                ),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _yukleniyor ? null : kayitOl,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: _yukleniyor 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      "Kayıt Ol",
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Yardımcı Widget: TextField
  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool obscureText = false, TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.deepPurple),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        ),
      ),
    );
  }

  // Yardımcı Widget: Dropdown (Yaratıcı dokunuş: Tasarım tutarlılığı)
  Widget _buildDropdownField({required String hint, required String? value, required List<String> items, required Function(String?) onChanged}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(15),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          hint: Text(hint),
          isExpanded: true,
          value: value,
          items: items.map((String val) {
            return DropdownMenuItem<String>(
              value: val,
              child: Text(val),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}