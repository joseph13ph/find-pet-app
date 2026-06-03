import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:find_pet/models/mascota.dart';
import 'package:find_pet/services/mascota_service.dart';

/// Datos demo: Cúcuta (Colombia). Imagenes fijas de gatos/perros (Unsplash) optimizadas para carga rápida.
/// Visible para todos los usuarios autenticados (reglas Firestore: read).
class SeedService {
  SeedService(this._mascotaService);

  final MascotaService _mascotaService;

  static const String _marcaSemilla = 'cucuta-v3';

  Future<void> seedInitialPetsIfNeeded() async {
    if (await _mascotaService.existeDocumento(_marcaSemilla)) {
      return;
    }

    final DateTime now = DateTime.now();
    const String usuarioDemo = 'demo.findpet@cucuta.co';

    final List<Mascota> mascotas = <Mascota>[
      Mascota(
        id: 'cucuta-p01',
        nombre: 'Luna',
        descripcion:
            'Gata angora blanca con manchas grises en lomo y cola; lleva collar rosado con cascabel. Ultima vez vista en La Playa.',
        usuario: usuarioDemo,
        imagenUrl:
            'https://images.unsplash.com/photo-1495360010541-f48722b34f7d?auto=format&w=400&q=70',
        ubicacion: 'Barrio La Playa, Cúcuta',
        tipo: TipoMascota.perdida,
        fecha: now.subtract(const Duration(days: 1)),
      ),
      Mascota(
        id: 'cucuta-p02',
        nombre: 'Max',
        descripcion:
            'Perro criollo mediano, pelaje cafe claro, orejas caidas; muy sociable. Perdido cerca del parque de La Libertad.',
        usuario: usuarioDemo,
        imagenUrl:
            'https://images.unsplash.com/photo-1587300003388-59208cc962cb?auto=format&w=400&q=70',
        ubicacion: 'Barrio La Libertad, Cúcuta',
        tipo: TipoMascota.perdida,
        fecha: now.subtract(const Duration(days: 2)),
      ),
      Mascota(
        id: 'cucuta-p03',
        nombre: 'Milo',
        descripcion:
            'Gato atigrado naranja, esterilizado, responde si lo llaman por su nombre. Salio por ventana en Colsag.',
        usuario: usuarioDemo,
        imagenUrl:
            'https://images.unsplash.com/photo-1514888286974-6c03e2ca1dba?auto=format&w=400&q=70',
        ubicacion: 'Colsag, Cúcuta',
        tipo: TipoMascota.perdida,
        fecha: now.subtract(const Duration(days: 3)),
      ),
      Mascota(
        id: 'cucuta-p04',
        nombre: 'Nala',
        descripcion:
            'Perra mestiza tipo golden, joven, lleva pañoleta azul con nombre bordado. Ultimo avistamiento Quinta Oriental.',
        usuario: usuarioDemo,
        imagenUrl:
            'https://images.unsplash.com/photo-1552053831-71594a27632d?auto=format&w=400&q=70',
        ubicacion: 'Quinta Oriental, Cúcuta',
        tipo: TipoMascota.perdida,
        fecha: now.subtract(const Duration(days: 1, hours: 6)),
      ),
      Mascota(
        id: 'cucuta-p05',
        nombre: 'Simba',
        descripcion:
            'Gato negro pelo corto, ojos verdes, timido con extraños. Se escapo por puerta en Caobos.',
        usuario: usuarioDemo,
        imagenUrl:
            'https://images.unsplash.com/photo-1596854407947-f7fee29d61da?auto=format&w=400&q=70',
        ubicacion: 'Caobos, Cúcuta',
        tipo: TipoMascota.perdida,
        fecha: now.subtract(const Duration(days: 4)),
      ),
      Mascota(
        id: 'cucuta-p06',
        nombre: 'Rocky',
        descripcion:
            'Perro mediano blanco con manchas negras, muy jugueton; ladra si escucha su nombre. Venturas del Norte.',
        usuario: usuarioDemo,
        imagenUrl:
            'https://images.unsplash.com/photo-1561037404-61cd46aa615d?auto=format&w=400&q=70',
        ubicacion: 'Venturas del Norte, Cúcuta',
        tipo: TipoMascota.perdida,
        fecha: now.subtract(const Duration(days: 2, hours: 4)),
      ),
      Mascota(
        id: 'cucuta-p07',
        nombre: 'Mia',
        descripcion:
            'Gata tricolor con cascabel morado; estilizada y rapida. Perdida en zona del Mercado minorista.',
        usuario: usuarioDemo,
        imagenUrl:
            'https://images.unsplash.com/photo-1574158622682-e40e69881006?auto=format&w=400&q=70',
        ubicacion: 'Centro / Mercado minorista, Cúcuta',
        tipo: TipoMascota.perdida,
        fecha: now.subtract(const Duration(days: 5)),
      ),
      Mascota(
        id: 'cucuta-p08',
        nombre: 'Toby',
        descripcion:
            'Perro tipo frenchie / bulldog frances, gris atigrado, hocico achatado. Ultima zona Avenida Gran Colombia.',
        usuario: usuarioDemo,
        imagenUrl:
            'https://images.unsplash.com/photo-1583511655857-d19b40a7a54e?auto=format&w=400&q=70',
        ubicacion: 'Avenida Gran Colombia, Cúcuta',
        tipo: TipoMascota.perdida,
        fecha: now.subtract(const Duration(days: 3)),
      ),
      Mascota(
        id: 'cucuta-p09',
        nombre: 'Kiara',
        descripcion:
            'Gata siames crema con puntos oscuros, ojos azules; chip registrado. San Martin sector mercados.',
        usuario: usuarioDemo,
        imagenUrl:
            'https://images.unsplash.com/photo-1526336024174-e58f5cdd8e13?auto=format&w=400&q=70',
        ubicacion: 'San Martín, Cúcuta',
        tipo: TipoMascota.perdida,
        fecha: now.subtract(const Duration(days: 6)),
      ),
      Mascota(
        id: 'cucuta-p10',
        nombre: 'Bruno',
        descripcion:
            'Perro pastor aleman joven, collar negro sin placa; muy nervioso con fuegos artificiales. Guaimaral.',
        usuario: usuarioDemo,
        imagenUrl:
            'https://images.unsplash.com/photo-1589947344158-91bc53288037?auto=format&w=400&q=70',
        ubicacion: 'Guaimaral, Cúcuta',
        tipo: TipoMascota.perdida,
        fecha: now.subtract(const Duration(days: 7)),
      ),
      Mascota(
        id: 'cucuta-e01',
        nombre: 'Pelusa',
        descripcion:
            'Gata gris adulta encontrada en zona verde; muy mansarda con niños. Busca familia o dueño.',
        usuario: usuarioDemo,
        imagenUrl:
            'https://images.unsplash.com/photo-1513360371669-4adf3dd7dff8?auto=format&w=400&q=70',
        ubicacion: 'Malecón / zona rio Pamplonita, Cúcuta',
        tipo: TipoMascota.encontrada,
        fecha: now.subtract(const Duration(hours: 14)),
      ),
    ];

    for (final Mascota m in mascotas) {
      await _mascotaService.establecerConId(m.id, m.toFirestore());
    }

    // Inyectar un historial de chat de demostración
    await _seedDemoChat();

    // Marca para que no se vuelva a ejecutar
    await _mascotaService.establecerConId(_marcaSemilla, <String, dynamic>{
      'creado': true,
      'fecha': now.toIso8601String(),
    });
  }

