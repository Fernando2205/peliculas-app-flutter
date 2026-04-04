import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_application_peliculas202601/providers/usuario_form_provider.dart';
import 'package:flutter_application_peliculas202601/services/auth_service.dart';
import 'package:flutter_application_peliculas202601/services/notifications_service.dart';
import 'package:flutter_application_peliculas202601/services/imgbb_service.dart';

class UsuarioScreen extends StatelessWidget {
  const UsuarioScreen({super.key});

  static const Color _bgColor = Color(0xFF02111B);
  static const Color _accentColor = Color(0xFFA78BFA);

  @override
  Widget build(BuildContext context) {
    // final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: _bgColor,
      body: Stack(
        children: [
          // ── Efectos de fondo ──
          Positioned(
            top: -100,
            left: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                color: _accentColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _accentColor.withValues(alpha: 0.3),
                    blurRadius: 100,
                    spreadRadius: 80,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            right: -80,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                color: const Color(0xFF22D3EE).withValues(alpha: 0.1),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF22D3EE).withValues(alpha: 0.2),
                    blurRadius: 80,
                    spreadRadius: 60,
                  ),
                ],
              ),
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
              child: const SizedBox(),
            ),
          ),

          // ── Contenido Principal ──
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  // ── Botón de Regresar ──
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                        ),
                        onPressed: () =>
                            Navigator.pushReplacementNamed(context, 'login'),
                      ),
                    ),
                  ),

                  // ── Tarjeta de Formulario ──
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                        child: Container(
                          padding: const EdgeInsets.all(30),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.1),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 20,
                                spreadRadius: -5,
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'NUEVA CUENTA',
                                style: TextStyle(
                                  color: _accentColor.withValues(alpha: 0.8),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2.0,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Regístrate',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 30),
                              ChangeNotifierProvider(
                                create: (_) => UsuarioFormProvider(),
                                child: const _RegisterForm(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RegisterForm extends StatefulWidget {
  const _RegisterForm();

  @override
  State<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<_RegisterForm> {
  static const Color _accentColor = Color(0xFFA78BFA);

  InputDecoration _customInputDecoration({
    required String hintText,
    required String labelText,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.black.withValues(alpha: 0.2),
      hintText: hintText,
      hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
      labelText: labelText,
      labelStyle: TextStyle(
        color: Colors.white.withValues(alpha: 0.6),
        fontSize: 14,
      ),
      prefixIcon: Icon(
        prefixIcon,
        color: _accentColor.withValues(alpha: 0.7),
        size: 22,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: _accentColor.withValues(alpha: 0.5),
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usuarioForm = Provider.of<UsuarioFormProvider>(context);

    // Función para manejar subir la foto
    Future<void> _uploadImage() async {
      final source = await showModalBottomSheet<ImageSource>(
        context: context,
        backgroundColor: const Color(0xFF0F1722),
        builder: (sheetContext) {
          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.photo_camera_outlined,
                    color: Colors.white70,
                  ),
                  title: const Text(
                    'Tomar foto',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: Colors.white70,
                  ),
                  title: const Text(
                    'Elegir de galeria',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
                ),
              ],
            ),
          );
        },
      );

      if (source == null) return;

      final ImagePicker picker = ImagePicker();
      final XFile? photo = await picker.pickImage(
        source: source,
        imageQuality: 75,
      );

      if (photo == null) return;

      usuarioForm.isImageUploading = true;

      // Subir archivo a ImgBB
      final String? imgUrl = await ImgbbService.uploadImage(photo);

      usuarioForm.isImageUploading = false;

      if (imgUrl != null && imgUrl.isNotEmpty) {
        usuarioForm.updateImage(imgUrl);
        NotificationsService.showSnackbar('Imagen subida correctamente!');
      } else {
        NotificationsService.showSnackbar('Error subiendo imagen');
      }
    }

    return Form(
      key: usuarioForm.formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        children: [
          // Mostrar previsualización de imagen o avatar genérico
          Center(
            child: GestureDetector(
              onTap: usuarioForm.isImageUploading ? null : _uploadImage,
              child: Stack(
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.3),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _accentColor.withValues(alpha: 0.5),
                        width: 2,
                      ),
                      image: usuarioForm.img.isNotEmpty
                          ? DecorationImage(
                              image: NetworkImage(usuarioForm.img),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: usuarioForm.isImageUploading
                        ? Center(
                            child: CircularProgressIndicator(
                              color: _accentColor,
                            ),
                          )
                        : usuarioForm.img.isEmpty
                        ? Icon(
                            Icons.person_outline_rounded,
                            size: 40,
                            color: _accentColor.withValues(alpha: 0.6),
                          )
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: _accentColor,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),

          // Nombre
          TextFormField(
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _customInputDecoration(
              hintText: 'Tu nombre completo',
              labelText: 'Nombre',
              prefixIcon: Icons.person_rounded,
            ),
            onChanged: (value) => usuarioForm.nombre = value,
            validator: (value) =>
                value!.isEmpty ? 'El nombre es requerido' : null,
          ),
          const SizedBox(height: 18),

          // Correo
          TextFormField(
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _customInputDecoration(
              hintText: 'ejemplo@correo.com',
              labelText: 'Correo',
              prefixIcon: Icons.alternate_email_rounded,
            ),
            onChanged: (value) => usuarioForm.correo = value,
            validator: (value) {
              String pattern =
                  r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$';
              RegExp regExp = RegExp(pattern);
              return regExp.hasMatch(value ?? '') ? null : 'Correo no válido';
            },
          ),
          const SizedBox(height: 18),

          // Password
          TextFormField(
            obscureText: true,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _customInputDecoration(
              hintText: '*****',
              labelText: 'Contraseña',
              prefixIcon: Icons.lock_outline_rounded,
            ),
            onChanged: (value) => usuarioForm.password = value,
            validator: (value) =>
                value!.length < 6 ? 'Mínimo 6 caracteres' : null,
          ),
          const SizedBox(height: 18),

          // Dropdown de Rol
          DropdownButtonFormField<String>(
            value: usuarioForm.rol,
            dropdownColor: const Color(
              0xFF0F1722,
            ), // Fondo oscuro para el menú desplegable
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _customInputDecoration(
              hintText: 'Selecciona un rol',
              labelText: 'Rol',
              prefixIcon: Icons.admin_panel_settings_rounded,
            ),
            items: const [
              DropdownMenuItem(
                value: 'USER_ROLE',
                child: Text('Usuario regular'),
              ),
              DropdownMenuItem(
                value: 'ADMIN_ROLE',
                child: Text('Administrador'),
              ),
            ],
            onChanged: (value) {
              setState(() {
                usuarioForm.rol = value!;
              });
            },
          ),

          const SizedBox(height: 35),

          // Botón Registrar
          SizedBox(
            width: double.infinity,
            child: MaterialButton(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              color: _accentColor.withValues(alpha: 0.85),
              disabledColor: Colors.grey.withValues(alpha: 0.2),
              padding: const EdgeInsets.symmetric(vertical: 18),
              onPressed: usuarioForm.isLoading
                  ? null
                  : () async {
                      FocusScope.of(context).unfocus();

                      if (!usuarioForm.isValidForm()) return;

                      usuarioForm.isLoading = true;

                      final authService = Provider.of<AuthService>(
                        context,
                        listen: false,
                      );
                      final String? errorMessage = await authService.createUser(
                        usuarioForm.correo,
                        usuarioForm.password,
                        usuarioForm.nombre,
                        usuarioForm.img,
                        usuarioForm.rol,
                      );

                      if (errorMessage == null) {
                        // Registro éxitoso
                        Navigator.pushReplacementNamed(context, 'login');
                        NotificationsService.showSnackbar(
                          'Cuenta creada con éxito, por favor inicia sesión',
                        );
                      } else {
                        NotificationsService.showSnackbar(errorMessage);
                        usuarioForm.isLoading = false;
                      }
                    },
              child: Text(
                usuarioForm.isLoading ? 'Enviando...' : 'Registrarse',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
