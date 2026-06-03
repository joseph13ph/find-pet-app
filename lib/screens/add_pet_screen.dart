import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:find_pet/models/mascota.dart';
import 'package:find_pet/services/auth_service.dart';
import 'package:find_pet/services/mascota_service.dart';
import 'package:find_pet/services/storage_service.dart';
import 'package:find_pet/utils/app_colors.dart';
import 'package:find_pet/utils/validators.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class AddPetScreen extends StatefulWidget {
  const AddPetScreen({super.key});

  @override
  State<AddPetScreen> createState() => _AddPetScreenState();
}

class _AddPetScreenState extends State<AddPetScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nombreCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();
  final TextEditingController _ubiCtrl = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  TipoMascota _tipo = TipoMascota.perdida;
  bool _loading = false;
  Uint8List? _imageBytes;

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _descCtrl.dispose();
    _ubiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text(
              'Reportar mascota',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            const Text(
              'Completa los datos y publica una mascota perdida o encontrada.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            _imagePreview(),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickImage,
              icon: const Icon(Icons.photo_camera_back_rounded),
              label: const Text('Seleccionar imagen'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nombreCtrl,
              validator: (String? v) => Validators.requiredField(v, 'Nombre'),
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              validator: (String? v) =>
                  Validators.requiredField(v, 'Descripcion'),
              decoration: const InputDecoration(labelText: 'Descripcion'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _ubiCtrl,
              validator: (String? v) =>
                  Validators.requiredField(v, 'Ubicacion'),
              decoration: const InputDecoration(labelText: 'Ubicacion'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<TipoMascota>(
              value: _tipo,
              decoration: const InputDecoration(labelText: 'Tipo'),
              borderRadius: BorderRadius.circular(16),
              items: const <DropdownMenuItem<TipoMascota>>[
                DropdownMenuItem(
                  value: TipoMascota.perdida,
                  child: Text('Perdida'),
                ),
                DropdownMenuItem(
                  value: TipoMascota.encontrada,
                  child: Text('Encontrada'),
                ),
              ],
              onChanged: (TipoMascota? value) {
                if (value != null) {
                  setState(() => _tipo = value);
                }
              },
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _loading ? null : _guardarMascota,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.secondaryBlue,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: _loading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Guardar Mascota'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePreview() {
    final Color iconColor =
        Theme.of(context).colorScheme.onSurface.withOpacity(0.45);
    Widget child = Center(child: Icon(Icons.pets, size: 48, color: iconColor));

    if (_imageBytes != null) {
      child = Image.memory(
        _imageBytes!,
        fit: BoxFit.cover,
        width: double.infinity,
      );
    }

    return Container(
      height: 180,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.white,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }

  Future<void> _pickImage() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1800,
    );
    if (picked == null) {
      return;
    }

    final Uint8List bytes = await picked.readAsBytes();
    setState(() => _imageBytes = bytes);
  }

  /// Flujo tipo Kotlin: UUID para nombre de archivo, subida Storage, `add` en Firestore.
  Future<void> _guardarMascota() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_imageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona una imagen primero')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      final StorageService storage = context.read<StorageService>();
      final MascotaService mascotaService = context.read<MascotaService>();
      final AuthService auth = context.read<AuthService>();
      
      // DEBUG: mostrar usuario que intenta guardar
      // ignore: avoid_print
      print('DEBUG: Usuario actual: ${auth.messagingFromId}');
      // ignore: avoid_print
      print('DEBUG: Autenticado: ${auth.currentUser != null}');

      final String idImagen = const Uuid().v4();
      
      // DEBUG: mostrar que se va a subir imagen
      // ignore: avoid_print
      print('DEBUG: Subiendo imagen: mascotas/$idImagen.jpg');
      
      final String url = await storage.uploadMascotaImagen(
        fileName: '$idImagen.jpg',
        bytes: _imageBytes,
      );

      // ignore: avoid_print
      print('DEBUG: Imagen subida: $url');

      final Map<String, dynamic> mascotaData = <String, dynamic>{
        'nombre': _nombreCtrl.text.trim(),
        'descripcion': _descCtrl.text.trim(),
        'usuario': auth.messagingFromId,
        'imagenUrl': url,
        'ubicacion': _ubiCtrl.text.trim(),
        'tipo': _tipo.name,
        'fecha': Timestamp.fromDate(DateTime.now()),
      };
      
      // ignore: avoid_print
      print('DEBUG: Datos a guardar: $mascotaData');

      await mascotaService.agregarMascota(mascotaData);

      // ignore: avoid_print
      print('DEBUG: Mascota guardada en Firestore');

      if (!mounted) {
        return;
      }
      _formKey.currentState?.reset();
      setState(() {
        _imageBytes = null;
        _tipo = TipoMascota.perdida;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Mascota guardada correctamente')),
      );
    } catch (e) {
      if (!mounted) return;
      final String message = _errorMessageFromException(e);
      // ignore: avoid_print
      print('❌ ERROR guardando mascota: $e\nStacktrace: ${e.runtimeType}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ No se pudo guardar: $message'),
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  String _errorMessageFromException(Object e) {
    try {
      return e.toString();
    } catch (_) {
      return 'Error desconocido';
    }
  }
}
