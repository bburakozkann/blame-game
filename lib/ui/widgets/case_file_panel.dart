import 'package:flutter/material.dart';

class CaseFilePanel extends StatelessWidget {
  const CaseFilePanel({
    required this.child,
    this.stamp,
    super.key,
  });

  final Widget child;
  final String? stamp;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xCCF3DFA4),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFF6C4A24), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x336C4A24),
            offset: Offset(0, 5),
            blurRadius: 10,
          ),
        ],
      ),
      child: Stack(
        children: [
          DefaultTextStyle.merge(
            style: const TextStyle(color: Color(0xFF1D1A16)),
            child: child,
          ),
          if (stamp != null)
            Positioned(
              right: 0,
              top: 0,
              child: Transform.rotate(
                angle: -0.14,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFB71C1C), width: 2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    stamp!,
                    style: const TextStyle(
                      color: Color(0xFFB71C1C),
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0,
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
