import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ConditionsPage extends StatelessWidget {
  const ConditionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Şartlar ve Koşullar',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Roboto',
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        backgroundColor: const Color(0xFFE73232),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20),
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
                  'DOUMeet Kullanım Şartları ve Koşulları',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  'DOUMeet, Doğuş Üniversitesi öğrencileri arasında iletişimi kolaylaştırmayı ve topluluk oluşturmaya katkı sağlamayı amaçlayan bir mesajlaşma ve tanışma platformudur. Bu Şartlar ve Koşullar, uygulamayı kullanırken uymanız gereken kuralları belirler. DOUMeet’i kullanarak bu şartları kabul etmiş sayılırsınız.\n',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                // Başlık ve metin arasında boşluğu azalttık
                Text(
                  'Hesap Oluşturma ve Kullanıcı Sorumlulukları',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  'DOUMeet, yalnızca Doğuş Üniversitesi öğrencilerine özeldir. Uygulamaya giriş için üniversite e-posta adresinizle kayıt olmanız gerekmektedir.\n'
                  'Kullanıcılar, hesap oluştururken doğru ve güncel bilgi vermekle yükümlüdür. Yanıltıcı bilgi veren veya sahte hesaplarla giriş yapan kullanıcıların hesapları askıya alınabilir.\n'
                  'Hesabınızın güvenliği sizin sorumluluğunuzdadır. Şifrenizi kimseyle paylaşmamanız önerilir.\n',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                // Başlıklar arasındaki boşluk daha az yapıldı
                Text(
                  'Kullanım Kuralları DOUMeet kullanıcılarının, aşağıdaki kurallara uyması zorunludur.',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  'Saygılı bir iletişim ortamı sağlamak için uygunsuz dil, hakaret, nefret söylemi veya ayrımcılık içeren mesajlar paylaşmamalıdır.\n'
                  'Spam, rahatsız edici içerik veya yasa dışı materyaller gönderilmemelidir.\n'
                  'Kullanıcılar, yalnızca kendilerinin yetkili olduğu kanallara katılabilir ve doğru bilgilerle iletişim kurmalıdır.\n'
                  'Kurallara aykırı davranan kullanıcılar, hesaplarının kısıtlanması veya silinmesi riskiyle karşı karşıya kalabilir.\n',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                // Diğer Başlıklar Arası Boşluk Azaltıldı
                Text(
                  'Gizlilik ve Veri',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  'Güvenliği DOUMeet, kullanıcılarının gizliliğini korumayı taahhüt eder. Aşağıdaki hususlara dikkat edilir:\n'
                  'Kişisel bilgileriniz ve mesaj içerikleriniz, yalnızca uygulamanın işlevlerini yerine getirmek için saklanır ve üçüncü taraflarla paylaşılmaz.\n'
                  'Tüm kullanıcı verileri, güvenli bir şekilde korunur ve veri sızıntılarına karşı önlemler alınır.\n'
                  'Ancak, kullanıcılar tarafından paylaşılan içeriklerin diğer kullanıcılar tarafından kötüye kullanılmasından Doumeet sorumlu değildir.\n',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                // Başlıklar arasındaki boşluk azaldı
                Text(
                  'Sorumluluk Reddi ve Yasal Uyarılar',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  'DOUMeet, kullanıcılar arasındaki iletişimden sorumlu değildir. Kullanıcılar, uygulama aracılığıyla yaptıkları paylaşımlardan bireysel olarak sorumludur.\n'
                  'Teknik aksaklıklar, hizmet kesintileri veya veri kaybı durumunda Doumeet, oluşabilecek zararları tazmin etmekle yükümlü değildir.\n',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                // Kalın Başlıklar Arası Boşluk Azaltıldı
                Text(
                  'Şartların Güncellenmesi ',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  'DOUMeet, bu Şartlar ve Koşullarda herhangi bir zamanda değişiklik yapma hakkını saklı tutar. \n'
                  'Güncellemeler, uygulama üzerinden duyurulacak ve duyuru tarihinde yürürlüğe girecektir. Kullanıcılar, güncellemeleri takip etmekle yükümlüdür.\n',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Text(
                  'İletişim Bilgileri Doumeet ile ilgili herhangi bir soru veya şikayetiniz varsa, bizimle iletişime geçebilirsiniz:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  'E-posta: doumeetdestek@gmail.com\n'
                  'Bu Şartlar ve Koşullar, Doğuş Üniversitesi öğrencilerinin güvenli ve saygılı bir ortamda iletişim kurmasını sağlamak için hazırlanmıştır. DOUMeet’i kullanarak bu kuralları kabul etmiş sayılırsınız.\n',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w400,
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
