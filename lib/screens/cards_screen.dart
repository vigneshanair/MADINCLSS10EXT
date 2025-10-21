import 'package:flutter/material.dart';
import '../models/folder.dart';
import '../models/card_entity.dart';
import '../repositories/card_repository.dart';
import '../repositories/folder_repository.dart';
import '../widgets/ui_bits.dart';

class CardsScreen extends StatefulWidget {
  final FolderEntity folder;
  const CardsScreen({super.key, required this.folder});

  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  final _cardRepo = CardRepository();
  final _folderRepo = FolderRepository();
  List<CardEntity> _cards = [];
  bool _loading = true;
  String _sort = 'Recent';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    var cards = await _cardRepo.getCardsByFolder(widget.folder.id!);
    if (_sort == 'A→Z') {
      cards.sort((a, b) => a.name.compareTo(b.name));
    }
    setState(() {
      _cards = cards;
      _loading = false;
    });
  }

  Future<void> _addCard() async {
    final count = await _cardRepo.countByFolder(widget.folder.id!);
    if (count >= 6) {
      _alert('This folder can only hold 6 cards.');
      return;
    }

    final pool = await _cardRepo.getUnassignedBySuit(widget.folder.name);
    if (pool.isEmpty) {
      _alert('No unassigned ${widget.folder.name} cards left.');
      return;
    }

    final picked = await showModalBottomSheet<CardEntity>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _CardPickerSheet(cards: pool, suit: widget.folder.name),
    );

    if (picked == null) return;

    final updated = CardEntity(
      id: picked.id,
      name: picked.name,
      suit: picked.suit,
      imageUrl: picked.imageUrl,
      imageBytes: picked.imageBytes,
      folderId: widget.folder.id,
      createdAt: picked.createdAt,
    );
    await _cardRepo.updateCard(updated);
    if (_cards.isEmpty) {
      await _folderRepo.updatePreviewImage(widget.folder.id!, picked.imageUrl);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Added ${picked.name}')),
      );
    }
    _load();
  }

  Future<void> _editCard(CardEntity c) async {
    final nameCtrl = TextEditingController(text: c.name);
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit card'),
        content: TextField(
            controller: nameCtrl,
            decoration: const InputDecoration(labelText: 'Name')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              final updated = CardEntity(
                id: c.id,
                name: nameCtrl.text.trim().isEmpty
                    ? c.name
                    : nameCtrl.text.trim(),
                suit: c.suit,
                imageUrl: c.imageUrl,
                imageBytes: c.imageBytes,
                folderId: c.folderId,
                createdAt: c.createdAt,
              );
              await _cardRepo.updateCard(updated);
              if (mounted) Navigator.pop(context);
              _load();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteCard(CardEntity c) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Remove card?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (c.imageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(c.imageUrl!, height: 140),
              ),
            const SizedBox(height: 12),
            Text('Delete ${c.name} from ${widget.folder.name}?'),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton.tonal(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (confirm != true) return;

    await _cardRepo.deleteCard(c.id!);
    final remaining = await _cardRepo.countByFolder(widget.folder.id!);
    if (remaining < 3) {
      _alert('You need at least 3 cards in this folder.');
    }

    if (_cards.isNotEmpty && _cards.first.id == c.id) {
      final refreshed = await _cardRepo.getCardsByFolder(widget.folder.id!);
      await _folderRepo.updatePreviewImage(
        widget.folder.id!,
        refreshed.isNotEmpty ? refreshed.first.imageUrl : null,
      );
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Deleted ${c.name}')),
      );
    }
    _load();
  }

  void _alert(String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Notice'),
        content: Text(msg),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text('OK'))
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
            title: Hero(
              tag: 'folder_${widget.folder.id}',
              child: Text(widget.folder.name,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800)),
            ),
            actions: [
              PopupMenuButton<String>(
                onSelected: (v) {
                  setState(() => _sort = v);
                  _load();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'Recent', child: Text('Sort: Recent')),
                  PopupMenuItem(value: 'A→Z', child: Text('Sort: A→Z')),
                ],
                icon: const Icon(Icons.sort_rounded),
              ),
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
          else if (_cards.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.style_outlined, size: 38),
                    const SizedBox(height: 10),
                    Text('No cards yet',
                        style: TextStyle(
                            color: cs.onSurface.withOpacity(.7),
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    const Text('Tap “Add card” to pick from the deck'),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.68,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, i) {
                    final c = _cards[i];
                    return DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(.08),
                              blurRadius: 14,
                              offset: const Offset(0, 8))
                        ],
                      ),
                      child: Card(
                        elevation: 0,
                        child: InkWell(
                          onTap: () => _editCard(c),
                          onLongPress: () => _deleteCard(c),
                          borderRadius: BorderRadius.circular(20),
                          child: Column(
                            children: [
                              Expanded(
                                child: c.imageUrl != null
                                    ? ClipRRect(
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(20),
                                          topRight: Radius.circular(20),
                                        ),
                                        child: Image.asset(c.imageUrl!,
                                            fit: BoxFit.cover,
                                            width: double.infinity),
                                      )
                                    : Container(color: Colors.grey.shade200),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(10, 8, 10, 8),
                                child: Text(
                                  c.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                  childCount: _cards.length,
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addCard,
        icon: const Icon(Icons.add),
        label: const Text('Add card'),
      ),
    );
  }
}

class _CardPickerSheet extends StatelessWidget {
  final List<CardEntity> cards;
  final String suit;
  const _CardPickerSheet({required this.cards, required this.suit});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Pick a $suit card',
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 12),
            SizedBox(
              height: 210,
              child: GridView.builder(
                scrollDirection: Axis.horizontal,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 1,
                  mainAxisSpacing: 12,
                  childAspectRatio: .68,
                ),
                itemCount: cards.length,
                itemBuilder: (_, i) {
                  final c = cards[i];
                  return GestureDetector(
                    onTap: () => Navigator.pop(context, c),
                    child: Container(
                      width: 130,
                      decoration: BoxDecoration(
                        color: cs.surface,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(.06),
                              blurRadius: 10,
                              offset: const Offset(0, 6))
                        ],
                      ),
                      child: Column(
                        children: [
                          Expanded(
                            child: c.imageUrl != null
                                ? ClipRRect(
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(16),
                                      topRight: Radius.circular(16),
                                    ),
                                    child: Image.asset(c.imageUrl!,
                                        fit: BoxFit.cover,
                                        width: double.infinity),
                                  )
                                : Container(color: Colors.grey.shade200),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 8),
                            child: Text(
                              c.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Text('Tap a card to add it',
                style: TextStyle(color: cs.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}
