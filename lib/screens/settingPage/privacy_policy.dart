import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PrivacyPolicy extends StatelessWidget {
  const PrivacyPolicy({super.key});

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    // ignore: unused_local_variable
    final screenHeight = mediaQuery.size.height;
    // ignore: unused_local_variable
    final isLandscape = mediaQuery.orientation == Orientation.landscape;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFE73232),
        title: const Text(
          'Gizlilik Politikası',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Roboto',
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Get.toNamed(
                '/settings'); // Burada yönlendirme yapılacak sayfanın yolunu belirtin
          },
        ),
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
          child: const SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Başlıklar Arası Boşluk Azaltıldı
                Text(
                  'DOUMeet Gizlilik Politikası',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  'DOUMeet, Doğuş Üniversitesi öğrencilerinin iletişim kurmasını ve bağlantılarını güçlendirmesini sağlamak amacıyla geliştirilmiş bir mesajlaşma ve tanışma platformudur. Gizliliğiniz bizim için önemlidir ve kişisel bilgilerinizin korunmasına büyük özen gösteriyoruz. Bu Gizlilik Politikası, DOUMeet uygulamasını kullanırken verilerinizin nasıl toplandığını, kullanıldığını ve korunduğunu açıklamaktadır.\n',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                // Başlık ve metin arasında boşluğu azalttık
                Text(
                  'Toplanan Bilgiler DOUMeet, kullanıcılarının deneyimini geliştirmek ve güvenli bir iletişim ortamı sağlamak için aşağıdaki bilgileri toplayabilir:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  'Kişisel Bilgiler: Ad, soyad, üniversite e-posta adresi, profil fotoğrafı.\n'
                  'Hesap Bilgileri: Kullanıcı adı, şifre.\n'
                  'Kullanım Verileri: Katıldığınız bölüm, sınıf ve ders kanalları, gönderilen mesajlar.\n'
                  'Cihaz ve Bağlantı Bilgileri: IP adresi, işletim sistemi, cihaz türü.\n'
                  'Opsiyonel Bilgiler: Kullanıcının sağladığı diğer bilgiler (ör. biyografi, tercihler).\n',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                // Başlıklar arasındaki boşluk daha az yapıldı
                Text(
                  'Bilgilerin Kullanımı Toplanan bilgiler aşağıdaki amaçlar doğrultusunda kullanılmaktadır:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  'Hesap oluşturma ve doğrulama işlemlerini gerçekleştirmek.\n'
                  'Kullanıcıların doğru kanallara erişimini sağlamak.\n'
                  'Uygulama deneyimini kişiselleştirmek ve geliştirmek.\n'
                  'Teknik destek ve şikayet yönetimi sağlamak.\n'
                  'Güvenlik ve dolandırıcılığı önleme.\n'
                  'DOUMeet, kişisel bilgilerinizi yalnızca yukarıda belirtilen amaçlarla kullanır.\n',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                // Diğer Başlıklar Arası Boşluk Azaltıldı
                Text(
                  'Bilgi Paylaşımı DOUMeet, kullanıcı bilgilerinin gizliliğini korumayı taahhüt eder. Ancak aşağıdaki durumlarda bilgilerin paylaşımı söz konusu olabilir:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  'Yasal Yükümlülükler: Hukuki süreçlere uyum sağlamak için yetkili mercilerle bilgi paylaşımı.\n'
                  'Hizmet Sağlayıcıları: Teknik altyapı ve veri depolama gibi işlemleri gerçekleştirmek için güvenilir üçüncü taraflarla bilgi paylaşımı.\n'
                  'Diğer Kullanıcılar: Profil bilgileriniz (ad, soyad, profil fotoğrafı) diğer kullanıcılar tarafından görülebilir.\n',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                // Başlıklar arasındaki boşluk azaldı
                Text(
                  'Bilgi Saklama Süresi DOUMeet, kullanıcı bilgilerini yalnızca gerekli olduğu sürece saklar:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  'Hesabınız aktif olduğu sürece verileriniz sistemde tutulur.\n'
                  'Hesabınızı silmeniz durumunda, verileriniz 30 gün içinde tamamen silinir.\n',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                // Kalın Başlıklar Arası Boşluk Azaltıldı
                Text(
                  'Güvenlik Önlemleri DOUMeet, kullanıcı bilgilerinin güvenliğini sağlamak için çeşitli teknik ve organizasyonel önlemler alır:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  'Verileriniz güvenli sunucularda saklanır.\n'
                  'Şifreleme teknikleri ve kimlik doğrulama yöntemleri kullanılır.\n'
                  'Hesap bilgilerinizin güvenliği için güçlü bir şifre kullanmanız önerilir.\n',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Text(
                  'Kullanıcı Hakları DOUMeet kullanıcıları, kişisel bilgileri üzerinde aşağıdaki haklara sahiptir:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  'Erişim Hakkı: Kişisel bilgilerinize erişim talep edebilirsiniz.\n'
                  'Düzeltme Hakkı: Yanlış veya eksik bilgilerinizi güncelleme talebinde bulunabilirsiniz.\n'
                  'Silme Hakkı: Hesabınızı kapattığınızda verilerinizin silinmesini talep edebilirsiniz.\n'
                  'İtiraz Hakkı: Verilerinizin belirli amaçlarla kullanılmasına itiraz edebilirsiniz.\n'
                  'Bu tür talepler için aşağıdaki iletişim bilgilerini kullanarak bizimle iletişime geçebilirsiniz.\n',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Text(
                  'Gizlilik Politikasındaki Değişiklikler',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  'DOUMeet, Gizlilik Politikasını zaman zaman güncelleyebilir. Bu tür değişiklikler uygulama üzerinden duyurulacak ve yürürlüğe girecektir. Güncellemeleri düzenli olarak kontrol etmeniz önerilir.\n',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Text(
                  'İletişim Bilgileri',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  'DOUMeet ile ilgili gizlilikle ilgili sorularınız veya talepleriniz için aşağıdaki iletişim kanallarını kullanabilirsiniz:\n'
                  'E-posta: doumeetdestek@gmail.com\n',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Text(
                  'DOUMeet’i kullanarak bu Gizlilik Politikası’nı kabul etmiş sayılırsınız.',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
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
