import 'dart:io';
import 'package:flutter/material.dart';

class ShopPhoto extends StatelessWidget {
  final File file;
  const ShopPhoto(this.file, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
              onTap: () => showDialog<void>(
                  context: context,
                  builder: (context) => Dialog.fullscreen(
                      backgroundColor: Colors.black,
                      child: SafeArea(
                          child: Stack(children: [
                        Positioned.fill(
                            child: InteractiveViewer(
                                child: Image.file(file, fit: BoxFit.contain))),
                        const CloseButton(color: Colors.white)
                      ])))),
              child: Image.file(file,
                  semanticLabel: 'View shop front',
                  width: double.infinity,
                  height: 160,
                  fit: BoxFit.cover,
                  cacheWidth: 800,
                  errorBuilder: (_, error, stack) =>
                      const Text('Photo unavailable')))));
}
