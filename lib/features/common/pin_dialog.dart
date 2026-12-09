import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/settings.dart';

/// PIN yoksa doğrudan true döner. Varsa PIN sorar.
Future<bool> askPin(BuildContext context, PinService pin, {String title = 'PIN girin'}) async {
  if (!pin.isSet) return true;
  final ctl = TextEditingController();
  String? err;
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => StatefulBuilder(builder: (c, setS) {
      void submit() {
        if (pin.verify(ctl.text)) {
          Navigator.pop(c, true);
        } else {
          setS(() => err = pin.isLockedOut ? 'Çok fazla deneme. 30 sn bekleyin.' : 'PIN hatalı.');
          ctl.clear();
        }
      }

      return AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctl,
          autofocus: true,
          obscureText: true,
          maxLength: 4,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(errorText: err),
          onSubmitted: (_) => submit(),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Vazgeç')),
          FilledButton(onPressed: submit, child: const Text('Aç')),
        ],
      );
    }),
  );
  ctl.dispose();
  return ok ?? false;
}

/// Yeni PIN belirleme (iki kez girilir). Başarılıysa true.
Future<bool> createPin(BuildContext context, PinService pin) async {
  final a = TextEditingController(), b = TextEditingController();
  String? err;
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => StatefulBuilder(builder: (c, setS) {
      InputDecoration dec(String l) => InputDecoration(labelText: l, counterText: '');
      return AlertDialog(
        title: const Text('Yeni PIN belirle'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: a, autofocus: true, obscureText: true, maxLength: 4,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: dec('4 haneli PIN')),
          TextField(controller: b, obscureText: true, maxLength: 4, keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: dec('PIN tekrar').copyWith(errorText: err)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Vazgeç')),
          FilledButton(
            onPressed: () {
              if (a.text.length != 4) return setS(() => err = 'PIN 4 haneli olmalı.');
              if (a.text != b.text) return setS(() => err = 'PIN\'ler eşleşmiyor.');
              pin.setPin(a.text);
              Navigator.pop(c, true);
            },
            child: const Text('Kaydet'),
          ),
        ],
      );
    }),
  );
  a.dispose();
  b.dispose();
  return ok ?? false;
}
