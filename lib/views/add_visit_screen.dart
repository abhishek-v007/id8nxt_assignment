import 'dart:io';
import '../services/shop_photos.dart';
import '../widgets/shop_photo.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/visit_outcome.dart';
import '../controllers/visit_controller.dart';

class AddVisitScreen extends StatefulWidget {
  const AddVisitScreen({super.key});
  @override
  State<AddVisitScreen> createState() => _AddVisitScreenState();
}

class _AddVisitScreenState extends State<AddVisitScreen> {
  final form = GlobalKey<FormState>();
  String name = '', note = '';
  VisitOutcome? outcome;
  bool saving = false;
  File? photo;
  bool capturing = false;
  Future<void> capture() async {
    FocusScope.of(context).unfocus();
    setState(() => capturing = true);
    try {
      final result = await ShopPhotos.capture();
      if (mounted && result != null) photo = result;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'Could not take a photo. Check camera access or save without a photo.')));
      }
    } finally {
      if (mounted) setState(() => capturing = false);
    }
  }

  Future<void> save() async {
    if (saving || !form.currentState!.validate()) return;
    setState(() => saving = true);
    try {
      await context
          .read<VisitController>()
          .save(name, outcome!, note, photo: photo);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(() => saving = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Could not save locally. Please try again.')));
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
      canPop: !saving,
      child: Scaffold(
          appBar: AppBar(title: const Text('Log a visit')),
          body: SafeArea(
              child: Center(
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Form(
                          key: form,
                          child: ListView(
                              padding: const EdgeInsets.all(20),
                              children: [
                                const Text('Enter your shop visit details.'),
                                const SizedBox(height: 24),
                                TextFormField(
                                    enabled: !saving,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    decoration: const InputDecoration(
                                        labelText: 'Shop name *',
                                        hintText: 'Enter shop name'),
                                    validator: (v) =>
                                        v == null || v.trim().isEmpty
                                            ? 'Enter a shop name'
                                            : null,
                                    onChanged: (v) => name = v),
                                const SizedBox(height: 22),
                                DropdownButtonFormField<VisitOutcome>(
                                    isExpanded: true,
                                    decoration: const InputDecoration(
                                        labelText: 'Visit outcome *'),
                                    items: [
                                      for (final option in VisitOutcome.values)
                                        DropdownMenuItem(
                                            value: option,
                                            child: Text(option.label))
                                    ],
                                    validator: (v) =>
                                        v == null ? 'Select an outcome' : null,
                                    onChanged:
                                        saving ? null : (v) => outcome = v),
                                const SizedBox(height: 22),
                                TextFormField(
                                    enabled: !saving,
                                    minLines: 4,
                                    maxLines: 8,
                                    decoration: const InputDecoration(
                                        labelText: 'Notes',
                                        hintText: 'Add visit notes...',
                                        alignLabelWithHint: true),
                                    onChanged: (v) => note = v),
                                const SizedBox(height: 16),
                                if (photo != null) ShopPhoto(photo!),
                                Row(children: [
                                  Expanded(
                                      child: OutlinedButton.icon(
                                          onPressed: saving || capturing
                                              ? null
                                              : capture,
                                          icon: const Icon(
                                              Icons.photo_camera_outlined),
                                          label: Text(photo == null
                                              ? 'Take shop photo'
                                              : 'Retake photo'))),
                                  if (photo != null)
                                    IconButton(
                                        tooltip: 'Remove photo',
                                        onPressed: saving || capturing
                                            ? null
                                            : () =>
                                                setState(() => photo = null),
                                        icon: const Icon(Icons.delete_outline))
                                ]),
                                const SizedBox(height: 20),
                                const Row(children: [
                                  Icon(Icons.offline_pin_outlined),
                                  SizedBox(width: 10),
                                  Expanded(
                                      child: Text(
                                          'Your visit is saved even without internet.'))
                                ]),
                                const SizedBox(height: 18),
                                FilledButton(
                                    onPressed:
                                        saving || capturing ? null : save,
                                    child:
                                        Text(saving ? 'Saving…' : 'Save visit'))
                              ])))))));
}
