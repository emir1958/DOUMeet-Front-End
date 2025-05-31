// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:get/get.dart'; // Get paketini import edin
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

class ChannelChatPage extends StatefulWidget {
  const ChannelChatPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _ChatPageState createState() => _ChatPageState();
}

class _ChatPageState extends State<ChannelChatPage> {
  final TextEditingController _messageController = TextEditingController();
  bool _isMessageTyped = false;

  // Statik mesaj verileri
  final List<Map<String, dynamic>> messages = [
    {
      'userId': 1,
      'userName': 'Ahmet Yılmaz',
      'profileImage': 'lib/assets/image/ben.jpg',
      'message': 'Merhaba arkadaşlar, nasılsınız?',
      'time': '10:30',
      'isMe': false,
      'isLocalImage': true,
    },
    {
      'userId': 2,
      'userName': 'Ayşe Demir',
      'profileImage': 'https://10.0.2.2:7171/uploads/No_image.jpg',
      'message': 'İyiyim, teşekkürler! Sen nasılsın?',
      'time': '10:32',
      'isMe': false,
      'isLocalImage': false,
    },
    {
      'userId': 3,
      'userName': 'Mehmet Kaya',
      'profileImage': 'https://10.0.2.2:7171/uploads/No_image.jpg',
      'message': 'Ben de iyiyim, bugün dersler nasıl gidiyor?',
      'time': '10:35',
      'isMe': false,
      'isLocalImage': false,
    },
    {
      'userId': 4,
      'userName': 'Zeynep Şahin',
      'profileImage': 'https://10.0.2.2:7171/uploads/No_image.jpg',
      'message': 'Algoritma dersi biraz zorlayıcı oluyor.',
      'time': '10:40',
      'isMe': false,
      'isLocalImage': false,
    },
  ];

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles();
      if (result != null && result.files.isNotEmpty) {
        final filePath = result.files.first.path;
        // ignore: avoid_print
        print("File selected: $filePath");
      } else {
        // ignore: avoid_print
        print("File selection canceled");
      }
    } catch (e) {
      // ignore: avoid_print
      print("Error picking file: $e");
    }
  }

  Future<void> _pickImageFromGallery() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      // ignore: avoid_print
      print("Image selected: ${image.path}");
    } else {
      // ignore: avoid_print
      print("Image selection canceled");
    }
  }

  Future<void> _captureImageWithCamera() async {
    final ImagePicker picker = ImagePicker();
    final XFile? photo = await picker.pickImage(source: ImageSource.camera);
    if (photo != null) {
      // ignore: avoid_print
      print("Photo captured: ${photo.path}");
    } else {
      // ignore: avoid_print
      print("Photo capture canceled");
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisAlignment: message['isMe'] ? MainAxisAlignment.end : MainAxisAlignment.start,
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
                radius: 20,
                backgroundColor: Colors.transparent,
                child: ClipOval(
                  child: message['isLocalImage']
                      ? Image.asset(
                          message['profileImage'],
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                        )
                      : Image.network(
                          message['profileImage'],
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Image.asset(
                              'lib/assets/image/No_image.jpg',
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                            );
                          },
                        ),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: message['isMe'] ? const Color(0xFFE73232) : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft: Radius.circular(message['isMe'] ? 20 : 5),
                  bottomRight: Radius.circular(message['isMe'] ? 5 : 20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
                border: !message['isMe']
                    ? Border.all(
                        color: Colors.grey.shade300,
                        width: 1,
                      )
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!message['isMe'])
                    Text(
                      message['userName'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  Text(
                    message['message'],
                    style: TextStyle(
                      color: message['isMe'] ? Colors.white : Colors.black87,
                      fontSize: 16,
                      fontWeight: message['isMe'] ? FontWeight.w500 : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message['time'],
                    style: TextStyle(
                      fontSize: 11,
                      color: message['isMe'] ? Colors.white70 : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Arka plan resmi
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('lib/assets/image/chatScreen.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          // İçerik
          Column(
            children: [
              GestureDetector(
                onTap: () {
                  // Yönlendirme işlemini Get.toNamed ile yapıyoruz
                  Get.toNamed('/channelInfo');
                },
                child: AppBar(
                  backgroundColor: const Color(0xFFE73232),
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  title: Row(
                    children: [
                      GestureDetector(
                        child: const CircleAvatar(
                          backgroundImage:
                              AssetImage('lib/assets/image/sinek.jpg'),
                          radius: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Yazılım Mühendisliği 4. sınıf',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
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
                          onPressed: () {
                            if (_messageController.text.trim().isNotEmpty) {
                              setState(() {
                                messages.add({
                                  'userId': 5, // Kendi ID'niz
                                  'userName': 'Ben',
                                  'profileImage': 'https://10.0.2.2:7171/uploads/No_image.jpg',
                                  'message': _messageController.text,
                                  'time': '${DateTime.now().hour}:${DateTime.now().minute}',
                                  'isMe': true,
                                });
                              });
                              _messageController.clear();
                              _onMessageChanged("");
                            }
                          },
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
}
