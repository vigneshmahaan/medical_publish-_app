import 'package:flutter/material.dart';

class PhiWarningBanner extends StatelessWidget {
  const PhiWarningBanner({super.key});

  void _showPrivacyDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.shield_outlined, size: 20, color: Color(0xFFB45309)),
            SizedBox(width: 8),
            Text('PHI-Free Guideline', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ],
        ),
        content: const Text(
          'Do not enter identifiable patient data (names, MRNs, exact birthdates, phone numbers, or addresses). Use synthetic or de-identified parameters only.',
          style: TextStyle(fontSize: 13, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _showPrivacyDetails(context),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF3C7),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFFDE68A)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.shield_outlined, size: 14, color: Color(0xFFB45309)),
            SizedBox(width: 6),
            Flexible(
              child: Text(
                'No patient names or IDs (PHI-free)',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF92400E),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(width: 5),
            Icon(Icons.info_outline_rounded, size: 13, color: Color(0xFFB45309)),
          ],
        ),
      ),
    );
  }
}
