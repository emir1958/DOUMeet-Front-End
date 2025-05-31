import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RegisterOne extends StatefulWidget {
  const RegisterOne({super.key});

  @override
  RegisterOneState createState() => RegisterOneState();
}

class RegisterOneState extends State<RegisterOne> {
  String? _selectedClass;
  File? _image;
  final ImagePicker _picker = ImagePicker();
  final _formKey = GlobalKey<FormState>();

  // Controllers for form fields
  final TextEditingController _fullNameController = TextEditingController();
  String? _selectedDepartment;
  final List<String> _departmentOptions = [
    'Bilgisayar Mühendisliği (İngilizce)',
    'Elektrik-Elektronik Mühendisliği',
    'Endüstri Mühendisliği (Türkçe - İngilizce)',
    'İnşaat Mühendisliği',
    'Makine Mühendisliği (Türkçe - İngilizce)',
    'Yazılım Mühendisliği',
    'Dijital Oyun Tasarımı',
    'Endüstriyel Tasarım',
    'Gastronomi ve Mutfak Sanatları',
    'Grafik (Türkçe - İngilizce)',
    'Görsel İletişim Tasarımı',
    'İç Mimarlık',
    'Mimarlık',
    'Oyunculuk',
    'Tekstil ve Moda Tasarımı',
    'İletişim Bilimleri',
    'İngiliz Dili ve Edebiyatı',
    'İngilizce Mütercim ve Tercümanlık',
    'Psikoloji (Türkçe - İngilizce)',
    'Sosyoloji',
    'Türk Dili ve Edebiyatı',
    'İşletme',
    'İktisat (Türkçe - İngilizce)',
    'Siyaset Bilimi ve Kamu Yönetimi',
    'Uluslararası İlişkiler (Türkçe - İngilizce)',
    'Yönetim Bilişim Sistemleri',
    'Hukuk',
  ];

  final List<String> _classOptions = [
    'Hazırlık',
    '1. Sınıf',
    '2. Sınıf',
    '3. Sınıf',
    '4. Sınıf',
  ];

  final TextEditingController _departmentSearchController = TextEditingController();
  List<String> _filteredDepartmentOptions = [];

  @override
  void initState() {
    super.initState();
    _filteredDepartmentOptions = List.from(_departmentOptions);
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

  Future<void> _submitForm() async {
    if (_formKey.currentState?.validate() ?? false) {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('https://10.0.2.2:7171/api/Kullanici/register_step_one'),
      );

      // Text alanlarını ekleyin
      request.fields['FullName'] = _fullNameController.text;
      request.fields['Department'] = _selectedDepartment ?? '';
      request.fields['Class'] = _selectedClass ?? '';

      // Dosya yükleme
      if (_image != null) {
        var file = await http.MultipartFile.fromPath(
          'ProfileImage',
          _image!.path,
          contentType: MediaType('image',
              'jpeg'), // contentType olarak doğru şekilde 'image/jpeg' belirleniyor
        );
        request.files.add(file);
      }

      // API isteği gönderme
      var response = await request.send();

      if (response.statusCode == 200) {
        var responseData = await response.stream.bytesToString();
        var jsonResponse = jsonDecode(responseData);
        Get.toNamed('/register_two',
            arguments: {'tempUserId': jsonResponse['tempUserId']});
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Kayıt işlemi sırasında bir hata oluştu: ${response.statusCode}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen gerekli tüm alanları doldurun!'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showDepartmentPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: MediaQuery.of(context).viewInsets,
          child: Container(
            height: 400,
            padding: const EdgeInsets.all(16),
            child: StatefulBuilder(
              builder: (context, setModalState) {
                return Column(
                  children: [
                    TextField(
                      controller: _departmentSearchController,
                      decoration: const InputDecoration(
                        labelText: "Bölüm Ara",
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (value) {
                        setModalState(() {
                          _filteredDepartmentOptions = _departmentOptions
                              .where((option) => option
                                  .toLowerCase()
                                  .contains(value.toLowerCase()))
                              .toList();
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: Scrollbar(
                        child: ListView.builder(
                          itemCount: _filteredDepartmentOptions.length,
                          itemBuilder: (context, index) {
                            final department = _filteredDepartmentOptions[index];
                            return ListTile(
                              title: Text(department),
                              onTap: () {
                                setState(() {
                                  _selectedDepartment = department;
                                });
                                Navigator.pop(context);
                              },
                              selected: _selectedDepartment == department,
                              selectedTileColor: Colors.red[50],
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    ).whenComplete(() {
      _departmentSearchController.clear();
      setState(() {
        _filteredDepartmentOptions = List.from(_departmentOptions);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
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
            Get.toNamed('/login');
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
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.05,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: screenHeight * 0.02),
                Center(
                  child: Text(
                    "Kayıt olmak için lütfen bilgilerinizi girin.",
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
                Center(
                  child: GestureDetector(
                    onTap: _showImageSourceDialog,
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: screenWidth * 0.15,
                          backgroundColor: Colors.grey[300],
                          backgroundImage:
                              _image != null ? FileImage(_image!) : null,
                          child: _image == null
                              ? const Icon(
                                  Icons.camera_alt,
                                  size: 50,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                        SizedBox(height: screenHeight * 0.02),
                        Text(
                          "Profil Fotoğrafı Ekle",
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: screenWidth * 0.045,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.03),
                _buildTextField(
                  controller: _fullNameController,
                  label: "Ad ve Soyad",
                  hint: "Ad ve Soyad",
                ),
                SizedBox(height: screenHeight * 0.03),
                _buildDepartmentDropdown(),
                SizedBox(height: screenHeight * 0.03),
                _buildDropdownField(),
                SizedBox(height: screenHeight * 0.1),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE73232),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: EdgeInsets.symmetric(
                        vertical: screenHeight * 0.02,
                      ),
                    ),
                    child: Text(
                      "Devam Et",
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          color: Colors.black,
        ),
        hintText: hint,
        hintStyle: const TextStyle(
          color: Colors.grey,
        ),
        suffixStyle: const TextStyle(
          color: Colors.black,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Color(0xFFE73232)),
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  Widget _buildDepartmentDropdown() {
    return GestureDetector(
      onTap: _showDepartmentPicker,
      child: AbsorbPointer(
        child: TextFormField(
          decoration: InputDecoration(
            labelText: "Bölümünüz",
            labelStyle: const TextStyle(color: Colors.black),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Color(0xFFE73232)),
              borderRadius: BorderRadius.circular(10),
            ),
            suffixIcon: const Icon(Icons.arrow_drop_down),
          ),
          controller: TextEditingController(text: _selectedDepartment ?? ''),
          validator: (value) =>
              value == null || value.isEmpty ? 'Lütfen bölümünüzü seçin' : null,
          readOnly: true,
        ),
      ),
    );
  }

  Widget _buildDropdownField() {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: "Sınıfınız",
        labelStyle: const TextStyle(color: Colors.black),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Color(0xFFE73232)),
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      value: _selectedClass,
      items: _classOptions.map((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value),
        );
      }).toList(),
      onChanged: (String? newValue) {
        setState(() {
          _selectedClass = newValue;
        });
      },
    );
  }
}
