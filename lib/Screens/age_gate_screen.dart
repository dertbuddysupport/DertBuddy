import 'package:flutter/material.dart';

class AgeGateScreen extends StatefulWidget {
  final VoidCallback onVerified;

  const AgeGateScreen({super.key, required this.onVerified});

  @override
  State<AgeGateScreen> createState() => _AgeGateScreenState();
}

class _AgeGateScreenState extends State<AgeGateScreen> {
  static const Color _bgColor = Color(0xFF0D0B14);
  static const Color _cardColor = Color(0xFF171424);
  static const Color _accentColor = Color(0xFF6C63FF);

  DateTime? _birthDate;
  bool _isDeclarationAccepted = false;
  String? _errorMessage;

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

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final initialDate =
        _birthDate ?? DateTime(now.year - 20, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1920, 1, 1),
      lastDate: now,
      helpText: 'Doğum Tarihinizi Seçin',
      cancelText: 'İptal',
      confirmText: 'Seç',
    );

    if (picked != null) {
      setState(() {
        _birthDate = picked;
        _errorMessage = null;
      });
    }
  }

  void _handleContinue() {
    if (_birthDate == null) {
      setState(() {
        _errorMessage = 'Lütfen önce doğum tarihinizi seçin.';
      });
      return;
    }

    final age = _calculateAge(_birthDate!, DateTime.now());
    if (age < 18) {
      setState(() {
        _errorMessage =
            'DertBuddy yalnızca 18 yaş ve üzeri kullanıcılar içindir.';
      });
      return;
    }

    if (!_isDeclarationAccepted) {
      setState(() {
        _errorMessage =
            'Devam etmek için 18 yaşından büyük olduğunuzu beyan etmelisiniz.';
      });
      return;
    }

    widget.onVerified();
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day.$month.${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: _cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.center,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _accentColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _accentColor.withValues(alpha: 0.45),
                          ),
                        ),
                        child: const Text(
                          '18+ Yaş Doğrulaması',
                          style: TextStyle(
                            color: _accentColor,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'DertBuddy’ye Hoş Geldin',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Platformumuz yalnızca 18 yaş ve üzeri yetişkin kullanıcıların erişimine açıktır.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13.5,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 22),
                    OutlinedButton.icon(
                      onPressed: _pickBirthDate,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white24),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(
                        Icons.cake_outlined,
                        color: _accentColor,
                      ),
                      label: Text(
                        _birthDate == null
                            ? 'Doğum Tarihini Seç'
                            : 'Doğum Tarihi: ${_formatDate(_birthDate!)}',
                      ),
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        setState(() {
                          _isDeclarationAccepted = !_isDeclarationAccepted;
                          _errorMessage = null;
                        });
                      },
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Checkbox(
                            value: _isDeclarationAccepted,
                            activeColor: _accentColor,
                            onChanged: (value) {
                              setState(() {
                                _isDeclarationAccepted = value ?? false;
                                _errorMessage = null;
                              });
                            },
                          ),
                          const Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(top: 10),
                              child: Text(
                                '18 yaşından büyük olduğumu beyan ederim; verdiğim bilgilerin doğruluğundan ve platform kullanımından doğabilecek tüm sorumluluk bana aittir.',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12.5,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _handleContinue,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _accentColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Onayla ve Devam Et',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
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
