import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:find_pet/models/mascota.dart';

class MascotaService {
  MascotaService(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _mascotas =>
      _firestore.collection('mascotas');

  /// Sin `orderBy` en Firestore evita depender de un indice compuesto
  /// (`tipo` + `fecha`); ordenamos en memoria para que siempre cargue.
  Stream<List<Mascota>> mascotasPorTipo(TipoMascota tipo) {
    return _mascotas
        .where('tipo', isEqualTo: tipo.name)
        .snapshots()
        .map(
      (QuerySnapshot<Map<String, dynamic>> snapshot) {
        final List<Mascota> list = snapshot.docs
            .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
          return Mascota.fromFirestore(doc.data(), doc.id);
        }).toList();
        list.sort((Mascota a, Mascota b) => b.fecha.compareTo(a.fecha));
        return list;
      },
    );
  }

  Stream<List<Mascota>> todasLasMascotas() {
    return _mascotas.snapshots().map(
      (QuerySnapshot<Map<String, dynamic>> snapshot) {
        final List<Mascota> list = snapshot.docs
            .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
          return Mascota.fromFirestore(doc.data(), doc.id);
        }).toList();
        list.sort((Mascota a, Mascota b) => b.fecha.compareTo(a.fecha));
        return list;
      },
    );
  }

  /// Igual que en Kotlin: [add] genera el id del documento.
  Future<void> agregarMascota(Map<String, dynamic> datos) async {
    await _mascotas.add(datos);
  }

  Future<void> establecerConId(String id, Map<String, dynamic> datos) async {
    await _mascotas.doc(id).set(datos);
  }

  Future<void> eliminar(String id) async {
    await _mascotas.doc(id).delete();
  }

  Future<int> totalDocumentos() async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _mascotas.get();
    return snapshot.size;
  }

  Future<bool> existeDocumento(String id) async {
    final DocumentSnapshot<Map<String, dynamic>> snap =
        await _mascotas.doc(id).get();
    return snap.exists;
  }
}
