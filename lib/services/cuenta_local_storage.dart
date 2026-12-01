import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CuentaLocal {
  final String dni;
  final String nombres;
  final String apellidos;
  final String correo;
  final String usuario;
  final String _salt;
  final String _hashContrasena;

  const CuentaLocal({
    required this.dni,
    required this.nombres,
    required this.apellidos,
    required this.correo,
    required this.usuario,
    required String salt,
    required String hashContrasena,
  })  : _salt = salt,
        _hashContrasena = hashContrasena;

  Map<String, String> toJson() => {
        'dni': dni,
        'nombres': nombres,
        'apellidos': apellidos,
        'correo': correo,
        'usuario': usuario,
        'salt': _salt,
        'hashContrasena': _hashContrasena,
      };

  factory CuentaLocal.fromJson(Map<String, dynamic> json) {
    return CuentaLocal(
      dni: json['dni'] as String,
      nombres: json['nombres'] as String,
      apellidos: json['apellidos'] as String,
      correo: json['correo'] as String,
      usuario: json['usuario'] as String,
      salt: json['salt'] as String,
      hashContrasena: json['hashContrasena'] as String,
    );
  }
}

class CuentaExistenteException implements Exception {
  final String mensaje;

  const CuentaExistenteException(this.mensaje);

  @override
  String toString() => mensaje;
}

class CuentaLocalStorage {
  static const String _claveCuentas = 'cuentas_locales_v1';

  static Future<List<CuentaLocal>> _leerCuentas() async {
    final preferencias = await SharedPreferences.getInstance();
    final contenido = preferencias.getString(_claveCuentas);
    if (contenido == null) return [];

    final decoded = jsonDecode(contenido);
    if (decoded is! List) {
      throw const FormatException('El registro local de cuentas no es válido.');
    }

    try {
      return decoded
          .map(
            (elemento) => CuentaLocal.fromJson(
              Map<String, dynamic>.from(elemento as Map),
            ),
          )
          .toList();
    } on TypeError catch (error) {
      throw FormatException('Hay una cuenta local con datos inválidos: $error');
    }
  }

  static Future<void> crearCuenta({
    required String dni,
    required String nombres,
    required String apellidos,
    required String correo,
    required String usuario,
    required String contrasena,
  }) async {
    final cuentas = await _leerCuentas();
    final nombreUsuario = usuario.trim();
    final correoNormalizado = correo.trim().toLowerCase();

    if (cuentas.any(
      (cuenta) => cuenta.usuario.toLowerCase() == nombreUsuario.toLowerCase(),
    )) {
      throw const CuentaExistenteException(
        'Ese usuario ya está registrado en este dispositivo.',
      );
    }
    if (cuentas
        .any((cuenta) => cuenta.correo.toLowerCase() == correoNormalizado)) {
      throw const CuentaExistenteException(
        'Ese correo ya está registrado en este dispositivo.',
      );
    }
    if (cuentas.any((cuenta) => cuenta.dni == dni.trim())) {
      throw const CuentaExistenteException(
        'Ese DNI ya está registrado en este dispositivo.',
      );
    }

    final salt = List<int>.generate(
      16,
      (_) => Random.secure().nextInt(256),
    );
    final hash = _derivarHash(contrasena, salt);
    cuentas.add(
      CuentaLocal(
        dni: dni.trim(),
        nombres: nombres.trim(),
        apellidos: apellidos.trim(),
        correo: correoNormalizado,
        usuario: nombreUsuario,
        salt: base64UrlEncode(salt),
        hashContrasena: base64UrlEncode(hash),
      ),
    );

    final preferencias = await SharedPreferences.getInstance();
    final guardado = await preferencias.setString(
      _claveCuentas,
      jsonEncode(cuentas.map((cuenta) => cuenta.toJson()).toList()),
    );
    if (!guardado) {
      throw StateError('No se pudo guardar la cuenta en este dispositivo.');
    }
  }

  static Future<bool> validarCredenciales({
    required String usuario,
    required String contrasena,
  }) async {
    final cuentas = await _leerCuentas();
    for (final cuenta in cuentas) {
      if (cuenta.usuario.toLowerCase() != usuario.trim().toLowerCase()) {
        continue;
      }
      final salt = base64Url.decode(cuenta._salt);
      final hashGuardado = base64Url.decode(cuenta._hashContrasena);
      final hashIngresado = _derivarHash(contrasena, salt);
      if (hashGuardado.length != hashIngresado.length) return false;

      var diferencia = 0;
      for (var indice = 0; indice < hashGuardado.length; indice++) {
        diferencia |= hashGuardado[indice] ^ hashIngresado[indice];
      }
      return diferencia == 0;
    }
    return false;
  }

  static List<int> _derivarHash(String contrasena, List<int> salt) {
    return sha256.convert([...salt, ...utf8.encode(contrasena)]).bytes;
  }
}
