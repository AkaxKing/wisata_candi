// FILE: lib/screens/details_screen.dart
import 'package:flutter/material.dart';
import 'package:wisata_candi/data/auth_service.dart';
import 'package:wisata_candi/models/candi.dart';
import 'package:wisata_candi/widget/transition.dart';

class DetailScreen extends StatefulWidget {
  final Candi candi;

  const DetailScreen({super.key, required this.candi});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  @override
  Widget build(BuildContext context) {
    final bool isFavorite = AuthService.isFavorite(widget.candi.name);

    return Scaffold(
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Gambar utama + tombol back
                Stack(
                  children: [
                    Hero(
                      tag: widget.candi.imageAsset,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.asset(
                            widget.candi.imageAsset,
                            width: double.infinity,
                            height: 300,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 32,
                      ),
                      child: FadeSlideIn(
                        offset: const Offset(-20, 0),
                        child: Container(
                          decoration: BoxDecoration(
                            color:
                                Colors.deepPurple[100]?.withValues(alpha: 0.8),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.arrow_back),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // Informasi candi
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),

                      // Nama + tombol favorit
                      FadeSlideIn(
                        index: 1,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                widget.candi.name,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                AuthService.toggleFavorite(widget.candi.name);
                                setState(() {});
                              },
                              icon: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 350),
                                transitionBuilder: (child, animation) =>
                                    ScaleTransition(
                                  scale: CurvedAnimation(
                                    parent: animation,
                                    curve: Curves.elasticOut,
                                  ),
                                  child: child,
                                ),
                                child: Icon(
                                  isFavorite
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  key: ValueKey(isFavorite),
                                  color: isFavorite ? Colors.red : Colors.grey,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Lokasi
                      FadeSlideIn(
                        index: 2,
                        child: Row(
                          children: [
                            const Icon(Icons.place,
                                color: Colors.red, size: 20),
                            const SizedBox(width: 8),
                            const SizedBox(
                              width: 75,
                              child: Text(
                                'Lokasi',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            Expanded(
                                child: Text(': ${widget.candi.location}')),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Dibangun
                      FadeSlideIn(
                        index: 3,
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_month,
                                color: Colors.blue, size: 20),
                            const SizedBox(width: 8),
                            const SizedBox(
                              width: 75,
                              child: Text(
                                'Dibangun',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            Expanded(child: Text(': ${widget.candi.built}')),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Tipe
                      FadeSlideIn(
                        index: 4,
                        child: Row(
                          children: [
                            const Icon(Icons.house,
                                color: Colors.green, size: 20),
                            const SizedBox(width: 8),
                            const SizedBox(
                              width: 75,
                              child: Text(
                                'Tipe',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            Expanded(child: Text(': ${widget.candi.type}')),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Divider(color: Colors.deepPurple.shade100),
                      const SizedBox(height: 12),

                      // Deskripsi
                      FadeSlideIn(
                        index: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Deskripsi',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.candi.description,
                              style: const TextStyle(height: 1.5),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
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