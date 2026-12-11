import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

Future<Uint8List?> captureWebPhoto(String take, String cancel) async {
  final pending = web.window.navigator.mediaDevices
      .getUserMedia(
        web.MediaStreamConstraints(video: {'facingMode': 'user'}.jsify()!),
      )
      .toDart;
  final web.MediaStream stream;
  try {
    stream = await pending.timeout(const Duration(seconds: 20));
  } on TimeoutException {
    unawaited(pending.then(_stop, onError: (Object _) {}));
    rethrow;
  }
  final dialog = web.HTMLDialogElement();
  final video = web.HTMLVideoElement()
    ..srcObject = stream
    ..autoplay = true
    ..muted = true
    ..playsInline = true;
  video.style
    ..maxWidth = 'min(75vw, 460px)'
    ..display = 'block';
  final confirm = web.HTMLButtonElement()..textContent = take;
  final close = web.HTMLButtonElement()..textContent = cancel;
  final output = Completer<Uint8List?>();
  confirm.addEventListener(
    'click',
    ((web.Event _) {
      if (output.isCompleted ||
          video.videoWidth == 0 ||
          video.videoHeight == 0) {
        return;
      }
      final scale = video.videoWidth > video.videoHeight
          ? 640 / video.videoWidth
          : 640 / video.videoHeight;
      final canvas = web.HTMLCanvasElement()
        ..width = (video.videoWidth * scale).round()
        ..height = (video.videoHeight * scale).round();
      final context = canvas.getContext('2d') as web.CanvasRenderingContext2D;
      context.drawImage(video, 0, 0, canvas.width, canvas.height);
      final uri = canvas.toDataURL('image/jpeg', 0.78.toJS);
      output.complete(base64Decode(uri.substring(uri.indexOf(',') + 1)));
    }).toJS,
  );
  void end(web.Event _) {
    if (!output.isCompleted) output.complete(null);
  }

  close.addEventListener('click', end.toJS);
  dialog.addEventListener('close', end.toJS);
  dialog
    ..appendChild(video)
    ..appendChild(confirm)
    ..appendChild(close);
  web.document.body!.appendChild(dialog);
  try {
    dialog.showModal();
    return await output.future;
  } finally {
    _stop(stream);
    dialog.remove();
  }
}

void _stop(web.MediaStream stream) {
  for (final track in stream.getTracks().toDart) {
    track.stop();
  }
}
