// -------------------------------------------------------
// register_screen.dart — Formulario de registro
// Autor principal: Javier Muñoz
// -------------------------------------------------------

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../models/user_model.dart';
import 'home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey      = GlobalKey<FormState>();
  final _emailCtrl    = TextEditingController();
  final _nombreCtrl   = TextEditingController();
  final _apellidosCtrl= TextEditingController();
  final _passCtrl     = TextEditingController();
  final _telefonoCtrl = TextEditingController();
  final _edadCtrl     = TextEditingController();

  String? _genero;
  bool _loading = false;
  bool _obscure = true;
  String? _error;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });

    final result = await ApiService.register(
      email:     _emailCtrl.text.trim(),
      nombre:    _nombreCtrl.text.trim(),
      apellidos: _apellidosCtrl.text.trim(),
      password:  _passCtrl.text,
      telefono:  _telefonoCtrl.text.isEmpty ? null : _telefonoCtrl.text,
      genero:    _genero,
      edad:      _edadCtrl.text.isEmpty ? null : int.tryParse(_edadCtrl.text),
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (result['ok'] == true) {
      final user = UserModel.fromJson(result['usuario']);
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen(user: user)),
        (_) => false,
      );
    } else {
      setState(() => _error = result['detail']);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _label('Correo *'),
                _input(_emailCtrl, 'usuario@email.com',
                  icon: Icons.email_outlined, type: TextInputType.emailAddress,
                  validator: (v) => (v == null || !v.contains('@')) ? 'Email no válido' : null),

                _label('Nombre *'),
                _input(_nombreCtrl, 'Juan',
                  validator: (v) => (v == null || v.length < 2) ? 'Mínimo 2 caracteres' : null),

                _label('Apellidos *'),
                _input(_apellidosCtrl, 'García López',
                  validator: (v) => (v == null || v.length < 2) ? 'Mínimo 2 caracteres' : null),

                _label('Contraseña *'),
                TextFormField(
                  controller: _passCtrl,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    hintText: '••••••••',
                    prefixIcon: const Icon(Icons.lock_outline, color: AppColors.textSecondary),
                    suffixIcon: IconButton(
                      icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility,
                        color: AppColors.textSecondary),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) => (v == null || v.length < 6) ? 'Mínimo 6 caracteres' : null,
                ),
                const SizedBox(height: 16),

                _label('Teléfono'),
                _input(_telefonoCtrl, '600 000 000',
                  type: TextInputType.phone, validator: null),

                _label('Edad'),
                _input(_edadCtrl, '25', type: TextInputType.number, validator: null),

                _label('Género'),
                DropdownButtonFormField<String>(
                  value: _genero,
                  dropdownColor: AppColors.surfaceLight,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.person_outline, color: AppColors.textSecondary),
                  ),
                  hint: const Text('Seleccionar'),
                  items: const [
                    DropdownMenuItem(value: 'Hombre',    child: Text('Hombre')),
                    DropdownMenuItem(value: 'Mujer',     child: Text('Mujer')),
                    DropdownMenuItem(value: 'Otro',      child: Text('Otro')),
                    DropdownMenuItem(value: 'Prefiero no decirlo', child: Text('Prefiero no decirlo')),
                  ],
                  onChanged: (v) => setState(() => _genero = v),
                ),
                const SizedBox(height: 16),

                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(_error!, style: const TextStyle(color: AppColors.error)),
                  ),
                  const SizedBox(height: 16),
                ],

                _loading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
                  : ElevatedButton(onPressed: _register, child: const Text('REGISTRARSE')),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 8),
    child: Text(text, style: const TextStyle(fontWeight: FontWeight.w500)),
  );

  Widget _input(
    TextEditingController ctrl,
    String hint, {
    IconData? icon,
    TextInputType? type,
    String? Function(String?)? validator,
  }) =>
    TextFormField(
      controller: ctrl,
      keyboardType: type,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: icon != null
          ? Icon(icon, color: AppColors.textSecondary) : null,
      ),
      validator: validator ?? (v) => null,
    );

  @override
  void dispose() {
    _emailCtrl.dispose(); _nombreCtrl.dispose(); _apellidosCtrl.dispose();
    _passCtrl.dispose(); _telefonoCtrl.dispose(); _edadCtrl.dispose();
    super.dispose();
  }
}
