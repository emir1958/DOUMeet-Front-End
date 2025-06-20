// ignore_for_file: file_names
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ChannelChatPage extends StatefulWidget {
  const ChannelChatPage({super.key});

  @override
  _ChatPageState createState() => _ChatPageState();
}

class _ChatPageState extends State<ChannelChatPage> {
  final TextEditingController _messageController = TextEditingController();
  bool _isMessageTyped = false;
  bool _isLoading = true;

  late final String channelName;
  late final String channelImage;
  late final int channelId;
  late final List<Map<String, dynamic>> messages;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final args = Get.arguments as Map<String, dynamic>;
    channelName = args['channelName'] ?? 'Kanal Adı';
    channelImage =
        args['channelImage'] ?? 'https://10.0.2.2:7171/uploads/No_image.jpg';
    channelId = args['channelId'] ?? 0;
    messages = [];
    _loadChannelMessages();
  }

  Future<void> _loadChannelMessages() async {
    try {
      setState(() => _isLoading = true);

      final prefs = await SharedPreferences.getInstance();
      final currentUserId = prefs.getInt('userId'); // Kullanıcı ID'sini al

      print('Current User ID: $currentUserId');
      print(
          'API URL: https://10.0.2.2:7171/api/KanalMesaj/kanalMesajlari/$channelId');

      final response = await http.get(
        Uri.parse(
            'https://10.0.2.2:7171/api/KanalMesaj/kanalMesajlari/$channelId'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> mesajlar = jsonDecode(response.body);
        setState(() {
          messages.clear();
          messages.addAll(mesajlar.map((mesaj) => {
                'userId': mesaj['kullaniciId'],
                'userName': mesaj['kullaniciAdi'],
                'profileImage': mesaj['profilResmi'] ??
                    'https://10.0.2.2:7171/uploads/No_image.jpg',
                'message': mesaj['mesajIcerigi'],
                'time': _formatMessageTime(mesaj['gonderilmeTarihi']),
                'isMe': mesaj['kullaniciId'] ==
                    currentUserId, // SharedPreferences'dan alınan ID ile karşılaştır
                'isLocalImage': false,
              }));
        });
      } else {
        print('Error Status Code: ${response.statusCode}');
        print('Error Response: ${response.body}');

        if (response.statusCode == 404) {
          setState(() {
            messages.clear(); // Mesaj yoksa listeyi temizle
          });
        } else {
          _showErrorDialog(
              'Mesajlar yüklenirken bir hata oluştu\nStatus: ${response.statusCode}');
        }
      }
    } catch (e, stackTrace) {
      print('Exception: $e');
      print('Stack Trace: $stackTrace');
      _showErrorDialog('Mesajlar yüklenirken bir hata oluştu: $e');
    } finally {
      setState(() => _isLoading = false);
      _scrollToBottom();
    }
  }

  String _formatMessageTime(dynamic dateTimeInput) {
    DateTime dateTime;
    if (dateTimeInput is String) {
      dateTime = DateTime.parse(dateTimeInput).toLocal();
    } else if (dateTimeInput is DateTime) {
      dateTime = dateTimeInput.toLocal();
    } else {
      dateTime = DateTime.now();
    }
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _sendMessage(String message) async {
    if (message.trim().isEmpty) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwtToken');
      final currentUserId = prefs.getInt('userId');
      final currentUserName = prefs.getString('fullName') ?? "Siz";
      final currentUserProfile = prefs.getString('profileImageUrl') ??
          'https://10.0.2.2:7171/uploads/No_image.jpg';

      if (token == null) {
        _showErrorDialog("JWT token bulunamadı. Lütfen tekrar giriş yap.");
        return;
      }

      final response = await http.post(
        Uri.parse('https://10.0.2.2:7171/api/KanalMesaj/mesaj-gonder'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'kanalId': channelId,
          'icerik': message,
        }),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final String gonderilmeTarihi = responseData['gonderilmeTarihi'] ??
            DateTime.now().toIso8601String();

        // Önce mesajı local olarak ekle
        setState(() {
          messages.add({
            'userId': currentUserId,
            'userName': currentUserName,
            'profileImage': currentUserProfile,
            'message': message,
            'time': _formatMessageTime(gonderilmeTarihi),
            'isMe': true,
            'isLocalImage': false,
          });
        });

        // Sonra input'u temizle
        _messageController.clear();
        _onMessageChanged("");

        // En son scroll yap
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollToBottom();
        });
      } else {
        _showErrorDialog('Mesaj gönderilemedi\nStatus: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      _showErrorDialog('Mesaj gönderilirken bir hata oluştu: $e');
    }
  }

  Future<void> _uploadImageToChannel(XFile imageFile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwtToken');

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('https://10.0.2.2:7171/api/KanalMesaj/foto-gonder'),
      );

      request.headers['Authorization'] = 'Bearer $token';
      request.fields['kanalId'] = channelId.toString();
      request.files.add(await http.MultipartFile.fromPath(
        'resim',
        imageFile.path,
      ));

      var response = await request.send();

      if (response.statusCode == 200) {
        _loadChannelMessages(); // mesajları yeniden yükle
      } else {
        final responseBody = await response.stream.bytesToString();
        print("Fotoğraf gönderme hatası: $responseBody");
      }
    } catch (e) {
      print("Fotoğraf gönderilirken hata oluştu: $e");
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hata'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles();
      if (result != null && result.files.isNotEmpty) {
        final filePath = result.files.first.path;
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('jwtToken');

        final uri =
            Uri.parse('https://10.0.2.2:7171/api/KanalMesaj/dosya-gonder');
        var request = http.MultipartRequest('POST', uri)
          ..headers['Authorization'] = 'Bearer $token'
          ..fields['kanalId'] = channelId.toString()
          ..files.add(await http.MultipartFile.fromPath('dosya', filePath!));

        final response = await request.send();
        if (response.statusCode == 200) {
          _loadChannelMessages();
        } else {
          final responseBody = await response.stream.bytesToString();
          print("Dosya gönderme hatası: $responseBody");
        }
      }
    } catch (e) {
      print("Dosya gönderilirken hata oluştu: $e");
    }
  }

  Future<void> _pickImageFromGallery() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      await _uploadImageToChannel(image);
    }
  }

  Future<void> _captureImageWithCamera() async {
    final ImagePicker picker = ImagePicker();
    final XFile? photo = await picker.pickImage(source: ImageSource.camera);
    if (photo != null) {
      await _uploadImageToChannel(photo);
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

  Widget _buildMessageBubble(Map<String, dynamic> message) {
    final msg = message['message'].toString();
    Widget content;

    if (msg.startsWith('[img]')) {
      content = Image.network(
        'https://10.0.2.2:7171${msg.replaceFirst('[img]', '')}',
        width: 200,
        fit: BoxFit.cover,
      );
    } else if (msg.startsWith('[file]')) {
      final fileUrl = msg.replaceFirst('[file]', '');
      if (isImageFile(fileUrl)) {
        content = Image.network(
          'https://10.0.2.2:7171$fileUrl',
          width: 200,
          fit: BoxFit.cover,
        );
      } else {
        final fileName = fileUrl.split("/").last;
        content = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.insert_drive_file, color: Colors.white),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                fileName,
                style: TextStyle(
                  color: message['isMe'] ? Colors.white : Colors.black87,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        );
      }
    } else {
      content = Text(
        msg,
        style: TextStyle(
          color: message['isMe'] ? Colors.white : Colors.black87,
          fontSize: 16,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisAlignment:
            message['isMe'] ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message['isMe']) ...[
            GestureDetector(
              onTap: () {
                Get.toNamed('/view_profile', arguments: {
                  'fullName': message['userName'],
                  'profileImageUrl': message['profileImage'],
                  'id': message['userId'],
                });
              },
              child: CircleAvatar(
                radius: 16,
                backgroundColor: Colors.transparent,
                child: ClipOval(
                  child: message['isLocalImage']
                      ? Image.asset(
                          message['profileImage'],
                          width: 32,
                          height: 32,
                          fit: BoxFit.cover,
                        )
                      : Image.network(
                          message['profileImage'],
                          width: 32,
                          height: 32,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Image.asset(
                              'lib/assets/image/No_image.jpg',
                              width: 32,
                              height: 32,
                              fit: BoxFit.cover,
                            );
                          },
                        ),
                ),
              ),
            ),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: message['isMe']
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                if (!message['isMe'])
                  Padding(
                    padding: const EdgeInsets.only(left: 12, bottom: 4),
                    child: Text(
                      message['userName'],
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                Container(
                  margin: EdgeInsets.only(
                    left: message['isMe'] ? 60 : 0,
                    right: message['isMe'] ? 0 : 60,
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: message['isMe']
                        ? const Color(0xFFE73232)
                        : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: Radius.circular(message['isMe'] ? 18 : 4),
                      bottomRight: Radius.circular(message['isMe'] ? 4 : 18),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 2,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      content,
                      const SizedBox(height: 4),
                      Text(
                        message['time'],
                        style: TextStyle(
                          fontSize: 11,
                          color: message['isMe'] ? Colors.white70 : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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
              GestureDetector(
                onTap: () {
                  Get.toNamed('/channelInfo', arguments: {
                    'channelId': channelId,
                    'channelName': channelName,
                    'channelImage': channelImage,
                  });
                },
                child: AppBar(
                  backgroundColor: const Color(0xFFE73232),
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () {
                      Navigator.pop(context, true);
                    },
                  ),
                  title: Row(
                    children: [
                      CircleAvatar(
                        backgroundImage: channelImage.startsWith('http')
                            ? NetworkImage(channelImage) as ImageProvider
                            : AssetImage(channelImage),
                        radius: 20,
                        onBackgroundImageError: (_, __) {
                          // Resim yüklenemezse varsayılan resmi göster
                          const AssetImage('lib/assets/image/No_image.jpg');
                        },
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          channelName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFFE73232),
                        ),
                      )
                    : messages.isEmpty
                        ? const Center(
                            child: Text(
                              'Henüz mesaj yok',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 16,
                              ),
                            ),
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            key: ValueKey(messages.length),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: messages.length,
                            itemBuilder: (context, index) {
                              return _buildMessageBubble(messages[index]);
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
                          textInputAction: TextInputAction.send,
                          onSubmitted: (value) => _sendMessage(value),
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
                          onPressed: () =>
                              _sendMessage(_messageController.text),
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
        lower.endsWith('.gif') ||
        lower.endsWith('.webp');
  }
}