  Future<void> _seedDemoChat() async {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;
    final CollectionReference<Map<String, dynamic>> messages = firestore.collection('messages');
    final DateTime now = DateTime.now();

    final List<Map<String, dynamic>> chat = <Map<String, dynamic>>[
      <String, dynamic>{
        'from': 'invitado@mascotas.com',
        'to': 'adminpet13@mascotas.com',
        'text': '¡Hola! Creo que vi a Max por el parque de La Libertad esta mañana.',
        'createdAt': Timestamp.fromDate(now.subtract(const Duration(minutes: 45))),
      },
      <String, dynamic>{
        'from': 'adminpet13@mascotas.com',
        'to': 'invitado@mascotas.com',
        'text': '¡Hola! ¿En serio? ¿Como a qué hora fue?',
        'createdAt': Timestamp.fromDate(now.subtract(const Duration(minutes: 42))),
      },
      <String, dynamic>{
        'from': 'invitado@mascotas.com',
        'to': 'adminpet13@mascotas.com',
        'text': 'Como a las 7:30 am. Llevaba un collar azul, ¿verdad?',
        'createdAt': Timestamp.fromDate(now.subtract(const Duration(minutes: 38))),
      },
      <String, dynamic>{
        'from': 'adminpet13@mascotas.com',
        'to': 'invitado@mascotas.com',
        'text': '¡Sí! Es él. Voy saliendo para allá ahora mismo. ¡Mil gracias por avisar!',
        'createdAt': Timestamp.fromDate(now.subtract(const Duration(minutes: 35))),
      },
      <String, dynamic>{
        'from': 'invitado@mascotas.com',
        'to': 'adminpet13@mascotas.com',
        'text': 'De nada, ojalá lo encuentres pronto. ¡Mucha suerte!',
        'createdAt': Timestamp.fromDate(now.subtract(const Duration(minutes: 30))),
      },
    ];

    final List<String> participants = <String>['invitado@mascotas.com', 'adminpet13@mascotas.com']..sort();

    for (int i = 0; i < chat.length; i++) {
      final String id = 'demo-msg-$i';
      final Map<String, dynamic> msgData = chat[i];
      msgData['id'] = id;
      msgData['participants'] = participants;
      await messages.doc(id).set(msgData);
    }
  }
}
