// FILE: lib/screens/search_screen.dart
import 'package:flutter/material.dart';
import 'package:wisata_candi/data/wisata_candi.dart';
import 'package:wisata_candi/models/candi.dart';
import 'package:wisata_candi/screens/details_screen.dart';
import 'package:wisata_candi/widget/transition.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  List<Candi> get _results {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return candiList;
    return candiList
        .where((c) =>
            c.name.toLowerCase().contains(q) ||
            c.location.toLowerCase().contains(q))
        .toList();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: Column(
              children: [
                // Search bar turun dari atas
                FadeSlideIn(
                  offset: const Offset(0, -24),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: TextField(
                      controller: _controller,
                      onChanged: (v) => setState(() => _query = v),
                      decoration: InputDecoration(
                        hintText: 'Cari candi...',
                        prefixIcon: const Icon(Icons.search),
                        // Tombol hapus muncul/hilang dengan animasi
                        suffixIcon: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          transitionBuilder: (child, animation) =>
                              ScaleTransition(scale: animation, child: child),
                          child: _query.isEmpty
                              ? const SizedBox(key: ValueKey('kosong'))
                              : IconButton(
                                  key: const ValueKey('hapus'),
                                  icon: const Icon(Icons.close),
                                  onPressed: () {
                                    _controller.clear();
                                    setState(() => _query = '');
                                  },
                                ),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ),

                // Hasil: berganti halus saat teks berubah
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: results.isEmpty
                        ? Center(
                            key: const ValueKey('tidak-ada'),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0.3, end: 1),
                                  duration: const Duration(milliseconds: 600),
                                  curve: Curves.elasticOut,
                                  builder: (context, v, child) =>
                                      Transform.scale(scale: v, child: child),
                                  child: Icon(
                                    Icons.search_off,
                                    size: 64,
                                    color: Colors.deepPurple.shade200,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const FadeSlideIn(
                                  index: 1,
                                  child: Text('Candi tidak ditemukan'),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            key: ValueKey(_query),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            itemCount: results.length,
                            itemBuilder: (context, index) {
                              final candi = results[index];
                              return FadeSlideIn(
                                index: index,
                                child: ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Hero(
                                    tag: candi.imageAsset,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.asset(
                                        candi.imageAsset,
                                        width: 80,
                                        height: 48,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  title: Text(candi.name),
                                  subtitle: Text(candi.location),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          DetailScreen(candi: candi),
                                    ),
                                  ),
                                ),
                              );
                            },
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