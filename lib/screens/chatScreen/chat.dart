import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:get/get.dart';
import '../../services/user_service.dart';
import '../../services/message_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  _ChatPageState createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  bool _isMessageTyped = false;
  final UserService _userService = UserService();
  final MessageService _messageService = MessageService();
  Map<String, dynamic>? _userData;
  List<Message> _messages = [];
  bool _isLoading = true;
  int? _currentUserId;
  Map<String, dynamic>? _otherUserData;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    print('Chat Sayfası - Gelen Argümanlar: $args');

    if (args != null) {
      setState(() {
        _userData = args;
        _otherUserData = {
          'id': args['userId'],
          'fullName': args['fullName'],
          'profileImageUrl': args['profileImageUrl'],
        };
      });

      // Önce userId'yi alalım
      _getCurrentUserId().then((id) async {
        if (id != null) {
          setState(() {
            _currentUserId = id;
          });
          await _loadOtherUserData();
          await _loadMessages();
        }
      });

      print('Chat Sayfası - Kullanıcı Verileri: $_userData');
      print('Chat Sayfası - Alıcı ID: ${_userData?['userId']}');
    }
  }

  Future<int?> _getCurrentUserId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('userId');
      print('SharedPreferences\'dan alınan userId: $userId');

      if (userId == null) {
        // Eğer userId null ise, kullanıcıya hata mesajı gösterelim
        Get.snackbar(
          'Hata',
          'Kullanıcı bilgileri yüklenemedi. Lütfen tekrar giriş yapın.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        // Ana sayfaya yönlendirelim
        Get.offAllNamed('/login');
        return null;
      }

      return userId;
    } catch (e) {
      print('userId alınırken hata: $e');
      Get.snackbar(
        'Hata',
        'Kullanıcı bilgileri yüklenirken bir hata oluştu.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return null;
    }
  }

  Future<void> _loadMessages() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwtToken');

      if (token == null) {
        Get.snackbar(
          'Hata',
          'Oturum süresi dolmuş, lütfen tekrar giriş yapın.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      final response = await http.get(
        Uri.parse('https://10.0.2.2:7171/api/Sohbet/mesaj_listesi'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> mesajlar = jsonDecode(response.body);

        final filteredMessages = mesajlar.where((mesaj) {
          final isFromMe = mesaj['gondericiID'] == _currentUserId;
          final isFromOther = mesaj['gondericiID'] == _userData!['userId'];
          final isToMe = mesaj['aliciID'] == _currentUserId;
          final isToOther = mesaj['aliciID'] == _userData!['userId'];

          if ((mesaj['gondericiID'] == _currentUserId &&
                  mesaj['gondericiSildiMi'] == true) ||
              (mesaj['aliciID'] == _currentUserId &&
                  mesaj['aliciSildiMi'] == true)) {
            return false;
          }

          return (isFromMe && isToOther) || (isFromOther && isToMe);
        }).map((mesaj) {
          if (mesaj['herkestenSilindiMi'] == true) {
            mesaj['mesajimiz'] = "Bu mesaj silindi.";
          }

          return Message(
            mesajId: mesaj['mesajID'],
            gondericiId: mesaj['gondericiID'],
            aliciId: mesaj['aliciID'],
            mesajimiz: mesaj['mesajimiz'],
            gonderilenTarih: DateTime.parse(mesaj['gonderilenTarih']),
          );
        }).toList();

        setState(() {
          _messages = filteredMessages;
          _isLoading = false;
        });
      } else {
        throw Exception('Mesajlar yüklenemedi: ${response.statusCode}');
      }
    } catch (e) {
      print('Mesajlar yüklenirken hata: $e');
      setState(() {
        _isLoading = false;
      });
      Get.snackbar(
        'Hata',
        'Mesajlar yüklenemedi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
      // Mesajlar yüklendikten sonra son mesaja scroll yap
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToBottom();
      });
    }
  }

  Future<void> _loadOtherUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwtToken');

      if (token == null) {
        Get.snackbar(
          'Hata',
          'Oturum süresi dolmuş, lütfen tekrar giriş yapın.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      final response = await http.get(
        Uri.parse(
            'https://10.0.2.2:7171/api/Kullanici/${_userData!['userId']}'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final userData = jsonDecode(response.body);
        setState(() {
          _otherUserData = {
            'fullName': userData['adSoyad'],
            'email': userData['email'],
            'profileImageUrl': userData['profilImageUrl'],
            'bolum': userData['bolum'],
            'sinif': userData['sinif'],
            'id': userData['kullaniciID']
          };
        });
      } else {
        throw Exception('Kullanıcı bilgileri yüklenemedi');
      }
    } catch (e) {
      print('Kullanıcı bilgileri yüklenirken hata: $e');
      Get.snackbar(
        'Hata',
        'Kullanıcı bilgileri yüklenemedi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _uploadImage(XFile imageFile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwtToken');
      final aliciId = _userData!['userId'];

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('https://10.0.2.2:7171/api/Sohbet/fotograf_gonder'),
      );

      request.headers['Authorization'] = 'Bearer $token';
      request.fields['aliciID'] = aliciId.toString();
      request.files.add(await http.MultipartFile.fromPath(
        'resim', // backend tarafında bu isimle karşılanacak
        imageFile.path,
      ));

      var response = await request.send();

      if (response.statusCode == 200) {
        _loadMessages(); // yeni resmi içeren mesajları yükle
      } else {
        Get.snackbar('Hata', 'Fotoğraf gönderilemedi.');
      }
    } catch (e) {
      print("Fotoğraf gönderme hatası: $e");
      Get.snackbar('Hata', 'Bir hata oluştu');
    }
  }

  Future<void> _pickImageFromGallery() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      print("Image selected: ${image.path}");
      await _uploadImage(image); // <-- EKLE BUNU!
    } else {
      print("Image selection canceled");
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty || _userData == null) return;

    try {
      if (_currentUserId == null) {
        final userId = await _getCurrentUserId();
        if (userId == null) {
          Get.snackbar(
            'Hata',
            'Kullanıcı bilgileri yüklenemedi. Lütfen tekrar giriş yapın.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          Get.offAllNamed('/login');
          return;
        }
        setState(() {
          _currentUserId = userId;
        });
      }

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwtToken');
      final currentUserName = prefs.getString('fullName') ?? "Siz";
      final currentUserProfile = prefs.getString('profileImageUrl') ??
          'https://10.0.2.2:7171/uploads/No_image.jpg';

      if (token == null) {
        Get.snackbar(
          'Hata',
          'Oturum süresi dolmuş, lütfen tekrar giriş yapın.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      final aliciId = _userData!['userId'];
      if (aliciId == null) {
        throw Exception('Alıcı ID bulunamadı');
      }

      final response = await http.post(
        Uri.parse('https://10.0.2.2:7171/api/Sohbet/mesaj_gonder'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'aliciID': aliciId,
          'mesajimiz': _messageController.text.trim(),
        }),
      );

      if (response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        final String gonderilmeTarihi =
            responseData['gonderilenTarih'] ?? DateTime.now().toIso8601String();

        setState(() {
          _messages.add(Message(
            mesajId: responseData['mesajID'] ?? 0,
            gondericiId: _currentUserId!,
            aliciId: aliciId,
            mesajimiz: _messageController.text.trim(),
            gonderilenTarih: DateTime.parse(gonderilmeTarihi),
          ));
        });

        _messageController.clear();
        _onMessageChanged("");
      } else {
        throw Exception('Mesaj gönderilemedi: ${response.statusCode}');
      }
    } catch (e) {
      print('Mesaj gönderilirken hata: $e');
      Get.snackbar(
        'Hata',
        'Mesaj gönderilemedi: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles();
      if (result != null && result.files.isNotEmpty) {
        final filePath = result.files.first.path!;
        await _uploadFile(filePath); // Yeni fonksiyon
      }
    } catch (e) {
      print("Dosya seçme hatası: $e");
      Get.snackbar('Hata', 'Dosya gönderilemedi');
    }
  }

  Future<void> _uploadFile(String filePath) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwtToken');
      final aliciId = _userData!['userId'];

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('https://10.0.2.2:7171/api/Sohbet/dosya_gonder'),
      );

      request.headers['Authorization'] = 'Bearer $token';
      request.fields['aliciID'] = aliciId.toString();
      request.files.add(await http.MultipartFile.fromPath('resim', filePath));

      var response = await request.send();

      if (response.statusCode == 200) {
        _loadMessages(); // Yenile
      } else {
        Get.snackbar('Hata', 'Dosya gönderilemedi.');
      }
    } catch (e) {
      print("Dosya gönderme hatası: $e");
      Get.snackbar('Hata', 'Dosya gönderilemedi');
    }
  }

  Future<void> _captureImageWithCamera() async {
    final ImagePicker picker = ImagePicker();
    final XFile? photo = await picker.pickImage(source: ImageSource.camera);
    if (photo != null) {
      print("Photo captured: ${photo.path}");
      await _uploadImage(photo); // <-- BUNU EKLE!
    } else {
      print("Photo capture canceled");
    }
  }

  Future<void> _deleteForMe(int mesajId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');

    final response = await http.put(
      Uri.parse('https://10.0.2.2:7171/api/Sohbet/benden_sil/$mesajId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 204) {
      setState(() {
        _messages.removeWhere((m) => m.mesajId == mesajId);
      });
    }
  }

  Future<void> _deleteForEveryone(int mesajId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');

    final response = await http.put(
      Uri.parse('https://10.0.2.2:7171/api/Sohbet/herkesten_sil/$mesajId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 204) {
      setState(() {
        final index = _messages.indexWhere((m) => m.mesajId == mesajId);
        if (index != -1) {
          _messages[index] = Message(
            mesajId: _messages[index].mesajId,
            gondericiId: _messages[index].gondericiId,
            aliciId: _messages[index].aliciId,
            mesajimiz: "Bu mesaj silindi.",
            gonderilenTarih: _messages[index].gonderilenTarih,
          );
        }
      });
    }
  }

  void _onMessageChanged(String value) {
    setState(() {
      _isMessageTyped = value.trim().isNotEmpty;
    });
  }

  void _showOptionsMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
      ),
      builder: (context) {
        return Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo, color: Colors.green),
              title: const Text("Fotoğraflar",
                  style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _pickImageFromGallery();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.blue),
              title:
                  const Text("Kamera", style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _captureImageWithCamera();
              },
            ),
            ListTile(
              leading: const Icon(Icons.folder, color: Colors.orange),
              title: const Text("Dosyalarım",
                  style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _pickFile();
              },
            ),
          ],
        );
      },
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('lib/assets/image/chatScreen.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Column(
            children: [
              AppBar(
                backgroundColor: const Color(0xFFE73232),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () {
                    Navigator.pop(context, true);
                  },
                ),
                title: GestureDetector(
                  onTap: () {
                    if (_otherUserData != null) {
                      Get.toNamed('/view_profile', arguments: _otherUserData);
                    }
                  },
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundImage: _otherUserData != null &&
                                _otherUserData!['profileImageUrl'] != null
                            ? NetworkImage(_otherUserData!['profileImageUrl'])
                            : const AssetImage('lib/assets/image/ben.jpg')
                                as ImageProvider,
                        radius: 20,
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _otherUserData?['fullName'] ?? 'Yükleniyor...',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Çevrimiçi',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(8),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final message = _messages[index];
                          final isMe = message.gondericiId == _currentUserId;

                          // Debug log ekleyelim
                          print('Mesaj ID: ${message.mesajId}');
                          print('Gönderici ID: ${message.gondericiId}');
                          print('Mevcut Kullanıcı ID: $_currentUserId');
                          print('Mesaj benim mi: $isMe');

                          return GestureDetector(
                            onLongPress: () {
                              if (isMe) {
                                showModalBottomSheet(
                                  context: context,
                                  backgroundColor: Colors.transparent,
                                  builder: (ctx) => Container(
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.only(
                                        topLeft: Radius.circular(20),
                                        topRight: Radius.circular(20),
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          margin:
                                              const EdgeInsets.only(top: 10),
                                          width: 40,
                                          height: 4,
                                          decoration: BoxDecoration(
                                            color: Colors.grey[300],
                                            borderRadius:
                                                BorderRadius.circular(2),
                                          ),
                                        ),
                                        const SizedBox(height: 20),
                                        ListTile(
                                          leading: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: Colors.red[50],
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(Icons.delete_outline,
                                                color: Colors.red[400]),
                                          ),
                                          title: const Text(
                                            'Benden Sil',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          subtitle: const Text(
                                            'Bu mesaj sadece sizin sohbetinizden silinecek',
                                            style: TextStyle(fontSize: 12),
                                          ),
                                          onTap: () {
                                            Navigator.of(ctx).pop();
                                            _deleteForMe(message.mesajId);
                                          },
                                        ),
                                        const Divider(height: 0.5),
                                        ListTile(
                                          leading: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: Colors.red[100],
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(Icons.delete_forever,
                                                color: Colors.red[700]),
                                          ),
                                          title: const Text(
                                            'Herkesten Sil',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          subtitle: const Text(
                                            'Bu mesaj tüm katılımcılar için silinecek',
                                            style: TextStyle(fontSize: 12),
                                          ),
                                          onTap: () {
                                            Navigator.of(ctx).pop();
                                            _deleteForEveryone(message.mesajId);
                                          },
                                        ),
                                        const SizedBox(height: 20),
                                      ],
                                    ),
                                  ),
                                );
                              }
                            },
                            child: Align(
                              alignment: isMe
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: Container(
                                margin: const EdgeInsets.symmetric(
                                    vertical: 4, horizontal: 8),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isMe
                                      ? const Color(0xFFE73232)
                                      : Colors.white,
                                  borderRadius: BorderRadius.only(
                                    topLeft: const Radius.circular(20),
                                    topRight: const Radius.circular(20),
                                    bottomLeft: Radius.circular(isMe ? 20 : 5),
                                    bottomRight: Radius.circular(isMe ? 5 : 20),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    (message.mesajimiz.startsWith("[file]") ||
                                            message.mesajimiz
                                                .startsWith("[img]"))
                                        ? isImageFile(message.mesajimiz)
                                            ? Image.network(
                                                'https://10.0.2.2:7171' +
                                                    message.mesajimiz
                                                        .replaceFirst(
                                                            "[file]", "")
                                                        .replaceFirst(
                                                            "[img]", ""),
                                                width: 200,
                                              )
                                            : Row(
                                                children: [
                                                  const Icon(
                                                      Icons.insert_drive_file,
                                                      color: Colors.grey),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: Text(
                                                      message.mesajimiz
                                                          .split("/")
                                                          .last,
                                                      style: TextStyle(
                                                        color: isMe
                                                            ? Colors.white
                                                            : Colors.black87,
                                                        decoration:
                                                            TextDecoration
                                                                .underline,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              )
                                        : Text(
                                            message.mesajimiz,
                                            style: TextStyle(
                                              color: isMe
                                                  ? Colors.white
                                                  : Colors.black87,
                                              fontSize: 16,
                                            ),
                                          ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _formatDate(message.gonderilenTarih),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isMe
                                            ? Colors.white70
                                            : Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.add, color: Colors.grey),
                      onPressed: _showOptionsMenu,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: TextField(
                          controller: _messageController,
                          onChanged: _onMessageChanged,
                          decoration: const InputDecoration(
                            hintText: "Mesajınızı yazın...",
                            border: InputBorder.none,
                            contentPadding:
                                EdgeInsets.symmetric(horizontal: 15),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.camera_alt, color: Colors.grey),
                      onPressed: _captureImageWithCamera,
                    ),
                    const SizedBox(width: 8),
                    if (_isMessageTyped)
                      Container(
                        width: 50,
                        height: 50,
                        decoration: const BoxDecoration(
                          color: Color(0xFFE73232),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.send, color: Colors.white),
                          onPressed: _sendMessage,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  bool isImageFile(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.gif');
  }

  String _formatDate(DateTime date) {
    final localDate = date.toLocal();
    return '${localDate.hour.toString().padLeft(2, '0')}:${localDate.minute.toString().padLeft(2, '0')}';
  }
}
