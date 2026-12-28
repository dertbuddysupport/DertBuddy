import 'package:flutter/material.dart';
import 'package:dertbuddy/Screens/home_screen.dart';
import 'package:dertbuddy/Screens/user_session.dart';

class PhoneAccountSelectScreen extends StatefulWidget {
  const PhoneAccountSelectScreen({super.key});

  @override
  State<PhoneAccountSelectScreen> createState() =>
      _PhoneAccountSelectScreenState();
}

class _PhoneAccountSelectScreenState extends State<PhoneAccountSelectScreen> {
  static const String _defaultPhone = '5550216355';
  late final TextEditingController _phoneController;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController(text: _defaultPhone);
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  String _formatDisplayPhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) {
      return '0 (${digits.substring(0, 3)}) ${digits.substring(3, 6)} ${digits.substring(6, 8)} ${digits.substring(8, 10)}';
    }
    if (digits.length == 11 && digits.startsWith('0')) {
      return '${digits.substring(0, 1)} (${digits.substring(1, 4)}) ${digits.substring(4, 7)} ${digits.substring(7, 9)} ${digits.substring(9, 11)}';
    }
    return digits.isEmpty ? '0 (555) 021 63 55' : digits;
  }

  void _continueWithPhone(String phoneValue) {
    final cleaned = phoneValue.replaceAll(RegExp(r'\D'), '');
    if (cleaned.length < 10) {
      setState(() {
        _errorText =
            'Lütfen geçerli bir telefon numarası gir (örn. 5550216355).';
      });
      return;
    }

    final currentName = UserSession.userName.value.trim();
    UserSession.updateProfile(
      name: currentName.isEmpty ? 'Yasemin Çayır' : currentName,
      selectedAvatarPath: UserSession.avatarPath.value,
    );

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F5FB),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE4E0F3)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF3F4270).withValues(alpha: 0.08),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: Color(0xFF3F4270),
                          ),
                        ),
                        const Expanded(
                          child: Text(
                            'Telefonla Devam Et',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'sans-serif',
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF3F4270),
                            ),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _PhoneAccountTile(
                      label: 'Kayıtlı Numara',
                      phone: _formatDisplayPhone(_defaultPhone),
                      badgeColor: const Color(0xFF7B82C4),
                      onTap: () => _continueWithPhone(_defaultPhone),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      onChanged: (_) {
                        if (_errorText != null) {
                          setState(() {
                            _errorText = null;
                          });
                        }
                      },
                      style: const TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2B2942),
                      ),
                      decoration: InputDecoration(
                        labelText: 'Telefon Numarası',
                        hintText: '5550216355',
                        prefixIcon: const Icon(
                          Icons.phone_iphone_rounded,
                          color: Color(0xFF7B82C4),
                        ),
                        errorText: _errorText,
                        filled: true,
                        fillColor: const Color(0xFFF8F7FC),
                        labelStyle: const TextStyle(
                          color: Color(0xFF7B788E),
                          fontSize: 13,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(
                            color: Color(0xFFE4E0F3),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(
                            color: Color(0xFF7B82C4),
                            width: 1.5,
                          ),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(color: Colors.redAccent),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(
                            color: Colors.redAccent,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () =>
                            _continueWithPhone(_phoneController.text),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7B82C4),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: const Text(
                          'Devam Et',
                          style: TextStyle(
                            fontFamily: 'sans-serif',
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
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
    );
  }
}

class _PhoneAccountTile extends StatelessWidget {
  const _PhoneAccountTile({
    required this.label,
    required this.phone,
    required this.badgeColor,
    required this.onTap,
  });

  final String label;
  final String phone;
  final Color badgeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF8F7FC),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE4E0F3)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: badgeColor,
                child: const Icon(
                  Icons.call_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      phone,
                      style: const TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2B2942),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      style: const TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 12.5,
                        color: Color(0xFF7B788E),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF7B82C4)),
            ],
          ),
        ),
      ),
    );
  }
}

class AppleAccountSelectScreen extends StatefulWidget {
  const AppleAccountSelectScreen({super.key});

  @override
  State<AppleAccountSelectScreen> createState() =>
      _AppleAccountSelectScreenState();
}

class _AppleAccountSelectScreenState extends State<AppleAccountSelectScreen> {
  static const String _defaultAppleEmail = 'aygenc_05@icloud.com';
  late final TextEditingController _emailController;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: _defaultAppleEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _continueWithApple(String emailValue) {
    final trimmed = emailValue.trim();
    if (trimmed.isEmpty || !trimmed.contains('@')) {
      setState(() {
        _errorText = 'Lütfen geçerli bir iCloud / e-posta adresi gir.';
      });
      return;
    }

    final currentName = UserSession.userName.value.trim();
    UserSession.updateProfile(
      name: currentName.isEmpty ? 'Yasemin Çayır' : currentName,
      selectedAvatarPath: UserSession.avatarPath.value,
    );

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F5FB),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE4E0F3)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF3F4270).withValues(alpha: 0.08),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: Color(0xFF3F4270),
                          ),
                        ),
                        const Expanded(
                          child: Text(
                            'Apple ile Devam Et',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'sans-serif',
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF3F4270),
                            ),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _AppleAccountTile(
                      initial: 'A',
                      name: 'Aygenc',
                      email: _defaultAppleEmail,
                      badgeColor: const Color(0xFF7B82C4),
                      onTap: () => _continueWithApple(_defaultAppleEmail),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      onChanged: (_) {
                        if (_errorText != null) {
                          setState(() {
                            _errorText = null;
                          });
                        }
                      },
                      style: const TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2B2942),
                      ),
                      decoration: InputDecoration(
                        labelText: 'Apple Hesabı (iCloud)',
                        hintText: 'aygenc_05@icloud.com',
                        prefixIcon: const Icon(
                          Icons.apple,
                          color: Color(0xFF7B82C4),
                        ),
                        errorText: _errorText,
                        filled: true,
                        fillColor: const Color(0xFFF8F7FC),
                        labelStyle: const TextStyle(
                          color: Color(0xFF7B788E),
                          fontSize: 13,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(
                            color: Color(0xFFE4E0F3),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(
                            color: Color(0xFF7B82C4),
                            width: 1.5,
                          ),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(color: Colors.redAccent),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(
                            color: Colors.redAccent,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () =>
                            _continueWithApple(_emailController.text),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7B82C4),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: const Text(
                          'Devam Et',
                          style: TextStyle(
                            fontFamily: 'sans-serif',
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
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
    );
  }
}

class _AppleAccountTile extends StatelessWidget {
  const _AppleAccountTile({
    required this.initial,
    required this.name,
    required this.email,
    required this.badgeColor,
    required this.onTap,
  });

  final String initial;
  final String name;
  final String email;
  final Color badgeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF8F7FC),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE4E0F3)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: badgeColor,
                child: Text(
                  initial,
                  style: const TextStyle(
                    fontFamily: 'sans-serif',
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2B2942),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      email,
                      style: const TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 12.5,
                        color: Color(0xFF7B788E),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF7B82C4)),
            ],
          ),
        ),
      ),
    );
  }
}
