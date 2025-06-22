import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'dart:io';
import 'package:get/get.dart';
import 'api_service.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({super.key});

  @override
  EditProfileState createState() => EditProfileState();
}

class EditProfileState extends State<EditProfile> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? userProfile;
  File? _image;
  final ImagePicker _picker = ImagePicker();

  // Form kontrolcüleri
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _departmentController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String? selectedClass;

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
  }

  @override
  void dispose() {
    // Kontrolcüleri temizle
    _fullNameController.dispose();
    _departmentController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _fetchUserProfile() async {
    try {
      final data = await _apiService.getUserProfile();
      // Debug: API'den gelen veriyi konsola yazdır
      print("API'den gelen veri: $data");

      setState(() {
        userProfile = data;
        // Form alanlarını API'den gelen verilerle doldur
        if (data != null) {
          _fullNameController.text = data['fullName'] ?? '';
          _departmentController.text = data['bolum'] ?? '';
          selectedClass = data['sinif'];
          _descriptionController.text = data['aciklama'] ?? '';

          print("Form alanları dolduruldu:");
          print("Ad Soyad: ${_fullNameController.text}");
          print("Bölüm: ${_departmentController.text}");
          print("Sınıf: $selectedClass");
        }
      });
    } catch (e) {
      Get.snackbar("Hata", e.toString(),
          snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red);
    }
  }

  // Profil güncelleme fonksiyonu
  Future<void> _updateProfile() async {
    try {
      // Form verilerini kontrol et
      if (_fullNameController.text.trim().isEmpty) {
        Get.snackbar("Hata", "Ad ve Soyad alanı boş olamaz.",
            snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red);
        return;
      }

      if (_departmentController.text.trim().isEmpty) {
        Get.snackbar("Hata", "Bölüm alanı boş olamaz.",
            snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red);
        return;
      }

      if (selectedClass == null || selectedClass!.isEmpty) {
        Get.snackbar("Hata", "Sınıf seçimi yapılmalıdır.",
            snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red);
        return;
      }

      // Loading göster
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      // API çağrısı yap
      await _apiService.updateUserProfile(
        fullName: _fullNameController.text.trim(),
        department: _departmentController.text.trim(),
        className: selectedClass!,
        description: _descriptionController.text.trim(),
        email: userProfile?['email'], // Mevcut email'i koru
        profileImageUrl: userProfile?['profileImageUrl'], // Mevcut profil resmini koru
      );

      // Loading'i kapat
      Get.back();

      // Başarı mesajı göster
      Get.snackbar(
        'Başarılı',
        'Bilgileriniz başarıyla güncellenmiştir.',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );

      // Sayfayı kapat
      Navigator.pop(context);

    } catch (e) {
      // Loading'i kapat
      Get.back();

      // Hata mesajı göster
      Get.snackbar("Hata", e.toString(),
          snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red);
    }
  }

  Future<void> _cropImage(File imageFile) async {
    try {
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: imageFile.path,
        aspectRatio: const CropAspectRatio(ratioX: 1.0, ratioY: 1.0),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Fotoğrafı Kırp',
            toolbarColor: Colors.red,
            toolbarWidgetColor: Colors.white,
            lockAspectRatio: true,
            cropStyle: CropStyle.circle,
          ),
          IOSUiSettings(
            title: 'Fotoğrafı Kırp',
            cropStyle: CropStyle.circle,
          ),
        ],
      );

      if (croppedFile != null) {
        setState(() {
          _image = File(croppedFile.path);
        });
      }
    } catch (e) {
      print("Hata oluştu: $e");
    }
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.image);
      if (result != null && result.files.single.path != null) {
        File imageFile = File(result.files.single.path!);

        // Dosya seçildikten sonra kırpma işlemini başlat
        await _cropImage(imageFile);
      }
    } catch (e) {
      print("Dosya seçerken hata oluştu: $e");
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(source: source);
      if (pickedFile != null) {
        File imageFile = File(pickedFile.path);

        // Fotoğraf seçildikten sonra kırpma işlemini başlat
        await _cropImage(imageFile);
      }
    } catch (e) {
      print("Hata oluştu: $e");
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera),
              title: const Text("Kameradan Çek"),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.image),
              title: const Text("Galeriden Seç"),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.folder),
              title: const Text("Dosyadan Seç"), // Yeni seçenek
              onTap: () {
                Navigator.pop(context);
                _pickFile(); // Dosya seçme fonksiyonu çağrılıyor
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final screenHeight = mediaQuery.size.height;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Profili Düzenle',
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
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: screenHeight * 0.03),
            _buildProfilePicture(screenWidth),
            const SizedBox(height: 10),
            const Text(
              "Profil Fotoğrafını Değiştir",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Divider(
              height: screenHeight * 0.05,
              thickness: 1.75,
              color: const Color(0xFFE73232),
            ),
            SizedBox(height: screenHeight * 0.04),
            _buildInputField(
                screenWidth, 'Ad ve Soyad', _fullNameController, 'Adınızı ve Soyadınızı Girin'),
            SizedBox(height: screenHeight * 0.03),
            _buildInputField(screenWidth, 'Bölüm', _departmentController, 'Bölümünüzü Girin'),
            SizedBox(height: screenHeight * 0.03),
            _buildClassDropdown(screenWidth),
            SizedBox(height: screenHeight * 0.03),
            _buildInputField(
                screenWidth, 'Açıklama (İsteğe Bağlı)', _descriptionController, 'Durumunuzu Girin'),
            SizedBox(height: screenHeight * 0.04),
            ElevatedButton(
              onPressed: _updateProfile,
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.3,
                  vertical: screenHeight * 0.02,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                backgroundColor: const Color(0xFFE73232),
              ),
              child: Text(
                'Kaydet',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Roboto',
                  fontWeight: FontWeight.bold,
                  fontSize: screenWidth * 0.045,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClassDropdown(double screenWidth) {
    List<String> classOptions = [
      "Hazırlık",
      "1. Sınıf",
      "2. Sınıf",
      "3. Sınıf",
      "4. Sınıf"
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Sınıf",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: screenWidth * 0.04,
          ),
        ),
        const SizedBox(height: 5),
        DropdownButtonFormField<String>(
          value: selectedClass,
          hint: const Text("Sınıfınızı Seçin"),
          items: classOptions.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
          onChanged: (newValue) {
            setState(() {
              selectedClass = newValue;
            });
          },
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Color(0xFFE73232)),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfilePicture(double screenWidth) {
    if (userProfile == null) {
      return const Center(child: CircularProgressIndicator());
    }

    String profileImageUrl =
        userProfile!['profileImageUrl'] ?? 'https://via.placeholder.com/150';

    return GestureDetector(
      onTap: _showImageSourceDialog,
      child: Stack(
        children: [
          CircleAvatar(
            radius: screenWidth * 0.15,
            backgroundImage: _image != null
                ? FileImage(_image!)
                : NetworkImage(profileImageUrl) as ImageProvider,
            backgroundColor: Colors.grey[300],
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    // ignore: deprecated_member_use
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 5,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(
                Icons.camera_alt,
                color: Colors.red,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField(double screenWidth, String labelText,
      TextEditingController controller, String hintText) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          labelText,
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: screenWidth * 0.04,
          ),
        ),
        const SizedBox(height: 5),
        TextFormField(
          controller: controller,
          cursorColor: Colors.black,
          decoration: InputDecoration(
            hintText: hintText,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Color(0xFFE73232)),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ],
    );
  }
}
