import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';

class ImageField extends StatefulWidget {
  const ImageField({super.key, required this.onChanged});
  final ValueChanged<Uint8List?> onChanged;
  @override
  State<ImageField> createState() => _ImageFieldState();
}

class _ImageFieldState extends State<ImageField> {
  Uint8List? bytes;
  bool busy = false;
  String? error;
  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LocaleProvider>().language;
    String tr(String en, String ku, String ar) => lang == AppLanguage.english
        ? en
        : lang == AppLanguage.kurdish
            ? ku
            : ar;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      if (bytes != null) Image.memory(bytes!, height: 110, fit: BoxFit.contain),
      if (error != null) Text(error!),
      Row(children: [
        Expanded(
            child: OutlinedButton.icon(
                onPressed: busy
                    ? null
                    : () async {
                        setState(() => busy = true);
                        try {
                          final file = await ImagePicker().pickImage(
                              source: ImageSource.gallery,
                              maxWidth: 1200,
                              maxHeight: 1200,
                              imageQuality: 80);
                          if (file == null) return;
                          final data = await file.readAsBytes();
                          if (data.length > 4 * 1024 * 1024) throw Exception();
                          final codec = await decodeImageFromList(data);
                          codec.dispose();
                          if (mounted) {
                            setState(() {
                              bytes = data;
                              error = null;
                            });
                            widget.onChanged(data);
                          }
                        } catch (_) {
                          if (mounted)
                            setState(() => error = tr(
                                'Choose an image smaller than 4 MB.',
                                'وێنەیەک لە ٤ مێگابایت بچووکتر هەڵبژێرە.',
                                'اختر صورة أصغر من ٤ ميغابايت.'));
                        } finally {
                          if (mounted) setState(() => busy = false);
                        }
                      },
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: Text(tr('Choose image', 'وێنە هەڵبژێرە', 'اختر صورة')))),
        if (bytes != null)
          IconButton(
              onPressed: () {
                setState(() => bytes = null);
                widget.onChanged(null);
              },
              icon: const Icon(Icons.close))
      ])
    ]);
  }
}
