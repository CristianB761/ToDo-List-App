import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Referencia a la colección de tareas del usuario actual
  CollectionReference get _tareasCollection {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return _db.collection('usuarios').doc(uid).collection('tareas');
  }

  // Obtener las tareas en tiempo real, ordenadas por fecha descendente
  Stream<QuerySnapshot> obtenerTareas() {
    return _tareasCollection
        .orderBy('fechaCreacion', descending: true)
        .snapshots();
  }

  // Añadir una nueva tarea
  Future<void> agregarTarea(String titulo) async {
    await _tareasCollection.add({
      'titulo': titulo,
      'completada': false,
      'fechaCreacion': FieldValue.serverTimestamp(),
    });
  }

  // Cambiar el estado de completada
  Future<void> cambiarEstado(String idDocumento, bool estadoActual) async {
    await _tareasCollection.doc(idDocumento).update({
      'completada': !estadoActual,
    });
  }

  // Eliminar una tarea
  Future<void> eliminarTarea(String idDocumento) async {
    await _tareasCollection.doc(idDocumento).delete();
  }
}