import 'package:flutter/material.dart';

class TourStep {
  final String title;
  final String description;
  final Alignment badgeAlignment;
  final EdgeInsets badgePadding;

  const TourStep({
    required this.title,
    required this.description,
    required this.badgeAlignment,
    required this.badgePadding,
  });
}

class OnboardingTourOverlay extends StatefulWidget {
  final VoidCallback onFinish;

  const OnboardingTourOverlay({super.key, required this.onFinish});

  @override
  State<OnboardingTourOverlay> createState() => _OnboardingTourOverlayState();
}

class _OnboardingTourOverlayState extends State<OnboardingTourOverlay> {
  int _currentIndex = 0;

  static const List<TourStep> _steps = [
    TourStep(
      title: 'Kategoriler Menüsü',
      description:
          'Sol üstteki menüden dert kategorilerini gezebilir, seçtiğin alana göre akışı filtreleyebilirsin.',
      badgeAlignment: Alignment.topLeft,
      badgePadding: EdgeInsets.only(top: 68, left: 20, right: 20),
    ),
    TourStep(
      title: 'İçini Dök & Paylaş',
      description:
          'Ortadaki alandan paylaşım yapabilir, diğer gönderilere "Yanındayım" veya "Saygı duyuyorum" diyebilirsin.',
      badgeAlignment: Alignment.center,
      badgePadding: EdgeInsets.symmetric(horizontal: 24),
    ),
    TourStep(
      title: 'Üst Menü & Sayfalar',
      description:
          'Üst gezinme çubuğundan diğer bölümlere kolayca geçebilirsin.',
      badgeAlignment: Alignment.topCenter,
      badgePadding: EdgeInsets.only(top: 68, left: 20, right: 20),
    ),
  ];

  void _nextStep() {
    if (_currentIndex < _steps.length - 1) {
      setState(() {
        _currentIndex++;
      });
    } else {
      widget.onFinish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_currentIndex];
    final isLast = _currentIndex == _steps.length - 1;

    return Material(
      color: Colors.black.withValues(alpha: 0.62),
      child: Stack(
        children: [
          // Arka plana basınca da adım ilerleyebilsin
          Positioned.fill(
            child: GestureDetector(
              onTap: _nextStep,
              behavior: HitTestBehavior.opaque,
              child: const SizedBox.expand(),
            ),
          ),

          // Animasyonlu ipucu kartı
          Align(
            alignment: step.badgeAlignment,
            child: Padding(
              padding: step.badgePadding,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.94, end: 1.0).animate(
                        CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOutCubic,
                        ),
                      ),
                      child: child,
                    ),
                  );
                },
                child: ConstrainedBox(
                  key: ValueKey<int>(_currentIndex),
                  constraints: const BoxConstraints(maxWidth: 380),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF171424),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xFF6C63FF).withValues(alpha: 0.6),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.35),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Adım ${_currentIndex + 1} / ${_steps.length}',
                              style: const TextStyle(
                                color: Color(0xFF9EA2D8),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            TextButton(
                              onPressed: widget.onFinish,
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.white60,
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text(
                                'Atla',
                                style: TextStyle(fontSize: 12.5),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          step.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          step.description,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13.5,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Adım göstergesi noktaları
                            Row(
                              children: List.generate(_steps.length, (i) {
                                final active = i == _currentIndex;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin: const EdgeInsets.only(right: 6),
                                  width: active ? 18 : 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: active
                                        ? const Color(0xFF6C63FF)
                                        : Colors.white24,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                );
                              }),
                            ),
                            ElevatedButton(
                              onPressed: _nextStep,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF6C63FF),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                isLast ? 'Başlayalım' : 'Devam',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13.5,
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
        ],
      ),
    );
  }
}
