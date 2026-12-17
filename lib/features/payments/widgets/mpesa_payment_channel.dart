import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/app_theme.dart';

class MpesaPaymentChannel extends StatelessWidget {
  const MpesaPaymentChannel({
    super.key,
    required this.phoneController,
    required this.isSubmitting,
    required this.outstandingBalance,
    required this.onSubmit,
  });

  final TextEditingController phoneController;
  final bool isSubmitting;
  final double outstandingBalance;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF0F6B4F).withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: const Color(0xFF0F6B4F).withValues(alpha: 0.15)),
        ),
        child: Row(children: [
          const Icon(Icons.info_outline, color: Color(0xFF0F6B4F), size: 20),
          const SizedBox(width: 10),
          Expanded(
              child: Text(
            'Enter your Safaricom phone number. A PIN prompt will appear on your phone.',
            style: GoogleFonts.dmSans(
                fontSize: 12, color: const Color(0xFF0F6B4F)),
          )),
        ]),
      ),
      const SizedBox(height: 18),
      Text('M-Pesa Phone Number',
          style: GoogleFonts.dmSans(
              fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.navy)),
      const SizedBox(height: 6),
      TextField(
        controller: phoneController,
        keyboardType: TextInputType.phone,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.phone_android,
              size: 20, color: Color(0xFF0F6B4F)),
          hintText: 'e.g. 0712345678 or 254712345678',
          filled: true,
          fillColor: const Color(0xFFF9FAFB),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      const SizedBox(height: 24),
      SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: isSubmitting ? null : onSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F6B4F),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: isSubmitting
                ? const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                        SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white)),
                        SizedBox(width: 12),
                        Text('SENDING STK PROMPT...'),
                      ])
                : Text(
                    'PAY KSh ${outstandingBalance.toStringAsFixed(2)} VIA M-PESA',
                    style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8)),
          )),
    ]);
  }
}
