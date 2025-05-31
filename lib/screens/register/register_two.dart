import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RegisterTwo extends StatefulWidget {
  const RegisterTwo({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _RegisterTwoState createState() => _RegisterTwoState();
}

class _RegisterTwoState extends State<RegisterTwo> {
  bool _isPasswordVisible = false;
  File? _image;
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  late int _tempUserId;
  bool _kvkkAccepted = false;
  bool _acikRizaAccepted = false;
  bool _toplulukAccepted = false;

  @override
  void initState() {
    super.initState();
    Map<String, dynamic>? args = Get.arguments;
    print(args); // Debugging: args içeriğini kontrol edin
    if (args != null && args.containsKey('tempUserId')) {
      _tempUserId = args['tempUserId'];
    } else {
      _tempUserId = 0;
    }
  }

  void _showKvkkDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            "KVKK Aydınlatma Metni",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'KİŞİSEL VERİLERİN KORUNMASI KANUNU (KVKK) AYDINLATMA METNİ',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                SizedBox(height: 12),
                Text(
                  'DouMeet tarafından sunulan mesajlaşma uygulaması kapsamında, 6698 sayılı Kişisel Verilerin Korunması Kanunu (“KVKK”) '
                  'uyarınca, veri sorumlusu sıfatıyla aşağıdaki bilgiler doğrultusunda kişisel verileriniz işlenmektedir.',
                ),
                SizedBox(height: 12),
                Text(
                  '1. Veri Sorumlusu',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text('Veri Sorumlusu: DouMeet'),
                Text('Adres: Doğuş Üniversitesi'),
                Text('E-posta: destekdoumeet@gmail.com'),
                SizedBox(height: 12),
                Text(
                  '2. İşlenen Kişisel Veriler',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text('• Kimlik verileri: Ad, soyad, öğrenci numarası'),
                Text('• İletişim verileri: E-posta adresi'),
                Text(
                    '• Kullanıcı işlemleri: Mesaj içerikleri, medya dosyaları, tarih-saat bilgileri'),
                Text(
                    '• Kullanım verileri: Oturum bilgileri, cihaz ID, IP adresi, çerez verileri'),
                Text(
                    '• Görsel ve işitsel veriler: Profil fotoğrafı, gönderilen medya içerikleri'),
                Text(
                    '• Davranışsal veriler: Küfür, taciz, şiddet, yasa dışı paylaşım gibi kayıtlar'),
                SizedBox(height: 12),
                Text(
                  '3. Kişisel Verilerin İşlenme Amaçları',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text('• Uygulamanın güvenli çalışmasının sağlanması'),
                Text('• Mesajlaşma hizmetinin sunulması'),
                Text('• Kimlik doğrulaması'),
                Text('• Yasal yükümlülüklerin yerine getirilmesi'),
                Text(
                    '• Taciz, küfür, yasa dışı içerik tespiti ve raporlanması'),
                Text('• Teknik destek ve geri bildirim yönetimi'),
                Text('• Topluluk kurallarına uygunluk kontrolü'),
                SizedBox(height: 12),
                Text(
                  '4. Kişisel Verilerin Aktarılması',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text('• Adli ve idari makamlar'),
                Text('• Hukuki danışmanlar'),
                Text('• Siber güvenlik hizmet sağlayıcıları'),
                Text('• Hosting ve altyapı sağlayıcıları'),
                Text('• Doğuş Üniversitesi yetkili birimleri (gerektiğinde)'),
                SizedBox(height: 12),
                Text(
                  '5. Veri Toplamanın Yöntemi ve Hukuki Sebebi',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text('• Kanunlarda açıkça öngörülmesi'),
                Text('• Sözleşmenin kurulması ve ifası'),
                Text('• Bir hakkın tesisi, kullanılması veya korunması'),
                Text('• Meşru menfaat kapsamında işlenmesi'),
                SizedBox(height: 12),
                Text(
                  '6. Veri Sahibi Olarak Haklarınız',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text('• Verilerinizin işlenip işlenmediğini öğrenme'),
                Text('• İşlenmişse buna dair bilgi talep etme'),
                Text('• Amaca uygun kullanılıp kullanılmadığını öğrenme'),
                Text('• Üçüncü kişilere aktarılıp aktarılmadığını öğrenme'),
                Text('• Eksik veya hatalıysa düzeltilmesini isteme'),
                Text('• Silinmesini veya yok edilmesini isteme'),
                Text('• Bu işlemlerin bildirimini talep etme'),
                Text('• Otomatik sistem sonucu aleyhe sonuçlara itiraz etme'),
                Text('• Zarara uğradıysanız tazminat talep etme'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  _kvkkAccepted = false;
                });
              },
              child: const Text("Reddet"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  _kvkkAccepted = true;
                });
              },
              child: const Text("Kabul Et"),
            ),
          ],
        );
      },
    );
  }

  void _showOnayDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            "AÇIK RIZA ONAY METNİ",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Uygulamayı kullanmadan önce aşağıdaki hususları kabul ettiğinizi beyan etmeniz gerekmektedir:',
                  style: TextStyle(fontSize: 15),
                ),
                SizedBox(height: 12),
                Text(
                  'Uygulamada paylaştığım kimlik, iletişim, mesaj içerikleri, medya dosyaları ve kullanım verilerimin; '
                  'kullanıcı deneyimini iyileştirmek, güvenlik denetimi sağlamak ve hukuki yükümlülükleri yerine getirmek amacıyla '
                  'DouMeet tarafından işleneceğini kabul ediyorum.',
                  style: TextStyle(fontSize: 15),
                ),
                SizedBox(height: 12),
                Text(
                  'Küfür, tehdit, taciz, yasa dışı paylaşım, kişisel verilerin rızasız paylaşılması gibi etik ve hukuki sınırları aşan davranışlarımın '
                  'uygulama yöneticileri tarafından tespit edilerek sistemden uzaklaştırılabileceğini ve gerekirse yasal mercilere bildirileceğini '
                  'biliyor ve kabul ediyorum.',
                  style: TextStyle(fontSize: 15),
                ),
                SizedBox(height: 12),
                Text(
                  'Kişisel verilerimin bu metin doğrultusunda yurt içinde ve gerekirse yurt dışında sunucularda saklanmasına açık rıza gösteriyorum.',
                  style: TextStyle(fontSize: 15),
                ),
                SizedBox(height: 12),
                Text(
                  'KVKK Aydınlatma Metnini okudum, anladım ve kişisel verilerimin bu kapsamda işlenmesine rıza veriyorum.',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  _acikRizaAccepted = false;
                });
              },
              child: const Text("Reddet"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  _acikRizaAccepted = true;
                });
              },
              child: const Text("Kabul Et"),
            ),
          ],
        );
      },
    );
  }

  void _showToplulukDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            "TOPLULUK KURALLARI",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'DouMeet, Doğuş Üniversitesi öğrencileri arasında sağlıklı, güvenli ve saygılı bir iletişim ortamı oluşturmayı '
                  'hedefleyen bir mesajlaşma platformudur. Bu nedenle tüm kullanıcılarımızdan aşağıdaki kurallara uymaları beklenmektedir.',
                ),
                SizedBox(height: 16),
                Text(
                  '1. Saygılı İletişim',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                    '• Küfür, hakaret, aşağılama, tehdit ve küçümseyici ifadeler yasaktır.'),
                Text(
                    '• Irk, cinsiyet, din, dil, cinsel yönelim veya fiziksel özelliklere yönelik nefret söylemleri yasaktır.'),
                Text(
                    '• Tartışma olabilir ama kişisel saldırı ve toksik davranış kabul edilemez.'),
                SizedBox(height: 12),
                Text(
                  '2. Taciz ve Zorbalık Yasaktır',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                    '• Israrlı mesajlar, karşı taraf istemediğini belirtmişse taciz sayılır.'),
                Text(
                    '• Cinsel içerikli mesajlar, imalar ve istenmeyen görsel/video gönderimi yasaktır.'),
                Text(
                    '• Bu tür davranışlar kalıcı uzaklaştırma ve yasal işlem sebebidir.'),
                SizedBox(height: 12),
                Text(
                  '3. Uygunsuz İçerik Paylaşımı',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                    '• Cinsel, şiddet içeren, yasa dışı veya rahatsız edici medya içerikleri yasaktır.'),
                Text(
                    '• Başkalarının izni olmadan görsel, video veya kişisel bilgi paylaşmak suçtur.'),
                Text(
                    '• Sahte hesap, başkasına ait profil fotoğrafı veya isim kullanmak yasaktır.'),
                SizedBox(height: 12),
                Text(
                  '4. Kopya ve Dolandırıcılık Yasaktır',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                    '• Sınav, ödev ya da akademik içerikleri paylaşmak veya istemek yasaktır.'),
                Text(
                    '• Kullanıcıları kandırmaya yönelik bağlantılar veya sahte linkler yasaktır.'),
                SizedBox(height: 12),
                Text(
                  '5. Gizliliğe Saygı',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                    '• Özel mesajları izinsiz paylaşmak, ekran görüntüsü yaymak yasaktır.'),
                Text(
                    '• Şikayetler gizli tutulur ve gerekirse üniversiteye iletilir.'),
                SizedBox(height: 12),
                Text(
                  '6. Uygulama Güvenliğini Kötüye Kullanmak',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                    '• Sistem açıklarını kullanmak, spam atmak, bot veya sahte hesap açmak yasaktır.'),
                Text(
                    '• Güvenliği tehdit eden tüm eylemler uygulamadan çıkarılma ve suç duyurusuna sebep olabilir.'),
                SizedBox(height: 12),
                Text(
                  '7. Destek ve Şikayet Mekanizması',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                    '• Her kullanıcı uygunsuz davranışları bildirme hakkına sahiptir.'),
                Text(
                    '• “Şikayet Et” özelliğini kullanarak ihlalleri doğrudan bildirebilirsiniz.'),
                Text(
                    '• Uyarı, geçici veya kalıcı ban işlemleri moderasyon ekibi kararıyla yapılır.'),
                SizedBox(height: 12),
                Text(
                  'Bu kurallar, uygulamaya giriş yapan her kullanıcı tarafından kabul edilmiş sayılır. '
                  'İhlal eden kullanıcılar sistemden çıkarılabilir, Doğuş Üniversitesi’ne bildirilebilir ve KVKK kapsamında yasal yollarla işlem yapılabilir.',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  _toplulukAccepted = false;
                });
              },
              child: const Text("Reddet"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  _toplulukAccepted = true;
                });
              },
              child: const Text("Kabul Et"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _submitForm() async {
    if (!_kvkkAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Devam etmek için KVKK Metnini onaylamalısınız."),
        ),
      );
      return;
    }
    if (!_acikRizaAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text("Devam etmek için Açık Rıza Onay Metnini onaylamalısınız."),
        ),
      );
      return;
    }
    if (!_toplulukAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text("Devam etmek için Topluluk Kurallarını onaylamalısınız."),
        ),
      );
      return;
    }
    if (_formKey.currentState?.validate() ?? false) {
      String base64Image = '';
      if (_image != null) {
        List<int> imageBytes = await _image!.readAsBytes();
        base64Image = base64Encode(imageBytes);
      }

      var response = await http.post(
        Uri.parse('https://10.0.2.2:7171/api/Kullanici/register_step_two'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode({
          'TempUserId': _tempUserId,
          'Email': _emailController.text,
          'Password': _passwordController.text,
        }),
      );

      if (response.statusCode == 200) {
        Get.toNamed('/otp_waiting',
            arguments: {'email': _emailController.text});
      } else {
        Map<String, dynamic> errorResponse = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Kayıt işlemi sırasında bir hata oluştu: ${errorResponse}'),
          ),
        );
      }
    }
  }

  String? _emailValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Mail Adresi boş bırakılamaz.';
    }
    if (!RegExp(r'^\d{12}$').hasMatch(value)) {
      return 'Geçerli bir Mail Adresi giriniz (12 haneli olmalı).';
    }
    return null;
  }

  String? _passwordValidator(String? password) {
    if (password == null || password.isEmpty) {
      return 'Şifre boş bırakılamaz';
    } else if (password.length < 8) {
      return 'Şifre en az 8 karakter olmalı';
    }
    return null;
  }

  String? _confirmPasswordValidator(String? confirmPassword) {
    if (confirmPassword == null || confirmPassword.isEmpty) {
      return 'Şifre tekrarı boş bırakılamaz';
    }
    if (confirmPassword != _passwordController.text) {
      return 'Şifreler eşleşmiyor';
    }
    return null;
  }

  @override
  Widget build(BuildContext Keremkcontext) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFFE73232),
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(25),
            bottomRight: Radius.circular(25),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Get.toNamed('/register_one');
          },
        ),
        title: Text(
          "Kayıt Ol",
          style: TextStyle(
            fontFamily: 'Roboto',
            fontWeight: FontWeight.bold,
            fontSize: screenWidth * 0.08,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: screenHeight * 0.02),
                Center(
                  child: Text(
                    "Okul mail adresinizi ve şifrenizi giriniz.",
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.bold,
                      fontSize: screenWidth * 0.055,
                      color: Colors.black,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: screenHeight * 0.05),
                TextFormField(
                  controller: _emailController,
                  validator: _emailValidator,
                  decoration: InputDecoration(
                    labelText: "Okul Mail Adresiniz",
                    labelStyle: const TextStyle(color: Colors.black),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFFE73232)),
                    ),
                    suffixText: "@dogus.edu.tr",
                  ),
                ),
                SizedBox(height: screenHeight * 0.03),
                TextFormField(
                  controller: _passwordController,
                  obscureText: !_isPasswordVisible,
                  validator: _passwordValidator,
                  decoration: InputDecoration(
                    labelText: "Şifre",
                    labelStyle: const TextStyle(color: Colors.black),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    focusedBorder: const OutlineInputBorder(
                        borderSide: BorderSide(color: Color(0xFFE73232))),
                    suffixIcon: IconButton(
                      icon: Icon(_isPasswordVisible
                          ? Icons.visibility
                          : Icons.visibility_off),
                      onPressed: () {
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      },
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.03),
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: !_isPasswordVisible,
                  validator: _confirmPasswordValidator,
                  decoration: InputDecoration(
                    labelText: "Şifre Tekrar",
                    labelStyle: const TextStyle(color: Colors.black),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    focusedBorder: const OutlineInputBorder(
                        borderSide: BorderSide(color: Color(0xFFE73232))),
                    suffixIcon: IconButton(
                      icon: Icon(_isPasswordVisible
                          ? Icons.visibility
                          : Icons.visibility_off),
                      onPressed: () {
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      },
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.03),
                CheckboxListTile(
                  title: const Text(
                    "KİŞİSEL VERİLERİN KORUNMASI KANUNU (KVKK) AYDINLATMA METNİ",
                    style: TextStyle(fontSize: 14),
                  ),
                  value: _kvkkAccepted,
                  onChanged: (bool? value) {
                    if (value == true) {
                      _showKvkkDialog();
                    } else {
                      setState(() {
                        _kvkkAccepted = false;
                      });
                    }
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                CheckboxListTile(
                  title: const Text(
                    "AÇIK RIZA ONAY METNİ",
                    style: TextStyle(fontSize: 14),
                  ),
                  value: _acikRizaAccepted,
                  onChanged: (bool? value) {
                    if (value == true) {
                      _showOnayDialog();
                    } else {
                      setState(() {
                        _acikRizaAccepted = false;
                      });
                    }
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                CheckboxListTile(
                  title: const Text(
                    "TOPLULUK KURALLARI",
                    style: TextStyle(fontSize: 14),
                  ),
                  value: _toplulukAccepted,
                  onChanged: (bool? value) {
                    if (value == true) {
                      _showToplulukDialog();
                    } else {
                      setState(() {
                        _toplulukAccepted = false;
                      });
                    }
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                SizedBox(height: screenHeight * 0.05),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE73232),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding:
                          EdgeInsets.symmetric(vertical: screenHeight * 0.02),
                    ),
                    child: Text(
                      "Kayıt Ol",
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontWeight: FontWeight.bold,
                        fontSize: screenWidth * 0.06,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
