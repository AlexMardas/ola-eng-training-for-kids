import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mime/mime.dart';

class LessonImagesScreen extends StatefulWidget {
  const LessonImagesScreen({
    super.key,
    required this.lessonId,
    required this.title,
    required this.isTeacher,
  });
  final String lessonId;
  final String title;
  final bool isTeacher;

  @override
  State<LessonImagesScreen> createState() => _LessonImagesScreenState();
}

class _LessonImagesScreenState extends State<LessonImagesScreen> {
  final storage = FirebaseStorage.instance;
  List<Reference> images = [];
  bool loading = true;
  bool busy = false;
  String? error;

  Reference _slot(int index) =>
      storage.ref('lesson_images/${widget.lessonId}/$index');

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final found = <Reference>[];
      for (var i = 0; i < 5; i++) {
        final ref = _slot(i);
        try {
          await ref.getMetadata();
          found.add(ref);
        } on FirebaseException catch (e) {
          if (e.code != 'object-not-found') rethrow;
        }
      }
      if (mounted) {
        setState(() {
          images = found;
          error = null;
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          error = 'Could not load images. Check your connection and try again.';
          loading = false;
        });
      }
    }
  }

  Future<void> _attach() async {
    if (busy) return;
    try {
      final selection = await FilePicker.pickFiles(
        type: FileType.image,
        compressionQuality: 0,
        darwinOptions: const DarwinOptions(
          assetRepresentationMode: DarwinAssetRepresentationMode.current,
        ),
      );
      if (selection.isEmpty || !mounted) return;
      final free = [
        for (var i = 0; i < 5; i++)
          if (!images.any((ref) => ref.name == '$i')) i,
      ];
      if (selection.length > free.length) {
        setState(
          () => error =
              'You can attach up to 5 images. Available slots: ${free.length}.',
        );
        return;
      }
      setState(() {
        busy = true;
        error = null;
      });
      for (var i = 0; i < selection.length; i++) {
        final file = selection[i];
        final bytes = await file.readAsBytes();
        final mime = lookupMimeType(file.name, headerBytes: bytes);
        if (mime == null || !mime.startsWith('image/')) {
          throw StateError('Unsupported image type');
        }
        await _slot(free[i]).putData(
          bytes,
          SettableMetadata(
            contentType: mime,
            customMetadata: {'originalName': file.name},
          ),
        );
      }
      await _load();
    } catch (_) {
      await _load();
      if (mounted) {
        setState(
          () => error = 'Some images could not be uploaded. Please check the files and try again.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _delete(Reference ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove image?'),
        content: const Text('This image will be removed from the lesson.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => busy = true);
    try {
      await ref.delete();
      await _load();
    } catch (_) {
      if (mounted) setState(() => error = 'Could not remove the image.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Lesson images (${images.length}/5)',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (widget.isTeacher)
                  FilledButton.icon(
                    onPressed: loading || busy || images.length >= 5
                        ? null
                        : _attach,
                    icon: const Icon(Icons.attach_file),
                    label: const Text('Attach images'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (busy || loading) const LinearProgressIndicator(),
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(error!, style: const TextStyle(color: Colors.red)),
              TextButton(
                onPressed: busy ? null : _load,
                child: const Text('Retry'),
              ),
            ],
            if (!loading && images.isEmpty && error == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 36),
                child: Text('No images attached yet.'),
              ),
            for (final image in images)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: _ImageCard(
                  key: ValueKey(image.fullPath),
                  reference: image,
                  canDelete: widget.isTeacher && !busy,
                  onDelete: () => _delete(image),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _ImageCard extends StatelessWidget {
  const _ImageCard({
    super.key,
    required this.reference,
    required this.canDelete,
    required this.onDelete,
  });
  final Reference reference;
  final bool canDelete;
  final VoidCallback onDelete;

  Future<(FullMetadata, Uint8List?)> _read() async {
    final metadata = await reference.getMetadata();
    return (metadata, await reference.getData(metadata.size ?? 0));
  }

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: FutureBuilder<(FullMetadata, Uint8List?)>(
        future: _read(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Text('Could not display image.');
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final (metadata, bytes) = snapshot.data!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      metadata.customMetadata?['originalName'] ?? 'Image',
                    ),
                  ),
                  if (canDelete)
                    IconButton(
                      onPressed: onDelete,
                      tooltip: 'Remove image',
                      icon: const Icon(Icons.delete_outline),
                    ),
                ],
              ),
              if (bytes != null)
                Image.memory(
                  bytes,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Text(
                    'This image format cannot be previewed on this device.',
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}
