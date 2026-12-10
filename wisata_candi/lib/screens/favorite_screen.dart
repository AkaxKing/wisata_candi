import 'package:flutter/material.dart';
import 'package:wisata_candi/data/auth_service.dart';
import 'package:wisata_candi/data/wisata_candi.dart';
import 'package:wisata_candi/models/candi.dart';
import 'package:wisata_candi/screens/details_screen.dart';
import 'package:wisata_candi/widget/transition.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  @override
  Widget build(BuildContext context) {
    final favorites =
        candiList.where((c) => AuthService.isFavorite(c.name)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Candi Favorit')),
      // Perpindahan kosong <-> berisi dibuat halus
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: favorites.isEmpty
            ? const _EmptyFavorite(key: ValueKey('kosong'))
            : ListView.builder(
                key: const ValueKey('list'),
                padding: const EdgeInsets.all(16),
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  final candi = favorites[index];
                  return _FavoriteItem(
                    key: ValueKey(candi.name),
                    candi: candi,
                    index: index,
                    onOpen: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailScreen(candi: candi),
                      ),
                    ).then((_) => setState(() {})),
                    onRemoved: () {
                      AuthService.toggleFavorite(candi.name);
                      setState(() {});
                    },
                  );
                },
              ),
      ),
    );
  }
}

class _EmptyFavorite extends StatelessWidget {
  const _EmptyFavorite({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.3, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.elasticOut,
            builder: (context, v, child) =>
                Transform.scale(scale: v, child: child),
            child: Icon(
              Icons.favorite_border,
              size: 72,
              color: Colors.deepPurple.shade200,
            ),
          ),
          const SizedBox(height: 12),
          const FadeSlideIn(
            index: 1,
            child: Text('Belum ada candi favorit'),
          ),
        ],
      ),
    );
  }
}

class _FavoriteItem extends StatefulWidget {
  final Candi candi;
  final int index;
  final VoidCallback onOpen;
  final VoidCallback onRemoved;

  const _FavoriteItem({
    super.key,
    required this.candi,
    required this.index,
    required this.onOpen,
    required this.onRemoved,
  });

  @override
  State<_FavoriteItem> createState() => _FavoriteItemState();
}

class _FavoriteItemState extends State<_FavoriteItem> {
  bool _removing = false;

  @override
  Widget build(BuildContext context) {
    final candi = widget.candi;

    return FadeSlideIn(
      index: widget.index,
      // Animasi keluar: pudar lalu menciut
      child: AnimatedOpacity(
        opacity: _removing ? 0 : 1,
        duration: const Duration(milliseconds: 250),
        child: ClipRect(
          child: AnimatedAlign(
            alignment: Alignment.topCenter,
            heightFactor: _removing ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            onEnd: () {
              if (_removing) widget.onRemoved();
            },
            child: Card(
              color: Colors.deepPurple.shade50,
              margin: const EdgeInsets.only(bottom: 8),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: Hero(
                  tag: candi.imageAsset,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      candi.imageAsset,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                title: Text(
                  candi.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(candi.location),
                trailing: IconButton(
                  icon: const Icon(Icons.favorite, color: Colors.red),
                  onPressed: () => setState(() => _removing = true),
                ),
                onTap: widget.onOpen,
              ),
            ),
          ),
        ),
      ),
    );
  }
}