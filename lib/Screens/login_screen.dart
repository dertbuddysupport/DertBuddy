import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:dertbuddy/Screens/home_screen.dart';
import 'package:dertbuddy/Screens/law_page.dart';
import 'package:dertbuddy/Screens/phone_auth_screen.dart';
import 'package:dertbuddy/Screens/theme_controller.dart';
import 'package:dertbuddy/Screens/user_session.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const String _demoEmail = 'dertbuddy.support@gmail.com';
  static const String _demoPassword = '1234*';

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );
  static const List<({String label, String assetPath})> _avatarOptions = [
    (label: 'Vera', assetPath: 'assets/Images/avatar_stw.png'),
    (label: 'Giray', assetPath: 'assets/Images/avatar_stm.png'),
    (label: 'Deniz', assetPath: 'assets/Images/avatar_nbw.png'),
    (label: 'Berke', assetPath: 'assets/Images/avatar_nbm.png'),
    (label: 'Nora', assetPath: 'assets/Images/avatar_ystw.jpeg'),
  ];

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final List<String> _genderOptions = const [
    'Kadın',
    'Erkek',
    'Non-binary',
    'Belirtmek istemiyorum',
  ];

  String? _selectedGender;
  String? _selectedAvatarPath;
  DateTime? _birthDate;
  bool _ageResponsibilityAccepted = false;
  bool _isRegisterMode = false;
  bool _legalApproved = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  String? _validateEmail(String rawEmail, {required bool isRegister}) {
    final email = rawEmail.trim();
    if (email.isEmpty) {
      return isRegister
          ? 'Lütfen bir e-posta adresi gir.'
          : 'Lütfen e-posta adresini gir.';
    }
    if (email.contains(' ') || !_emailRegex.hasMatch(email)) {
      return 'Lütfen geçerli bir e-posta adresi gir (ör. ad@alanadi.com).';
    }
    return null;
  }

  String? _validateRegisterPassword(String password) {
    if (password.isEmpty) {
      return 'Lütfen bir şifre belirle.';
    }
    if (password.length < 8) {
      return 'Şifre en az 8 karakter olmalıdır.';
    }
    if (!RegExp(r'[A-Za-zçğıöşüÇĞİÖŞÜ]').hasMatch(password)) {
      return 'Şifre en az bir harf içermelidir.';
    }
    if (!RegExp(r'\d').hasMatch(password)) {
      return 'Şifre en az bir rakam içermelidir.';
    }
    return null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  int _calculateAge(DateTime birthDate, DateTime now) {
    int age = now.year - birthDate.year;
    final hasHadBirthdayThisYear =
        (now.month > birthDate.month) ||
        (now.month == birthDate.month && now.day >= birthDate.day);
    if (!hasHadBirthdayThisYear) {
      age--;
    }
    return age;
  }

  DateTime _getMaxAllowedBirthDate(DateTime now) {
    final targetYear = now.year - 18;
    final lastDayOfTargetMonth = DateTime(targetYear, now.month + 1, 0).day;
    final safeDay = now.day > lastDayOfTargetMonth
        ? lastDayOfTargetMonth
        : now.day;
    return DateTime(targetYear, now.month, safeDay);
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day.$month.${date.year}';
  }

  Future<DateTime?> _pickBirthDate(
    BuildContext context,
    DateTime? currentBirthDate,
  ) async {
    final now = DateTime.now();
    final maxAllowedDate = _getMaxAllowedBirthDate(now);
    final initialDate =
        (currentBirthDate != null && !currentBirthDate.isAfter(maxAllowedDate))
        ? currentBirthDate
        : DateTime(
            maxAllowedDate.year - 2,
            maxAllowedDate.month,
            maxAllowedDate.day,
          );

    return showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1920, 1, 1),
      lastDate: maxAllowedDate,
      helpText: 'Doğum Tarihinizi Seçin (En az 18 yaş)',
      cancelText: 'İptal',
      confirmText: 'Seç',
    );
  }

  void _resetRegisterFields() {
    _selectedAvatarPath = null;
    _birthDate = null;
    _ageResponsibilityAccepted = false;
    _legalApproved = false;
    _errorMessage = null;
  }

  Future<bool> _openLawPageForNewUser() async {
    final bool? approved = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const LawPage()));

    if (approved == true) {
      setState(() {
        _legalApproved = true;
        _errorMessage = null;
      });
      return true;
    }
    return false;
  }

  Future<bool> _openRegistrationVerificationDialog() async {
    DateTime? tempBirthDate = _birthDate;
    bool tempAgeAccepted = _ageResponsibilityAccepted;
    bool tempLegalApproved = _legalApproved;
    String? dialogError;

    final bool? completed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: const Text(
                'Yaş ve Onay Bilgileri',
                style: TextStyle(
                  fontFamily: 'sans-serif',
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kaydı tamamlamak için doğum tarihini seç ve onay kutularını işaretle.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.black54,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await _pickBirthDate(
                            context,
                            tempBirthDate,
                          );
                          if (picked == null) return;

                          if (_calculateAge(picked, DateTime.now()) < 18) {
                            setDialogState(() {
                              tempBirthDate = null;
                              dialogError =
                                  'DertBuddy yalnızca 18 yaş ve üzeri kullanıcılar içindir.';
                            });
                            return;
                          }

                          setDialogState(() {
                            tempBirthDate = picked;
                            dialogError = null;
                          });
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.black87,
                          side: BorderSide(color: Colors.grey.shade300),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        icon: const Icon(
                          Icons.cake_outlined,
                          size: 18,
                          color: Colors.black87,
                        ),
                        label: Text(
                          tempBirthDate == null
                              ? 'Doğum Tarihini Seç (18+)'
                              : 'Doğum Tarihi: ${_formatDate(tempBirthDate!)}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    InkWell(
                      onTap: () {
                        setDialogState(() {
                          tempAgeAccepted = !tempAgeAccepted;
                          dialogError = null;
                        });
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              tempAgeAccepted
                                  ? Icons.check_box
                                  : Icons.check_box_outline_blank,
                              size: 20,
                              color: tempAgeAccepted
                                  ? Colors.black
                                  : Colors.black54,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                '18 yaşından büyük olduğumu beyan ederim; verdiğim bilgilerin doğruluğundan ve platform kullanımından doğabilecek tüm sorumluluk bana aittir.',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  height: 1.35,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () async {
                        final ok = await _openLawPageForNewUser();
                        if (ok) {
                          setDialogState(() {
                            tempLegalApproved = true;
                            dialogError = null;
                          });
                        }
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Icon(
                              tempLegalApproved
                                  ? Icons.check_box
                                  : Icons.check_box_outline_blank,
                              size: 20,
                              color: tempLegalApproved
                                  ? Colors.black
                                  : Colors.black54,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                tempLegalApproved
                                    ? 'KVKK ve Sorumluluk Kabul metinleri onaylandı'
                                    : 'KVKK ve Sorumluluk Kabul metinlerini oku ve onayla',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: tempLegalApproved
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: Colors.black87,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (dialogError != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        dialogError!,
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text(
                    'İptal',
                    style: TextStyle(color: Colors.black54),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (tempBirthDate == null) {
                      setDialogState(() {
                        dialogError =
                            'Devam etmek için lütfen doğum tarihini seç.';
                      });
                      return;
                    }
                    if (_calculateAge(tempBirthDate!, DateTime.now()) < 18) {
                      setDialogState(() {
                        dialogError =
                            'DertBuddy yalnızca 18 yaş ve üzeri kullanıcılar içindir.';
                      });
                      return;
                    }
                    if (!tempAgeAccepted) {
                      setDialogState(() {
                        dialogError =
                            '18 yaşından büyük olduğuna dair beyan ve sorumluluk kutusunu işaretlemelisin.';
                      });
                      return;
                    }
                    if (!tempLegalApproved) {
                      setDialogState(() {
                        dialogError =
                            'Kaydı tamamlamak için KVKK ve Sorumluluk Kabul metinlerini onaylamalısın.';
                      });
                      return;
                    }

                    Navigator.of(dialogContext).pop(true);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    'Onayla ve Tamamla',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (completed == true) {
      setState(() {
        _birthDate = tempBirthDate;
        _ageResponsibilityAccepted = tempAgeAccepted;
        _legalApproved = tempLegalApproved;
        _errorMessage = null;
      });
      return true;
    }

    return false;
  }

  Future<void> _handleSubmit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (_isRegisterMode) {
      final name = _nameController.text.trim();
      if (name.isEmpty || _selectedGender == null) {
        setState(() {
          _errorMessage =
              'Lütfen ad/rumuz, e-posta, şifre ve cinsiyet alanlarını doldur.';
        });
        return;
      }

      final emailError = _validateEmail(email, isRegister: true);
      if (emailError != null) {
        setState(() {
          _errorMessage = emailError;
        });
        return;
      }

      final passwordError = _validateRegisterPassword(password);
      if (passwordError != null) {
        setState(() {
          _errorMessage = passwordError;
        });
        return;
      }

      final verified = await _openRegistrationVerificationDialog();
      if (!verified || !mounted) return;

      UserSession.updateProfile(
        name: name,
        selectedAvatarPath: _selectedAvatarPath,
      );

      await _syncAuthAndTheme(
        email: email,
        authProvider: 'email',
        displayName: name,
        gender: _selectedGender,
        avatarPath: _selectedAvatarPath,
        birthDate: _birthDate,
        isLegalApproved: _legalApproved,
      );

      setState(() {
        _errorMessage = null;
      });
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const HomeScreen(showTourOnStart: true),
        ),
      );
      return;
    }

    final emailError = _validateEmail(email, isRegister: false);
    if (emailError != null) {
      setState(() {
        _errorMessage = emailError;
      });
      return;
    }

    if (password.isEmpty) {
      setState(() {
        _errorMessage = 'Lütfen şifreni gir.';
      });
      return;
    }

    if (email == _demoEmail && password == _demoPassword) {
      setState(() {
        _errorMessage = null;
      });
      await _syncAuthAndTheme(email: email, authProvider: 'email');
      if (!mounted) return;
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
    } else {
      setState(() {
        _errorMessage = 'E-posta adresi veya şifre hatalı.';
      });
    }
  }

  Future<int?> _syncAuthAndTheme({
    required String email,
    required String authProvider,
    String? displayName,
    String? gender,
    String? avatarPath,
    DateTime? birthDate,
    bool isLegalApproved = false,
  }) async {
    try {
      final uri = Uri.parse('http://localhost:5005/api/auth/login');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email,
              'displayName': displayName,
              'authProvider': authProvider,
              'gender': gender,
              'avatarPath': avatarPath,
              'birthDate': birthDate == null
                  ? null
                  : '${birthDate.year.toString().padLeft(4, '0')}-'
                        '${birthDate.month.toString().padLeft(2, '0')}-'
                        '${birthDate.day.toString().padLeft(2, '0')}',
              'isLegalApproved': isLegalApproved,
              'isDarkMode':
                  AppThemeController.themeMode.value == ThemeMode.dark,
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return null;
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final userMap =
          (data['user'] as Map?)?.cast<String, dynamic>() ?? const {};
      final int? userId = (userMap['id'] ?? userMap['Id']) as int?;
      final bool serverIsDarkMode =
          (userMap['isDarkMode'] ?? userMap['is_dark_mode'] ?? false) == true;

      final dynamic rawAvatar =
          userMap['avatarPath'] ??
          userMap['avatar_path'] ??
          userMap['authorAvatar'];
      final String? serverAvatarPath =
          (rawAvatar is String && rawAvatar.trim().isNotEmpty)
          ? rawAvatar.trim()
          : null;

      final dynamic rawName =
          userMap['displayName'] ?? userMap['display_name'] ?? userMap['name'];
      final String? serverName =
          (rawName is String && rawName.trim().isNotEmpty)
          ? rawName.trim()
          : null;

      if (userId != null && userId > 0) {
        await AppThemeController.syncFromLogin(
          userId: userId,
          serverIsDarkMode: serverIsDarkMode,
        );

        if (serverAvatarPath != null || serverName != null) {
          UserSession.updateProfile(
            name: serverName ?? 'Kullanıcı',
            selectedAvatarPath: serverAvatarPath,
          );
        }

        return userId;
      }
    } catch (e) {
      debugPrint('AUTH THEME SYNC ERROR: $e');
    }
    return null;
  }

  void _openGoogleSlideScreen() {
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (context, animation, secondaryAnimation) {
          return const GoogleAccountSelectScreen();
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final offsetAnimation =
              Tween<Offset>(
                begin: const Offset(1.0, 0.0),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              );
          return SlideTransition(position: offsetAnimation, child: child);
        },
      ),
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
      height: 46,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
            side: borderColor != null
                ? BorderSide(color: borderColor, width: 1)
                : BorderSide.none,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            const SizedBox(width: 10),
            Text(
              text,
              style: TextStyle(
                fontFamily: 'sans-serif',
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarSelector() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade300),
        color: Colors.grey.shade50,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              const Text(
                'Profil Resmi (İsteğe Bağlı)',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              InkWell(
                onTap: () {
                  setState(() {
                    _selectedAvatarPath = null;
                    _errorMessage = null;
                  });
                },
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  child: Text(
                    'Boş Profil',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: _selectedAvatarPath == null
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: _selectedAvatarPath == null
                          ? Colors.black
                          : Colors.black54,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: () {
                  setState(() {
                    _selectedAvatarPath = null;
                    _errorMessage = null;
                  });
                },
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(
                          color: _selectedAvatarPath == null
                              ? Colors.black
                              : Colors.grey.shade300,
                          width: _selectedAvatarPath == null ? 2 : 1,
                        ),
                      ),
                      child: const Icon(
                        Icons.person_outline,
                        size: 22,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Boş',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: _selectedAvatarPath == null
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: _selectedAvatarPath == null
                            ? Colors.black
                            : Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              ..._avatarOptions.map((item) {
                final bool isSelected = _selectedAvatarPath == item.assetPath;
                return InkWell(
                  onTap: () {
                    setState(() {
                      _selectedAvatarPath = isSelected ? null : item.assetPath;
                      _errorMessage = null;
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Column(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? Colors.black
                                : Colors.grey.shade300,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            item.assetPath,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.person_outline,
                                size: 22,
                                color: Colors.black54,
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected ? Colors.black : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ],
      ),
    );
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
        Text(
          _isRegisterMode ? 'Aramıza katıl :)' : 'Girince alışıyorsun :)',
          style: const TextStyle(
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
              _buildSocialButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PhoneAccountSelectScreen(),
                    ),
                  );
                },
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
              _buildSocialButton(
                onPressed: _openGoogleSlideScreen,
                icon: const Text(
                  'G',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'sans-serif',
                    color: Color(0xff4285F4),
                  ),
                ),
                text: 'Continue with Google',
                backgroundColor: Colors.white,
                textColor: Colors.black87,
                borderColor: Colors.grey.shade300,
              ),
              const SizedBox(height: 12),
              _buildSocialButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const AppleAccountSelectScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.apple, size: 20, color: Colors.black),
                text: 'Apple ile devam et',
                backgroundColor: Colors.white,
                textColor: Colors.black,
                borderColor: Colors.grey.shade300,
              ),
              const SizedBox(height: 16),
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
              if (_isRegisterMode) ...[
                const SizedBox(height: 16),
                _buildAvatarSelector(),
                const SizedBox(height: 16),
                TextField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  style: const TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Ad veya Rumuz',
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
                DropdownButtonFormField<String>(
                  initialValue: _selectedGender,
                  style: const TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                  items: _genderOptions
                      .map(
                        (gender) => DropdownMenuItem<String>(
                          value: gender,
                          child: Text(
                            gender,
                            style: const TextStyle(
                              fontFamily: 'sans-serif',
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedGender = val;
                      _errorMessage = null;
                    });
                  },
                  decoration: InputDecoration(
                    labelText: 'Cinsiyet',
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
                      vertical: 14,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                style: const TextStyle(
                  fontFamily: 'sans-serif',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
                decoration: InputDecoration(
                  labelText: _isRegisterMode
                      ? 'E-posta adresi'
                      : 'E-posta adresi veya kullanıcı adı',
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
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _handleSubmit(),
                style: const TextStyle(
                  fontFamily: 'sans-serif',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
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
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20,
                      color: Colors.black54,
                    ),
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
                const SizedBox(height: 12),
                Text(
                  _errorMessage!,
                  style: const TextStyle(
                    color: Colors.redAccent,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(
                    _isRegisterMode ? 'Kayıt Ol' : 'Giriş Yap',
                    style: const TextStyle(
                      fontFamily: 'sans-serif',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextButton(
                onPressed: () {
                  setState(() {
                    _isRegisterMode = !_isRegisterMode;
                    _errorMessage = null;
                    if (!_isRegisterMode) {
                      _resetRegisterFields();
                    }
                  });
                },
                child: Text(
                  _isRegisterMode
                      ? 'Zaten hesabın var mı? Giriş yap'
                      : 'Hesabın yok mu? Kayıt ol',
                  style: const TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class GoogleAccountSelectScreen extends StatelessWidget {
  const GoogleAccountSelectScreen({super.key});

  Future<void> _selectAccount(
    BuildContext context, {
    required String name,
    required String email,
  }) async {
    final int resolvedUserId =
        email.trim().toLowerCase() == 'dertbuddy.support@gmail.com' ? 2 : 3;

    await UserSession.setSession(
      id: resolvedUserId,
      name: name,
      selectedAvatarPath: null,
    );

    bool syncedFromServer = false;

    try {
      final uri = Uri.parse('http://localhost:5005/api/auth/login');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email,
              'displayName': name,
              'authProvider': 'google',
            }),
          )
          .timeout(const Duration(seconds: 6));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final userMap =
            (data['user'] as Map?)?.cast<String, dynamic>() ?? const {};
        final int? serverUserId = (userMap['id'] ?? userMap['Id']) as int?;
        final bool serverIsDarkMode =
            (userMap['isDarkMode'] ?? userMap['is_dark_mode'] ?? false) == true;
        final dynamic rawAvatar =
            userMap['avatarPath'] ??
            userMap['avatar_path'] ??
            userMap['authorAvatar'];
        final String? serverAvatarPath =
            (rawAvatar is String && rawAvatar.trim().isNotEmpty)
            ? rawAvatar.trim()
            : null;
        final dynamic rawName =
            userMap['displayName'] ??
            userMap['display_name'] ??
            userMap['name'];
        final String? serverName =
            (rawName is String && rawName.trim().isNotEmpty)
            ? rawName.trim()
            : null;

        if (serverUserId != null && serverUserId > 0) {
          await AppThemeController.syncFromLogin(
            userId: serverUserId,
            serverIsDarkMode: serverIsDarkMode,
          );
          await UserSession.setSession(
            id: serverUserId,
            name: serverName ?? name,
            selectedAvatarPath: serverAvatarPath,
          );
          syncedFromServer = true;
        }
      }
    } catch (_) {
      // Çevrimdışı/API erişimsiz durumda yerel session ile devam et.
    }

    if (!syncedFromServer) {
      await AppThemeController.loadSavedTheme(userId: resolvedUserId);
    }

    if (!context.mounted) return;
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
                            'Google Hesabı Seç',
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
                    _GoogleAccountTile(
                      initial: 'Y',
                      name: 'Yasemin Çayır',
                      email: 'dertbuddy.support@gmail.com',
                      badgeColor: const Color(0xFF7B82C4),
                      onTap: () => _selectAccount(
                        context,
                        name: 'Yasemin Çayır',
                        email: 'dertbuddy.support@gmail.com',
                      ),
                    ),
                    const SizedBox(height: 10),
                    _GoogleAccountTile(
                      initial: 'D',
                      name: 'Demo Kullanıcı',
                      email: 'dertbuddy.demo@gmail.com',
                      badgeColor: const Color(0xFF9A7BC4),
                      onTap: () => _selectAccount(
                        context,
                        name: 'Demo Kullanıcı',
                        email: 'dertbuddy.demo@gmail.com',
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

class _GoogleAccountTile extends StatelessWidget {
  const _GoogleAccountTile({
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
