import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

abstract class CuentaAuthService {
  Future<bool> iniciarSesion({
    required String correo,
    required String contrasena,
  });

  Future<bool> crearCuenta({
    required String dni,
    required String nombres,
    required String apellidos,
    required String correo,
    required String usuario,
    required String contrasena,
  });

  Future<void> reenviarVerificacion();

  Future<bool> comprobarVerificacion();
}

class CuentaFirebaseService implements CuentaAuthService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CuentaFirebaseService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<bool> iniciarSesion({
    required String correo,
    required String contrasena,
  }) async {
    final credencial = await _auth.signInWithEmailAndPassword(
      email: correo.trim().toLowerCase(),
      password: contrasena,
    );
    final user = credencial.user;
    if (user == null) {
      throw StateError('Firebase no devolvió el usuario autenticado.');
    }
    if (user.emailVerified) return true;

    await user.sendEmailVerification();
    return false;
  }

  @override
  Future<bool> crearCuenta({
    required String dni,
    required String nombres,
    required String apellidos,
    required String correo,
    required String usuario,
    required String contrasena,
  }) async {
    final credencial = await _auth.createUserWithEmailAndPassword(
      email: correo.trim().toLowerCase(),
      password: contrasena,
    );
    final user = credencial.user;
    if (user == null) {
      throw StateError('Firebase no devolvió el usuario recién creado.');
    }
    final correoCuenta = user.email;
    if (correoCuenta == null) {
      throw StateError('La cuenta creada no tiene un correo asociado.');
    }

    final nombreUsuario = usuario.trim();
    final batch = _firestore.batch();
    final usernameRef = _firestore
        .collection('usernameReservations')
        .doc(nombreUsuario.toLowerCase());
    final dniRef = _firestore.collection('dniReservations').doc(dni.trim());
    final profileRef = _firestore.collection('profiles').doc(user.uid);

    batch.set(usernameRef, {'uid': user.uid});
    batch.set(dniRef, {'uid': user.uid});
    batch.set(profileRef, {
      'dni': dni.trim(),
      'nombres': nombres.trim(),
      'apellidos': apellidos.trim(),
      'correo': correoCuenta,
      'usuario': nombreUsuario,
      'createdAt': FieldValue.serverTimestamp(),
    });

    try {
      await batch.commit();
    } on FirebaseException catch (error) {
      try {
        await user.delete();
      } on FirebaseAuthException catch (cleanupError) {
        throw StateError(
          'No se pudo guardar el perfil (${error.code}) ni cancelar la cuenta '
          'incompleta (${cleanupError.code}).',
        );
      }
      rethrow;
    }

    try {
      await user.sendEmailVerification();
      return true;
    } on FirebaseAuthException {
      return false;
    }
  }

  @override
  Future<void> reenviarVerificacion() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No hay una cuenta pendiente de verificación.');
    }
    await user.sendEmailVerification();
  }

  @override
  Future<bool> comprobarVerificacion() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('La sesión de verificación ya no está disponible.');
    }
    await user.reload();
    final usuarioActualizado = _auth.currentUser;
    if (usuarioActualizado?.emailVerified != true) return false;
    await _auth.signOut();
    return true;
  }
}
