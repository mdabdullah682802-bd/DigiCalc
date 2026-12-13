import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  String _query = '';
  final List<_NoteItem> _notes = [
    _NoteItem(
      title: 'Binary Tree Traversals',
      subject: 'Algorithms',
      body: 'Inorder (L-Root-R), Preorder (Root-L-R), Postorder (L-R-Root).',
      bookmarked: true,
    ),
    _NoteItem(
      title: 'Matrix Diagonalization',
      subject: 'Linear Algebra',
      body: 'A = P D P^-1 when A has n linearly independent eigenvectors.',
      bookmarked: false,
    ),
  ];

  void _createNoteDialog() {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Study Note'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: bodyCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Content'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (titleCtrl.text.trim().isEmpty) return;
              setState(() {
                _notes.insert(
                  0,
                  _NoteItem(
                    title: titleCtrl.text.trim(),
                    subject: 'General',
                    body: bodyCtrl.text.trim(),
                    bookmarked: false,
                  ),
                );
              });
              Navigator.of(context).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _notes.where((n) {
      final q = _query.toLowerCase();
      return n.title.toLowerCase().contains(q) ||
          n.subject.toLowerCase().contains(q) ||
          n.body.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Notes & Resources')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createNoteDialog,
        icon: const Icon(Icons.note_add_outlined),
        label: const Text('New Note'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          TextField(
            decoration: const InputDecoration(
              hintText: 'Search notes...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: AppSpacing.md),
          ...filtered.map((note) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            note.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            note.bookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            color: AppColors.primary,
                          ),
                          onPressed: () =>
                              setState(() => note.bookmarked = !note.bookmarked),
                        ),
                      ],
                    ),
                    Text(
                      note.subject,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: AppColors.primary,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      note.body,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _NoteItem {
  _NoteItem({
    required this.title,
    required this.subject,
    required this.body,
    required this.bookmarked,
  });

  final String title;
  final String subject;
  final String body;
  bool bookmarked;
}
