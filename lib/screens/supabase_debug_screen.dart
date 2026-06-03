import 'dart:typed_data';

import 'package:find_pet/services/storage_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class SupabaseDebugScreen extends StatefulWidget {
  const SupabaseDebugScreen({super.key});

  @override
  State<SupabaseDebugScreen> createState() => _SupabaseDebugScreenState();
}

class _SupabaseDebugScreenState extends State<SupabaseDebugScreen> {
  final ImagePicker _picker = ImagePicker();
  String _status = '';
  String? _url;
  bool _loading = false;

  Future<void> _pickAndUpload() async {
    try {
      final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;
      setState(() {
        _loading = true;
        _status = 'Subiendo...';
        _url = null;
      });

      final String fileName = 'debug_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final StorageService s = context.read<StorageService>();
      final Uint8List bytes = await picked.readAsBytes();
      final String resultUrl = await s.uploadMascotaImagen(fileName: fileName, bytes: bytes);

      setState(() {
        _loading = false;
        _status = 'Subida completa';
        _url = resultUrl;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _status = 'Error: $e';
      });
      if (kDebugMode) {
        // ignore: avoid_print
        print(e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Supabase - Debug')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ElevatedButton.icon(
              onPressed: _loading ? null : _pickAndUpload,
              icon: const Icon(Icons.upload_file),
              label: const Text('Seleccionar imagen y subir'),
            ),
            const SizedBox(height: 12),
            if (_loading) const LinearProgressIndicator(),
            const SizedBox(height: 12),
            Text('Estado: $_status'),
            const SizedBox(height: 12),
            if (_url != null)
              SelectableText('URL pública: $_url')
            else
              const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}
