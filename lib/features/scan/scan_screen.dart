import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../domain/qr_payload.dart';
import '../../widgets/common.dart';
import '../../widgets/sub_page.dart';

/// Camera scanner. Closes with the [QrPayload] it read; an id or token can
/// also be typed when the camera or the print is not usable.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _camera = MobileScannerController(formats: [BarcodeFormat.qrCode]);
  final _typed = TextEditingController();
  bool _done = false;
  bool _unknown = false;

  @override
  void dispose() {
    _camera.dispose();
    _typed.dispose();
    super.dispose();
  }

  void _read(String raw) {
    if (_done) return;
    final code = QrPayload.parse(raw);
    if (code == null) {
      if (!_unknown) setState(() => _unknown = true);
      return;
    }
    // The camera reports the same code many times a second.
    _done = true;
    context.pop(code);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: SubPageBar(l.scanTitle),
      body: Column(
        children: [
          Expanded(
            child: MobileScanner(
              controller: _camera,
              onDetect: (capture) {
                for (final b in capture.barcodes) {
                  if (b.rawValue != null) _read(b.rawValue!);
                }
              },
              errorBuilder: (context, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l.scanNoCamera, textAlign: TextAlign.center),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Gapped(
                gap: 10,
                children: [
                  Text(l.scanHelp),
                  if (_unknown)
                    ToneBox(tone: BoxTone.warn, child: Text(l.scanUnknown)),
                  Row(
                    spacing: 10,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _typed,
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(hintText: l.scanManual),
                          onSubmitted: _read,
                        ),
                      ),
                      FilledButton(
                        onPressed: () => _read(_typed.text),
                        child: Text(l.scanOpen),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
