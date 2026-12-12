import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../routes/app_routes.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  late final TextEditingController _emailController;
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final AuthController _authCtrl = AuthController.to;

  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;
  bool _isSuccess = false;
  bool _showEmailLinkOption = false;

  @override
  void initState() {
    super.initState();
    final initialEmail = Get.arguments is String ? Get.arguments as String : '';
    _emailController = TextEditingController(text: initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleDirectPasswordReset() async {
    final email = _emailController.text.trim();
    final newPass = _newPasswordController.text.trim();
    final confirmPass = _confirmPasswordController.text.trim();

    if (email.isEmpty || newPass.isEmpty || confirmPass.isEmpty) {
      Get.snackbar(
        'જરૂરી વિગત',
        'કૃપા કરીને ઈમેલ, નવો પાસવર્ડ અને કન્ફર્મ પાસવર્ડ દાખલ કરો.',
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (newPass.length < 6) {
      Get.snackbar(
        'પાસવર્ડ નાનો છે',
        'નવો પાસવર્ડ ઓછામાં ઓછો 6 અક્ષરનો હોવો જોઈએ.',
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (newPass != confirmPass) {
      Get.snackbar(
        'પાસવર્ડ મેળ ખાતો નથી',
        'નવો પાસવર્ડ અને કન્ફર્મ પાસવર્ડ બંને સરખા હોવા જોઈએ.',
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final success = await _authCtrl.resetPasswordDirectly(
      emailInput: email,
      newPassword: newPass,
      confirmPassword: confirmPass,
    );

    if (success && mounted) {
      setState(() {
        _isSuccess = true;
      });
    }
  }

  Future<void> _handleSendEmailLink() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      Get.snackbar(
        'ઈમેલ જરૂરી છે',
        'કૃપા કરીને તમારો નોંધાયેલ ઈમેલ દાખલ કરો.',
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    await _authCtrl.sendPasswordReset(email);
  }

  void _handleGoBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Get.offNamed(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleGoBack();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'પાસવર્ડ બદલો / રીસેટ કરો',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
          ),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: _handleGoBack,
          ),
        ),
      extendBodyBehindAppBar: true,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: isDark
              ? const RadialGradient(
                  center: Alignment.topCenter,
                  radius: 1.4,
                  colors: [
                    Color(0xFF261542),
                    Color(0xFF120822),
                    Color(0xFF0A0514),
                  ],
                )
              : const RadialGradient(
                  center: Alignment.topCenter,
                  radius: 1.4,
                  colors: [
                    Color(0xFFFFF8E7),
                    Color(0xFFFFF1DC),
                    Color(0xFFFAF7F2),
                  ],
                ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Top Lock/Shield Icon Badge
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: _isSuccess
                          ? const LinearGradient(colors: [Color(0xFF059669), Color(0xFF10B981)])
                          : AppTheme.saffronGradient,
                      boxShadow: [
                        BoxShadow(
                          color: (_isSuccess ? const Color(0xFF059669) : AppTheme.saffronPrimary)
                              .withValues(alpha: 0.4),
                          blurRadius: 22,
                          spreadRadius: 3,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(
                        _isSuccess ? Icons.check_circle_rounded : Icons.lock_reset_rounded,
                        color: Colors.white,
                        size: 42,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Title & Subtitle
                  Text(
                    _isSuccess ? 'પાસવર્ડ સફળતાપૂર્વક બદલાઈ ગયો! 🎉' : 'નવો પાસવર્ડ સેટ કરો',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      _isSuccess
                          ? 'તમારો નવો પાસવર્ડ સેવ થઈ ગયો છે. હવે તમે નવા પાસવર્ડ સાથે લૉગિન કરી શકો છો.'
                          : 'ઈમેલ અને નવો પાસવર્ડ દાખલ કરીને સીધો પાસવર્ડ અપડેટ કરો.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Main Card Container
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1B142B) : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.06),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.06),
                          blurRadius: 18,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: _isSuccess ? _buildSuccessView(theme, isDark) : _buildDirectResetForm(theme, isDark),
                  ),

                  const SizedBox(height: 20),

                  // Bottom Back to Login
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'પાસવર્ડ યાદ છે? ',
                        style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 13),
                      ),
                      InkWell(
                        onTap: _handleGoBack,
                        child: const Text(
                          'પ્રવેશ કરો (Login)',
                          style: TextStyle(
                            color: AppTheme.saffronPrimary,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

  Widget _buildDirectResetForm(ThemeData theme, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Email Field
        const Text(
          'નોંધાયેલ ઈમેલ (Registered Email)',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            hintText: 'devotee@example.com',
            prefixIcon: const Icon(Icons.email_outlined, color: AppTheme.saffronPrimary),
            filled: true,
            fillColor: isDark ? const Color(0xFF251C3B) : const Color(0xFFFAF7F2),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 2. New Password Field
        const Text(
          'નવો પાસવર્ડ (New Password)',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _newPasswordController,
          obscureText: _obscureNewPassword,
          decoration: InputDecoration(
            hintText: 'ઓછામાં ઓછા ૬ અક્ષર (Min 6 chars)',
            prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppTheme.saffronPrimary),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureNewPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: Colors.grey,
              ),
              onPressed: () => setState(() => _obscureNewPassword = !_obscureNewPassword),
            ),
            filled: true,
            fillColor: isDark ? const Color(0xFF251C3B) : const Color(0xFFFAF7F2),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 3. Confirm Password Field
        const Text(
          'નવો પાસવર્ડ કન્ફર્મ કરો (Confirm Password)',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _confirmPasswordController,
          obscureText: _obscureConfirmPassword,
          decoration: InputDecoration(
            hintText: 'નવો પાસવર્ડ ફરીથી લખો',
            prefixIcon: const Icon(Icons.lock_reset_rounded, color: AppTheme.saffronPrimary),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: Colors.grey,
              ),
              onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
            ),
            filled: true,
            fillColor: isDark ? const Color(0xFF251C3B) : const Color(0xFFFAF7F2),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Submit Button
        Obx(() {
          final loading = _authCtrl.isLoading.value;
          return SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.saffronPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: loading ? null : _handleDirectPasswordReset,
              child: loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                    )
                  : const Text(
                      'નવો પાસવર્ડ સેટ કરો (Set Password) 🔐',
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5),
                    ),
            ),
          );
        }),

        const SizedBox(height: 12),

        // Optional Email Link Reset Toggle
        Center(
          child: TextButton.icon(
            onPressed: () {
              setState(() {
                _showEmailLinkOption = !_showEmailLinkOption;
              });
            },
            icon: Icon(
              _showEmailLinkOption ? Icons.expand_less_rounded : Icons.mail_outline_rounded,
              size: 16,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            label: Text(
              _showEmailLinkOption
                  ? 'ઈમેલ લિંક વિકલ્પ છુપાવો'
                  : 'અથવા ઈમેલ પર રીસેટ લિંક મોકલવી છે?',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),

        if (_showEmailLinkOption) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF251C3B) : const Color(0xFFFAF7F2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'તમારા ઈમેલ પર પાસવર્ડ રીસેટ કરવાની લિંક મોકલો:',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Obx(() {
                  final loading = _authCtrl.isLoading.value;
                  return OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppTheme.saffronPrimary),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    onPressed: loading ? null : _handleSendEmailLink,
                    icon: const Icon(Icons.send_rounded, size: 16, color: AppTheme.saffronPrimary),
                    label: const Text(
                      'ઈમેલ લિંક મોકલો (Send Link)',
                      style: TextStyle(color: AppTheme.saffronPrimary, fontWeight: FontWeight.w800, fontSize: 12),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSuccessView(ThemeData theme, bool isDark) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.tulsiEmerald.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.tulsiEmerald.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle_rounded, color: AppTheme.tulsiEmerald, size: 20),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  _emailController.text.trim(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: AppTheme.tulsiEmerald,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'તમારો પાસવર્ડ સફળતાપૂર્વક અપડેટ થઈ ગયો છે. હવે તમે તમારા નવા પાસવર્ડથી તરત જ લૉગિન કરી શકો છો.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.saffronPrimary,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () {
              Get.offNamed(AppRoutes.login);
            },
            child: const Text(
              'હવે લૉગિન કરો (Proceed to Login) 🙏',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
            ),
          ),
        ),
      ],
    );
  }
}
