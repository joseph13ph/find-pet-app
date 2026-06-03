import 'package:find_pet/services/auth_service.dart';
import 'package:find_pet/services/theme_provider.dart';
import 'package:find_pet/utils/app_colors.dart';
import 'package:find_pet/utils/validators.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();


  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AuthService auth = context.watch<AuthService>();
    final ThemeProvider themeProvider = context.watch<ThemeProvider>();
    final ColorScheme colors = Theme.of(context).colorScheme;
    final double maxCardWidth =
        MediaQuery.of(context).size.width < 560 ? double.infinity : 440;
    final double width = MediaQuery.of(context).size.width;
    final double logoSize = width < 560 ? 72 : 88;
    final double topOffset = width < 560 ? -26.0 : -32.0;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[
                  colors.primary.withValues(alpha: 0.92),
                  colors.secondary.withValues(alpha: 0.88),
                  colors.tertiary.withValues(alpha: 0.84),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: CustomPaint(
              painter: _SoftCirclesPainter(
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          // Paw prints in background
          Positioned(
            top: 120,
            left: MediaQuery.of(context).size.width * 0.15,
            child: Opacity(
              opacity: 0.08,
              child: Transform.rotate(
                angle: -0.2,
                child: const Icon(Icons.pets, size: 80, color: Colors.white),
              ),
            ),
          ),
          Positioned(
            top: 180,
            right: MediaQuery.of(context).size.width * 0.12,
            child: Opacity(
              opacity: 0.08,
              child: Transform.rotate(
                angle: 0.3,
                child: const Icon(Icons.pets, size: 100, color: Colors.white),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxCardWidth),
                  child: AnimatedOpacity(
                    opacity: 1,
                    duration: const Duration(milliseconds: 400),
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.topCenter,
                      children: <Widget>[
                        Card(
                          color: const Color(0xFF1E293B),
                          elevation: 20,
                          shadowColor: Colors.black54,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(24, logoSize * 0.65, 24, 24),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                              RichText(
                                textAlign: TextAlign.center,
                                text: TextSpan(
                                  style: TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 2,
                                  ),
                                  children: <TextSpan>[
                                    TextSpan(
                                      text: 'FIND ',
                                      style: TextStyle(color: colors.primary),
                                    ),
                                    TextSpan(
                                      text: 'PET',
                                      style: TextStyle(color: colors.secondary),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Encuentra o ayuda a una mascota',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1.35,
                                  color: Colors.grey.shade400,
                                ),
                              ),
                              const SizedBox(height: 20),
                              _socialButtonGoogle(
                                label: 'Continuar con Google',
                                borderColor: Colors.grey.shade700,
                                onTap:
                                    auth.isLoading ? null : () => _google(auth),
                              ),
                              const SizedBox(height: 12),
                              _socialButton(
                                icon: Icons.facebook,
                                iconColor: const Color(0xFF1877F2),
                                label: 'Continuar con Facebook',
                                borderColor: Colors.grey.shade700,
                                onTap:
                                    auth.isLoading ? null : () => _facebook(auth),
                              ),
                              const SizedBox(height: 22),
                              Row(
                                children: <Widget>[
                                  Expanded(child: Divider(color: Colors.grey.shade300)),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    child: Text(
                                      'o con correo',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade500,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Expanded(child: Divider(color: Colors.grey.shade700)),
                                ],
                              ),
                              const SizedBox(height: 18),
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                validator: Validators.email,
                                style: const TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  labelText: 'Correo electronico',
                                  labelStyle: TextStyle(color: Colors.grey.shade400),
                                  prefixIcon: Icon(Icons.alternate_email_rounded, color: Colors.grey.shade400),
                                  enabledBorder: UnderlineInputBorder(
                                    borderSide: BorderSide(color: Colors.grey.shade700),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: true,
                                validator: Validators.password,
                                style: const TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  labelText: 'Contraseña',
                                  labelStyle: TextStyle(color: Colors.grey.shade400),
                                  prefixIcon: Icon(Icons.lock_outline_rounded, color: Colors.grey.shade400),
                                  enabledBorder: UnderlineInputBorder(
                                    borderSide: BorderSide(color: Colors.grey.shade700),
                                  ),
                                ),
                              ),
                              if (auth.error != null) ...<Widget>[
                                const SizedBox(height: 12),
                                Text(
                                  auth.error!,
                                  style: const TextStyle(
                                    color: Colors.redAccent,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 18),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  backgroundColor: colors.secondary,
                                ),
                                onPressed: auth.isLoading ? null : _submit,
                                child: auth.isLoading
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        'Iniciar sesion',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 16,
                                        ),
                                      ),
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: auth.isLoading
                                    ? null
                                    : () {
                                        auth.clearError();
                                        _showRegisterDialog(context);
                                      },
                                child: Text(
                                  'No tengo cuenta, registrarme',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: colors.primary,
                                  ),
                                ),
                              ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: topOffset,
                          child: Container(
                            width: logoSize,
                            height: logoSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: colors.primary.withValues(alpha: 0.45),
                                  blurRadius: 18,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(6),
                            child: ClipOval(
                              child: ColorFiltered(
                                colorFilter: ColorFilter.mode(
                                  themeProvider.isDark
                                      ? Colors.white.withValues(alpha: 0.08)
                                      : Colors.transparent,
                                  BlendMode.srcATop,
                                ),
                                child: Image.asset(
                                  'logoapk.png',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _socialButtonGoogle({
    required String label,
    required Color borderColor,
    required VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: <BoxShadow>[
                    BoxShadow(color: Colors.grey.shade300, blurRadius: 2),
                  ],
                ),
                child: const Icon(Icons.g_mobiledata_rounded, color: Colors.blue, size: 28),
              ),
              const SizedBox(width: 14),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _socialButton({
    required IconData icon,
    required Color iconColor,
    required String label,
    required Color borderColor,
    required VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, color: iconColor, size: 28),
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final AuthService auth = context.read<AuthService>();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    await auth.loginWithEmail(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  Future<void> _showRegisterDialog(BuildContext context) async {
    final GlobalKey<FormState> regFormKey = GlobalKey<FormState>();
    final TextEditingController regEmailCtrl = TextEditingController();
    final TextEditingController regPassCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        final ColorScheme dialogColors = Theme.of(dialogContext).colorScheme;
        return Consumer<AuthService>(
          builder: (BuildContext context, AuthService auth, Widget? child) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E293B),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Crear nueva cuenta', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              content: Form(
                key: regFormKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    TextFormField(
                      controller: regEmailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.email,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Correo electronico',
                        labelStyle: TextStyle(color: Colors.grey.shade400),
                        prefixIcon: Icon(Icons.alternate_email_rounded, color: Colors.grey.shade400),
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey.shade700)),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: regPassCtrl,
                      obscureText: true,
                      validator: Validators.password,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Contraseña (mín. 6 letras)',
                        labelStyle: TextStyle(color: Colors.grey.shade400),
                        prefixIcon: Icon(Icons.lock_outline_rounded, color: Colors.grey.shade400),
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey.shade700)),
                      ),
                    ),
                    if (auth.error != null) ...<Widget>[
                      const SizedBox(height: 16),
                      Text(
                        auth.error!,
                        style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: auth.isLoading ? null : () => Navigator.pop(dialogContext),
                  child: Text('Cancelar', style: TextStyle(color: Colors.grey.shade400)),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: dialogColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: auth.isLoading
                      ? null
                      : () async {
                          if (!regFormKey.currentState!.validate()) return;
                          await auth.registerWithEmail(
                            email: regEmailCtrl.text,
                            password: regPassCtrl.text,
                          );
                          if (auth.error == null && dialogContext.mounted) {
                            Navigator.pop(dialogContext);
                          }
                        },
                  child: auth.isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Registrarse', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _facebook(AuthService auth) async {
    auth.clearError();
    await auth.signInWithFacebook();
  }

  Future<void> _google(AuthService auth) async {
    auth.clearError();
    await auth.signInWithGoogle();
  }
}

class _SoftCirclesPainter extends CustomPainter {
  _SoftCirclesPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color;
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.12), 120, paint);
    canvas.drawCircle(Offset(size.width * 0.08, size.height * 0.65), 90, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
