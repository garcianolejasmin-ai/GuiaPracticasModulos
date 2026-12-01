import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/cuenta_firebase_service.dart';
import 'home_view.dart';

class LoginView extends StatefulWidget {
  final CuentaAuthService? servicio;

  const LoginView({Key? key, this.servicio}) : super(key: key);

  @override
  State<LoginView> createState() => _LoginViewState();
}

String _mensajeErrorAuth(FirebaseAuthException error) {
  switch (error.code) {
    case 'email-already-in-use':
      return 'Ese correo ya tiene una cuenta.';
    case 'invalid-email':
      return 'El correo ingresado no es válido.';
    case 'weak-password':
      return 'La contraseña no cumple los requisitos de Firebase.';
    case 'email-not-verified':
      return 'Verifica tu correo antes de iniciar sesión.';
    case 'operation-not-allowed':
      return 'Activa el proveedor Correo/contraseña en Firebase Console.';
    case 'network-request-failed':
      return 'No hay conexión con Firebase. Revisa tu conexión a internet.';
    case 'wrong-password':
    case 'user-not-found':
    case 'invalid-credential':
      return 'Correo o contraseña incorrectos.';
    default:
      return 'Firebase Auth no pudo completar la operación (${error.code}).';
  }
}

String _mensajeErrorFirebase(FirebaseException error) {
  if (error.code == 'permission-denied') {
    return 'Firestore rechazó el perfil. Verifica que las reglas de Firestore '
        'estén desplegadas y que el usuario/DNI no estén registrados.';
  }
  if (error.code == 'network-request-failed' || error.code == 'unavailable') {
    return 'No hay conexión con Firebase. Revisa tu conexión a internet.';
  }
  return 'Firebase no pudo completar la operación (${error.code}).';
}

class _LoginViewState extends State<LoginView> {
  late final CuentaAuthService _servicio =
      widget.servicio ?? CuentaFirebaseService();
  bool get _firebaseDisponible =>
      widget.servicio != null ||
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android;
  final _formKey = GlobalKey<FormState>();
  final _correoController = TextEditingController();
  final _contrasenaController = TextEditingController();
  bool _mostrarContrasena = false;
  bool _iniciandoSesion = false;

  @override
  void dispose() {
    _correoController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  Future<void> _iniciarSesion() async {
    if (!_firebaseDisponible) {
      _mostrarError(
        'El inicio de sesión con Firebase está disponible en '
        'Android y Web. En Windows, continúa como invitado.',
      );
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _iniciandoSesion = true);
    try {
      final correoVerificado = await _servicio.iniciarSesion(
        correo: _correoController.text,
        contrasena: _contrasenaController.text,
      );
      if (!mounted) return;
      if (!correoVerificado) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => VerificacionCorreoView(
              correo: _correoController.text.trim(),
              servicio: _servicio,
            ),
          ),
        );
        return;
      }
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const HomeView()),
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      _mostrarError(_mensajeErrorAuth(error));
    } on FirebaseException catch (error) {
      if (!mounted) return;
      _mostrarError(_mensajeErrorFirebase(error));
    } on StateError catch (error) {
      if (!mounted) return;
      _mostrarError(error.message);
    } finally {
      if (mounted) setState(() => _iniciandoSesion = false);
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  @override
  Widget build(BuildContext context) {
    final aviso = _firebaseDisponible
        ? 'Inicia sesión con el correo y la contraseña de tu cuenta. '
              'Debes verificar tu correo antes de ingresar.'
        : 'Firebase Auth está configurado para Android y Web. En Windows, '
              'ejecuta la aplicación en Android o Web para acceder.';
    return _AuthPage(
      titulo: 'Iniciar sesión',
      subtitulo: 'Ingresa con tu correo y contraseña',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              key: const ValueKey('login-correo'),
              controller: _correoController,
              decoration: const InputDecoration(
                labelText: 'Correo electrónico',
                prefixIcon: Icon(Icons.email_outlined),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (valor) {
                if (valor == null ||
                    !RegExp(
                      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                    ).hasMatch(valor.trim())) {
                  return 'Ingresa un correo válido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const ValueKey('login-contrasena'),
              controller: _contrasenaController,
              obscureText: !_mostrarContrasena,
              decoration: InputDecoration(
                labelText: 'Contraseña',
                prefixIcon: const Icon(Icons.lock_outline),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: _mostrarContrasena
                      ? 'Ocultar contraseña'
                      : 'Mostrar contraseña',
                  onPressed: () =>
                      setState(() => _mostrarContrasena = !_mostrarContrasena),
                  icon: Icon(
                    _mostrarContrasena
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                ),
              ),
              textInputAction: TextInputAction.done,
              validator: (valor) => valor == null || valor.isEmpty
                  ? 'Ingresa tu contraseña'
                  : null,
              onFieldSubmitted: (_) => _iniciarSesion(),
            ),
            const SizedBox(height: 20),
            _PrototypeNotice(texto: aviso),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _iniciandoSesion || !_firebaseDisponible
                  ? null
                  : _iniciarSesion,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                backgroundColor: const Color(0xFF0D47A1),
                foregroundColor: Colors.white,
              ),
              child: _iniciandoSesion
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Iniciar sesión'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: !_firebaseDisponible
                  ? null
                  : () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => RegistroView(servicio: _servicio),
                        ),
                      );
                    },
              child: const Text('Crear una nueva cuenta'),
            ),
          ],
        ),
      ),
    );
  }
}

