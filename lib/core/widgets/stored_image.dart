import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../repositories/media_repository.dart';

class StoredImage extends StatefulWidget {
  const StoredImage({
    super.key,
    this.path,
    this.legacyUrl,
    required this.fallback,
  });

  final String? path;
  final String? legacyUrl;
  final Widget fallback;

  @override
  State<StoredImage> createState() => _StoredImageState();
}

class _StoredImageState extends State<StoredImage> {
  Future<String>? _url;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(StoredImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) _resolve();
  }

  void _resolve() {
    final path = widget.path;
    _url = path == null
        ? null
        : context.read<MediaRepository>().downloadUrl(path);
  }

  Widget _image(String url) => Image.network(
    url,
    width: double.infinity,
    height: double.infinity,
    fit: BoxFit.cover,
    webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
    errorBuilder: (context, error, stack) => widget.fallback,
  );

  @override
  Widget build(BuildContext context) {
    final future = _url;
    if (future == null) {
      final legacy = widget.legacyUrl;
      return legacy == null || legacy.isEmpty
          ? widget.fallback
          : _image(legacy);
    }
    return FutureBuilder<String>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return widget.fallback;
        }
        if (snapshot.data case final url?) return _image(url);
        return Tooltip(
          message: 'Зображення недоступне',
          child: widget.fallback,
        );
      },
    );
  }
}
