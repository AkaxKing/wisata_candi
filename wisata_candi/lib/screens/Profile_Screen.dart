// FILE: lib/screens/Profile_Screen.dart
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wisata_candi/data/auth_service.dart';
import 'package:wisata_candi/widget/transition.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const String _prefKey = 'profile_image_path';

  final ImagePicker _picker = ImagePicker();
  String? _profileImagePath;

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
  }

  // Ambil path gambar yang tersimpan
  Future<void> _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString(_prefKey);
    if (!mounted) return;
    if (path != null && (kIsWeb || File(path).existsSync())) {
      setState(() => _profileImagePath = path);
    }
  }

  // Ambil gambar dari kamera / galeri lalu simpan path-nya
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 85,
      );
      if (picked == null) return; // dibatalkan

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, picked.path);

      if (!mounted) return;
      setState(() => _profileImagePath = picked.path);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal mengambil gambar')),
      );
    }
  }

  // Pilihan sumber gambar
  void _showPickerSheet() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Ambil dari kamera'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Pilih dari galeri'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  ImageProvider? get _avatarImage {
    final path = _profileImagePath;
    if (path == null) return null;
    return kIsWeb ? NetworkImage(path) : FileImage(File(path));
  }

  @override
  Widget build(BuildContext context) {
    final name = AuthService.currentName;
    final username = AuthService.currentUsername ?? '-';

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Profil Pengguna',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.deepPurple,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              children: [
                // Header + foto profil
                SizedBox(
                  height: 162, // 50 (jarak atas foto) + 112 (tinggi foto)
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: 110,
                        child: FadeSlideIn(
                          offset: const Offset(0, -30),
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.deepPurple,
                              borderRadius: BorderRadius.vertical(
                                bottom: Radius.circular(32),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 50,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.3, end: 1),
                          duration: const Duration(milliseconds: 800),
                          curve: Curves.elasticOut,
                          builder: (context, v, child) =>
                              Transform.scale(scale: v, child: child),
                          child: SizedBox(
                            width: 112,
                            height: 112,
                            child: Stack(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black12,
                                        blurRadius: 10,
                                        offset: Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  // Foto berganti dengan fade saat diubah
                                  child: AnimatedSwitcher(
                                    duration:
                                        const Duration(milliseconds: 400),
                                    child: CircleAvatar(
                                      key: ValueKey(_profileImagePath),
                                      radius: 52,
                                      backgroundColor:
                                          Colors.deepPurple.shade50,
                                      backgroundImage: _avatarImage,
                                      child: _profileImagePath == null
                                          ? const Icon(
                                              Icons.person,
                                              size: 56,
                                              color: Colors.deepPurple,
                                            )
                                          : null,
                                    ),
                                  ),
                                ),
                                // Tombol kamera
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.deepPurple,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: Colors.white, width: 2),
                                    ),
                                    child: IconButton(
                                      onPressed: _showPickerSheet,
                                      icon: const Icon(
                                        Icons.photo_camera,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                      tooltip: 'Ubah foto profil',
                                      constraints: const BoxConstraints(
                                        minWidth: 36,
                                        minHeight: 36,
                                      ),
                                      padding: EdgeInsets.zero,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Nama dan username
                FadeSlideIn(
                  index: 1,
                  child: Text(
                    name.isNotEmpty ? name : 'Pengguna',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                FadeSlideIn(
                  index: 2,
                  child: Text(
                    '@$username',
                    style: TextStyle(fontSize: 15, color: Colors.grey[600]),
                  ),
                ),
                const SizedBox(height: 24),

                // Kartu info akun
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        FadeSlideIn(
                          index: 3,
                          child: ListTile(
                            leading: const Icon(Icons.badge,
                                color: Colors.deepPurple),
                            title: const Text(
                              'Nama Lengkap',
                              style:
                                  TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            subtitle: Text(
                              name.isNotEmpty ? name : '-',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16),
                        FadeSlideIn(
                          index: 4,
                          child: ListTile(
                            leading: const Icon(Icons.alternate_email,
                                color: Colors.amber),
                            title: const Text(
                              'Username',
                              style:
                                  TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            subtitle: Text(
                              username,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16),
                        const FadeSlideIn(
                          index: 5,
                          child: ListTile(
                            leading: Icon(Icons.verified_user,
                                color: Colors.green),
                            title: Text(
                              'Status Akun',
                              style:
                                  TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            subtitle: Text(
                              'Aktif',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.green,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                // Tombol Sign Out
                FadeSlideIn(
                  index: 6,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.logout, color: Colors.red),
                        label: const Text(
                          'Sign Out',
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.red),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          AuthService.signOut();
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            '/signin',
                            (route) => false,
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}