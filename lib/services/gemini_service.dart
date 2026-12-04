import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {

  static String get apiKey => dotenv.env['GEMINI_API_KEY'] ?? '';

  static Future<String> duyguAnalizEt(String mesaj) async {

    try {
      if (apiKey.isEmpty) {
        return "Gemini API anahtarı yapılandırılmamış. Lütfen .env dosyasını kontrol edin.";
      }

      final model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: apiKey,
      );

      final prompt = """
Sen bir onkoloji hastaları için geliştirilmiş duygusal destek asistanısın.

Kurallar:
- Empatik ol
- Türkçe konuş
- Moral ver
- Doktor yerine geçme

Kullanıcı mesajı:
$mesaj
""";

      final response = await model.generateContent([
        Content.text(prompt)
      ]);

      print("GEMINI RESPONSE:");
      print(response.text);

      return response.text ??
          "Şu an cevap oluşturulamıyor ❤️";

    } catch (e) {

      print("GEMINI HATA:");
      print(e);

      return "HATA: $e";
    }
  }
}