import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NameCard extends StatefulWidget {
  final String arabic;
  final String english;
  final int index;
  const NameCard({super.key, required this.index, required this.arabic, required this.english});

  @override
  State<NameCard> createState() => NameCardState();
}

class NameCardState extends State<NameCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryPurple = Color(0xFF672CBC);
    const Color textDark = Colors.black;
    const Color secondaryGrey = Color(0xFF8789A3);
    // Light purple shade for the background
    final Color lightPurpleBg = primaryPurple.withValues(alpha: 0.05);

    final int number = widget.index + 1;
    final String arabicName = widget.arabic;
    final String englishName = widget.english;

    return GestureDetector(
      onTapDown: (_) {
        _controller.forward();
        setState(() => _pressed = true);
      },
      onTapUp: (_) {
        _controller.reverse();
        setState(() => _pressed = false);
      },
      onTapCancel: () {
        _controller.reverse();
        setState(() => _pressed = false);
      },
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Container(
          decoration: BoxDecoration(
            color: _pressed ? primaryPurple.withValues(alpha: 0.1) : lightPurpleBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: primaryPurple.withValues(alpha: 0.15),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: primaryPurple.withValues(alpha: _pressed ? 0.02 : 0.05),
                blurRadius: _pressed ? 2 : 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(
                      color: primaryPurple.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '$number',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: primaryPurple,
                      ),
                    ),
                  ),
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 20, 8, 8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          arabicName,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: GoogleFonts.amiriQuran(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: textDark,
                            height: 1.6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 0.7,
                              color: primaryPurple.withValues(alpha: 0.1),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: Container(
                              width: 4,
                              height: 4,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: primaryPurple.withValues(alpha: 0.3),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              height: 0.7,
                              color: primaryPurple.withValues(alpha: 0.1),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          englishName,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: secondaryGrey,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
