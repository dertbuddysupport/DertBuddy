import 'package:flutter/material.dart';
import 'package:dertbuddy/Screens/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const String _demoEmail = 'dertbuddy.support@gmail.com';
  static const String _demoPassword = '1234*';

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email == _demoEmail && password == _demoPassword) {
      setState(() {
        _errorMessage = null;
      });

      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
    } else {
      setState(() {
        _errorMessage = 'E-posta adresi veya şifre hatalı.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isWideScreen = screenWidth > 900;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 40.0,
                vertical: 40.0,
              ),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: isWideScreen
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(flex: 5, child: _buildFormContent(context)),
                          const Spacer(flex: 1),
                          Expanded(
                            flex: 5,
                            child: Center(
                              child: Image.asset(
                                'assets/Images/Logo.png',
                                height: 350,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Image.asset('assets/Images/Logo.png', height: 60),
                          const SizedBox(height: 30),
                          _buildFormContent(context),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Girince alışıyorsun :)',
          style: TextStyle(
            fontFamily: 'sans-serif',
            fontSize: 48,
            fontWeight: FontWeight.w800,
            color: Colors.black,
            letterSpacing: -1.5,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          '“Bütün mutluluklar birbirine benzer, her mutsuzluğunsa kendine özgü bir hikayesi vardır.” — Lev Tolstoy',
          style: TextStyle(
            fontFamily: 'sans-serif',
            fontSize: 16,
            color: Colors.black54,
            fontStyle: FontStyle.italic,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 35),

        Container(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Column(
            children: [
              // 1. Telefon ile Devam Et Butonu
              _buildSocialButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.phone_android_outlined,
                  size: 18,
                  color: Colors.white,
                ),
                text: 'Telefon ile devam et',
                backgroundColor: Colors.black,
                textColor: Colors.white,
              ),
              const SizedBox(height: 12),

              // 2. Google ile Devam Et Butonu
              _buildSocialButton(
                onPressed: () {},
                icon: _buildGoogleIcon(),
                text: 'Continue with Google',
                backgroundColor: Colors.white,
                textColor: Colors.black87,
                borderColor: Colors.grey.shade300,
              ),
              const SizedBox(height: 12),

              // 3. Apple ile Devam Et Butonu
              _buildSocialButton(
                onPressed: () {},
                icon: const Icon(Icons.apple, size: 20, color: Colors.black),
                text: 'Apple ile devam et',
                backgroundColor: Colors.white,
                textColor: Colors.black,
                borderColor: Colors.grey.shade300,
              ),
              const SizedBox(height: 16),

              // Ortadaki İnce Çizgili "veya" Ayracı
              Row(
                children: [
                  Expanded(
                    child: Divider(color: Colors.grey.shade200, thickness: 1),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text(
                      'veya',
                      style: TextStyle(
                        fontFamily: 'sans-serif',
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Divider(color: Colors.grey.shade200, thickness: 1),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // E-posta / Kullanıcı Adı Alanı
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                style: const TextStyle(fontFamily: 'sans-serif'),
                decoration: InputDecoration(
                  labelText: 'E-posta adresi veya kullanıcı adı',
                  labelStyle: const TextStyle(
                    color: Colors.black54,
                    fontFamily: 'sans-serif',
                    fontSize: 13,
                  ),
                  floatingLabelStyle: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide(
                      color: Colors.grey.shade300,
                      width: 1,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: const BorderSide(
                      color: Colors.black,
                      width: 1.5,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Şifre Alanı
              TextField(
                controller: _passwordController,
                obscureText: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _handleLogin(),
                style: const TextStyle(fontFamily: 'sans-serif'),
                decoration: InputDecoration(
                  labelText: 'Şifre',
                  labelStyle: const TextStyle(
                    color: Colors.black54,
                    fontFamily: 'sans-serif',
                    fontSize: 13,
                  ),
                  floatingLabelStyle: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide(
                      color: Colors.grey.shade300,
                      width: 1,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: const BorderSide(
                      color: Colors.black,
                      width: 1.5,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                ),
              ),

              if (_errorMessage != null) ...[
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 20),

              // Devam Et Butonu
              SizedBox(
                width: double.infinity,
                height: 40,
                child: ElevatedButton(
                  onPressed: _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Devam Et',
                    style: TextStyle(
                      fontFamily: 'sans-serif',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Şifremi Unuttum Butonu
              SizedBox(
                width: double.infinity,
                height: 40,
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Şifreni mi unuttun?',
                    style: TextStyle(
                      color: Colors.black,
                      fontFamily: 'sans-serif',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSocialButton({
    required VoidCallback onPressed,
    required Widget icon,
    required String text,
    required Color backgroundColor,
    required Color textColor,
    Color? borderColor,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 40,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: backgroundColor,
          side: borderColor != null
              ? BorderSide(color: borderColor)
              : BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            const SizedBox(width: 8),
            Text(
              text,
              style: TextStyle(
                fontFamily: 'sans-serif',
                color: textColor,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoogleIcon() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: const BoxDecoration(shape: BoxShape.circle),
        ),
        const Text(
          'G',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            fontFamily: 'sans-serif',
            color: Color(0xff4285F4),
          ),
        ),
      ],
    );
  }
}
