import 'package:flutter/material.dart';
import 'package:gamenight2238588/pages/misenpage.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScanQrPage extends StatefulWidget {
  const ScanQrPage({super.key});

  @override
  State<ScanQrPage> createState() => _ScanQrPageState();
}

class _ScanQrPageState extends State<ScanQrPage> {
  bool _fini = false;

  @override
  Widget build(BuildContext context) {
    return MiseEnPage(
      titre: 'Scanner le code QR',
      child: MobileScanner(
        onDetect: (capture) {
          if (_fini) {
            return;
          }
          final valeur = capture.barcodes.firstOrNull?.rawValue;
          if (valeur == null) {
            return;
          }
          _fini = true;
          Navigator.pop(context, valeur);
        },
      ),
    );
  }
}
