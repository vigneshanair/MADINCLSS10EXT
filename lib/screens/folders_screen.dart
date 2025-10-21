import 'dart:math';
import 'package:flutter/material.dart';
import '../repositories/folder_repository.dart';
import '../repositories/card_repository.dart';
import '../models/folder.dart';
import 'cards_screen.dart';
import '../widgets/ui_bits.dart';

class FoldersScreen extends StatefulWidget {
  const FoldersScreen({super.key});

  @override
  State<FoldersScreen> createState() => _FoldersScreenState();
}

class _FoldersScreenState extends State<FoldersScreen> {
  final _folderRepo = FolderRepository();
  final _cardRepo = CardRepository();
  List<FolderEntity> _folders = [];
  Map<int, int> _counts = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final folders = await _folderRepo.getAllFolders();
    final counts = <int, int>{};
    for (final f in folders) {
      counts[f.id!] = await _cardRepo.countByFolder(f.id!);
    }
    setState(() {
      _folders = folders;
      _counts = counts;
      _loading = false;
    });
  }

  Future<void> _renameFolder(FolderEntity f) async {
    final controller = TextEditingController(text: f.name);
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Rename folder'),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              final updated = FolderEntity(
                id: f.id,
                name: controller.text.trim().isEmpty
                    ? f.name
                    : controller.text.trim(),
                previewImage: f.previewImage,
                createdAt: f.createdAt,
              );
              await _folderRepo.updateFolder(updated);
              if (mounted) Navigator.pop(context);
              _load();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteFolder(FolderEntity f) async {
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete folder'),
        content: const Text('This deletes the folder and its cards.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton.tonal(
            onPressed: () async {
              await _folderRepo.deleteFolder(f.id!);
              if (mounted) Navigator.pop(context);
              _load();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.medium(
            title: const Text('Card Organizer'),
            actions: [
              IconButton(
                  onPressed: _load,
                  tooltip: 'Refresh',
                  icon: const Icon(Icons.refresh)),
            ],
            flexibleSpace: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [cs.primary.withOpacity(.10), Colors.transparent],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          if (_loading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: .90,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, i) {
                    final f = _folders[i];
                    final count = _counts[f.id!] ?? 0;
                    // small rotation for style; ensure double
                    final double tilt =
                        ((i.isEven ? -1 : 1) * min(0.015 * (i + 1), 0.06))
                            .toDouble();

                    return InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder: (_, __, ___) => CardsScreen(folder: f),
                            transitionsBuilder: (_, a, __, child) =>
                                FadeTransition(opacity: a, child: child),
                          ),
                        );
                        _load();
                      },
                      child: GlassTile(
                        child: Card(
                          elevation: 0,
                          child: Column(
                            children: [
                              Expanded(
                                child: f.previewImage != null
                                    ? Hero(
                                        tag: 'folder_${f.id}',
                                        child: Transform.rotate(
                                          angle: tilt.toDouble(), // <-- the fix
                                          child: Image.asset(
                                            f.previewImage!,
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                          ),
                                        ),
                                      )
                                    : Container(color: Colors.grey.shade200),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(14, 10, 14, 12),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(f.name,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 16)),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              SuitBadge(f.name),
                                              const SizedBox(width: 10),
                                              CountPill('$count cards',
                                                  color: suitColor(f.name)),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    PopupMenuButton<String>(
                                      tooltip: 'More',
                                      onSelected: (v) {
                                        if (v == 'rename') _renameFolder(f);
                                        if (v == 'delete') _deleteFolder(f);
                                      },
                                      itemBuilder: (context) => const [
                                        PopupMenuItem(
                                            value: 'rename',
                                            child: ListTile(
                                                leading: Icon(Icons.edit),
                                                title: Text('Rename'))),
                                        PopupMenuItem(
                                            value: 'delete',
                                            child: ListTile(
                                                leading: Icon(Icons.delete),
                                                title: Text('Delete'))),
                                      ],
                                      icon: const Icon(Icons.more_horiz),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                  childCount: _folders.length,
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: Container(
        height: 54,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: cs.surface, boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(.05),
              blurRadius: 10,
              offset: const Offset(0, -4)),
        ]),
        child: Text(
          'Tap a folder to manage cards  ·  Long-press a card to delete',
          style: TextStyle(
              color: cs.onSurface.withOpacity(.65),
              fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
