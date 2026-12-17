import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/common.dart';

/// Opens the camera and returns the first barcode seen, or null if closed.
Future<String?> scanBarcode(BuildContext context) => Navigator.push<String>(
  context,
  MaterialPageRoute(builder: (_) => const _ScannerScreen()),
);

class _ScannerScreen extends StatefulWidget {
  const _ScannerScreen();

  @override
  State<_ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<_ScannerScreen> {
  bool _done = false;

  void _onDetect(BarcodeCapture capture) {
    final code = capture.barcodes.firstOrNull?.rawValue;
    // The camera keeps reporting frames while the route closes.
    if (_done || code == null || code.isEmpty) return;
    _done = true;
    Navigator.pop(context, code);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Headline('Scan a barcode', size: 18)),
    body: MobileScanner(
      onDetect: _onDetect,
      placeholderBuilder: (_) => const ColoredBox(
        color: AppColors.ink,
        child: Center(child: BallLoader()),
      ),
      overlayBuilder: (context, constraints) => Center(
        child: Container(
          width: constraints.maxWidth * .78,
          height: 170,
          alignment: Alignment.bottomCenter,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.gold, width: 3),
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
      errorBuilder: (context, error) => EmptyState(
        icon: Icons.no_photography_outlined,
        message: error.errorCode == MobileScannerErrorCode.permissionDenied
            ? 'Allow camera access in your device settings to scan barcodes.'
            : 'The camera could not be opened.',
      ),
    ),
  );
}
