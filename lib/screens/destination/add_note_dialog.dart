import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/note_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/destination_provider.dart';

class AddNoteDialog extends ConsumerStatefulWidget {
  final String destinationId;

  const AddNoteDialog({super.key, required this.destinationId});

  @override
  ConsumerState<AddNoteDialog> createState() => _AddNoteDialogState();
}

class _AddNoteDialogState extends ConsumerState<AddNoteDialog> {
  final _controller = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final authState = ref.read(authStateProvider).value;
      if (authState == null) return;

      final user = ref.read(currentUserProvider).value;

      final note = Note(
        id: '',
        destinationId: widget.destinationId,
        userId: authState.uid,
        userName: user?.displayName ?? authState.displayName ?? 'Anonym',
        text: text,
        timestamp: DateTime.now(),
      );

      await ref.read(firestoreServiceProvider).createOrReplaceNote(note);

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notat lagt til'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Feil: $e')),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Legg til notat'),
      content: TextField(
        controller: _controller,
        maxLength: 200,
        maxLines: 3,
        autofocus: true,
        decoration: const InputDecoration(
          hintText: 'F.eks. glatt terreng, mye vind...',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('Avbryt'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Legg til',
                  style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