class RegistroView extends StatefulWidget {
  final CuentaAuthService? servicio;

  const RegistroView({Key? key, this.servicio}) : super(key: key);

  @override
  State<RegistroView> createState() => _RegistroViewState();
}

class _RegistroViewState extends State<RegistroView> {
  late final CuentaAuthService _servicio =
      widget.servicio ?? CuentaFirebaseService();
  final _formKey = GlobalKey<FormState>();
  final _dniController = TextEditingController();
  final _nombresController = TextEditingController();
  final _apellidosController = TextEditingController();
  final _correoController = TextEditingController();
  final _usuarioController = TextEditingController();
  final _contrasenaController = TextEditingController();
  bool _mostrarContrasena = false;
  bool _guardandoCuenta = false;

  @override
  void dispose() {
    _dniController.dispose();
    _nombresController.dispose();
    _apellidosController.dispose();
    _correoController.dispose();
    _usuarioController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  String? _validarRequerido(String? valor, String campo) {
    if (valor == null || valor.trim().isEmpty) return 'Ingresa $campo';
    if (valor.trim().length > 100) {
      return '$campo no puede superar los 100 caracteres';
    }
    return null;
  }

  Future<void> _continuar() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _guardandoCuenta = true);
    try {
      final correoEnviado = await _servicio.crearCuenta(
        dni: _dniController.text,
        nombres: _nombresController.text,
        apellidos: _apellidosController.text,
        correo: _correoController.text,
        usuario: _usuarioController.text,
        contrasena: _contrasenaController.text,
      );
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => VerificacionCorreoView(
            correo: _correoController.text.trim(),
            servicio: _servicio,
            correoEnviado: correoEnviado,
          ),
        ),
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      _mostrarError(_mensajeErrorAuth(error));
    } on FirebaseException catch (error) {
      if (!mounted) return;
      _mostrarError(_mensajeErrorFirebase(error));
    } on StateError catch (error) {
      if (!mounted) return;
      _mostrarError(error.message);
    } finally {
      if (mounted) setState(() => _guardandoCuenta = false);
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  @override
  Widget build(BuildContext context) {
    return _AuthPage(
      titulo: 'Crear una nueva cuenta',
      subtitulo: 'Completa tus datos para continuar',
      onBack: () => Navigator.of(context).pop(),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              key: const ValueKey('registro-dni'),
              controller: _dniController,
              decoration: const InputDecoration(
                labelText: 'DNI',
                prefixIcon: Icon(Icons.badge_outlined),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(8),
              ],
              validator: (valor) {
                if (valor == null || !RegExp(r'^\d{8}$').hasMatch(valor)) {
                  return 'El DNI debe tener 8 dígitos';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const ValueKey('registro-nombres'),
              controller: _nombresController,
              decoration: const InputDecoration(
                labelText: 'Nombres',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              maxLength: 100,
              validator: (valor) => _validarRequerido(valor, 'tus nombres'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const ValueKey('registro-apellidos'),
              controller: _apellidosController,
              decoration: const InputDecoration(
                labelText: 'Apellidos',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              maxLength: 100,
              validator: (valor) => _validarRequerido(valor, 'tus apellidos'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const ValueKey('registro-correo'),
              controller: _correoController,
              decoration: const InputDecoration(
                labelText: 'Correo electrónico',
                prefixIcon: Icon(Icons.email_outlined),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (valor) {
                if (valor == null ||
                    !RegExp(
                      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                    ).hasMatch(valor.trim())) {
                  return 'Ingresa un correo válido';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const ValueKey('registro-usuario'),
              controller: _usuarioController,
              decoration: const InputDecoration(
                labelText: 'Usuario',
                prefixIcon: Icon(Icons.account_circle_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (valor) {
                if (valor == null ||
                    !RegExp(r'^[a-zA-Z0-9._-]{3,30}$').hasMatch(valor.trim())) {
                  return 'Usa de 3 a 30 letras, números, puntos, guiones o _';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const ValueKey('registro-contrasena'),
              controller: _contrasenaController,
              obscureText: !_mostrarContrasena,
              decoration: InputDecoration(
                labelText: 'Contraseña',
                prefixIcon: const Icon(Icons.lock_outline),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: _mostrarContrasena
                      ? 'Ocultar contraseña'
                      : 'Mostrar contraseña',
                  onPressed: () =>
                      setState(() => _mostrarContrasena = !_mostrarContrasena),
                  icon: Icon(
                    _mostrarContrasena
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                ),
              ),
              validator: (valor) {
                if (valor == null || valor.length < 8) {
                  return 'La contraseña debe tener al menos 8 caracteres';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            const _PrototypeNotice(
              texto:
                  'Tu cuenta y tus datos se guardarán de forma segura en '
                  'Firebase. La contraseña solo la administra Firebase Auth.',
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _guardandoCuenta ? null : _continuar,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                backgroundColor: const Color(0xFF0D47A1),
                foregroundColor: Colors.white,
              ),
              child: _guardandoCuenta
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Crear cuenta y continuar'),
            ),
          ],
        ),
      ),
    );
  }
}

class VerificacionCorreoView extends StatefulWidget {
  final String correo;
  final CuentaAuthService? servicio;
  final bool correoEnviado;

  const VerificacionCorreoView({
    Key? key,
    required this.correo,
    this.servicio,
    this.correoEnviado = true,
  }) : super(key: key);

  @override
  State<VerificacionCorreoView> createState() => _VerificacionCorreoViewState();
}

class _VerificacionCorreoViewState extends State<VerificacionCorreoView> {
  late final CuentaAuthService _servicio =
      widget.servicio ?? CuentaFirebaseService();
  bool _procesando = false;

  Future<void> _reenviarCorreo() async {
    setState(() => _procesando = true);
    try {
      await _servicio.reenviarVerificacion();
      if (!mounted) return;
      _mostrarMensaje('Se envió nuevamente el correo de verificación.');
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      _mostrarMensaje(_mensajeErrorAuth(error));
    } on FirebaseException catch (error) {
      if (!mounted) return;
      _mostrarMensaje(_mensajeErrorFirebase(error));
    } on StateError catch (error) {
      if (!mounted) return;
      _mostrarMensaje(error.message);
    } finally {
      if (mounted) setState(() => _procesando = false);
    }
  }

  Future<void> _comprobarCorreo() async {
    setState(() => _procesando = true);
    try {
      final verificado = await _servicio.comprobarVerificacion();
      if (!mounted) return;
      if (verificado) {
        final messenger = ScaffoldMessenger.of(context);
        Navigator.of(context).popUntil((route) => route.isFirst);
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Correo verificado. Ya puedes iniciar sesión.'),
          ),
        );
      } else {
        _mostrarMensaje(
          'Aún no aparece verificado. Revisa tu correo e '
          'inténtalo de nuevo.',
        );
      }
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      _mostrarMensaje(_mensajeErrorAuth(error));
    } on FirebaseException catch (error) {
      if (!mounted) return;
      _mostrarMensaje(_mensajeErrorFirebase(error));
    } on StateError catch (error) {
      if (!mounted) return;
      _mostrarMensaje(error.message);
    } finally {
      if (mounted) setState(() => _procesando = false);
    }
  }

  void _mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  @override
  Widget build(BuildContext context) {
    return _AuthPage(
      titulo: 'Verificación de correo',
      subtitulo: widget.correo,
      onBack: () => Navigator.of(context).pop(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            Icons.mark_email_unread_outlined,
            size: 56,
            color: Color(0xFF0D47A1),
          ),
          const SizedBox(height: 12),
          const Text(
            'Enviamos un enlace de verificación a tu correo. Ábrelo y luego '
            'confirma aquí para habilitar el inicio de sesión.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          _PrototypeNotice(
            texto: widget.correoEnviado
                ? 'Si no ves el mensaje, revisa la carpeta de spam o solicita '
                      'que se envíe otra vez.'
                : 'No se pudo enviar el mensaje. Puedes volver a solicitar '
                      'el correo desde aquí.',
          ),
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: _procesando ? null : _reenviarCorreo,
            child: const Text('Reenviar correo de verificación'),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: _procesando ? null : _comprobarCorreo,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: const Color(0xFF0D47A1),
              foregroundColor: Colors.white,
            ),
            child: _procesando
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Ya verifiqué mi correo'),
          ),
        ],
      ),
    );
  }
}

class _AuthPage extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final Widget child;
  final VoidCallback? onBack;

  const _AuthPage({
    required this.titulo,
    required this.subtitulo,
    required this.child,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAF2FF),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onBack != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        tooltip: 'Volver',
                        onPressed: onBack,
                        icon: const Icon(Icons.arrow_back),
                      ),
                    ),
                  Container(
                    width: 104,
                    height: 104,
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF0D47A1),
                        width: 2,
                      ),
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/logo_instituto.jpeg',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    titulo,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF0D47A1),
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitulo,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: child,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'IESTP Luciano Castillo Colonna',
                    style: TextStyle(
                      color: Color(0xFF0D47A1),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PrototypeNotice extends StatelessWidget {
  final String texto;

  const _PrototypeNotice({required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFFD54F)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: Color(0xFF8D6E00), size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              texto,
              style: const TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}
