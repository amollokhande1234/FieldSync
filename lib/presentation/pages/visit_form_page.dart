import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/visit.dart';
import '../cubit/visits_cubit.dart';

const _ink = Color(0xff171717);
const _grey = Color(0xff777777);
const _canvas = Color(0xfff5f5f5);
const _line = Color(0xffe3e3e3);

class VisitFormPage extends StatefulWidget {
  const VisitFormPage({super.key});
  @override
  State<VisitFormPage> createState() => _VisitFormPageState();
}

class _VisitFormPageState extends State<VisitFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _shopController = TextEditingController();
  final _noteController = TextEditingController();
  final _imagePicker = ImagePicker();
  String? _photoPath;
  bool _pickingPhoto = false;
  VisitOutcome _outcome = VisitOutcome.sale;
  String _outcomeLabel(VisitOutcome outcome) => switch (outcome) {
    VisitOutcome.sale => 'Sale',
    VisitOutcome.followUp => 'Follow up',
    VisitOutcome.noInterest => 'No interest',
    VisitOutcome.closed => 'Closed',
  };
  @override
  void dispose() {
    _shopController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _canvas,
    appBar: AppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      title: const Text(
        'Log a visit',
        style: TextStyle(color: _ink, fontWeight: FontWeight.w700),
      ),
      leading: IconButton(
        tooltip: 'Back',
        icon: const Icon(Icons.arrow_back_ios, color: _ink),
        onPressed: () => Navigator.of(context).maybePop(),
      ),
    ),
    body: SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 26, 20, 28),
          children: [
            Text(
              'Visit details',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(color: _ink, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            const Text(
              'Add the shop and a short summary of your visit.',
              style: TextStyle(color: _grey, fontSize: 13),
            ),
            const SizedBox(height: 26),
            const _FieldLabel('Shop name'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _shopController,
              maxLength: 80,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: _decoration(
                hint: 'Enter shop name',
                icon: Icons.store_outlined,
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Shop name is required.'
                  : null,
            ),
            const SizedBox(height: 16),
            const _FieldLabel('Outcome'),
            const SizedBox(height: 9),
            Wrap(
              spacing: 9,
              runSpacing: 9,
              children: VisitOutcome.values.map((outcome) {
                final selected = _outcome == outcome;
                return ChoiceChip(
                  label: Text(_outcomeLabel(outcome)),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _outcome = outcome),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : _ink,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  backgroundColor: Colors.white,
                  selectedColor: _ink,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                    side: BorderSide(color: selected ? _ink : _line),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 9,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            const _FieldLabel('Shop front photo'),
            const SizedBox(height: 8),
            _photoSelector(),
            const SizedBox(height: 20),
            const _FieldLabel('Note'),
            const SizedBox(height: 8),
            TextField(
              controller: _noteController,
              minLines: 4,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: _decoration(
                hint: 'Add a note (optional)',
                icon: Icons.notes_outlined,
              ).copyWith(alignLabelWithHint: true),
            ),
          ],
        ),
      ),
    ),
    bottomNavigationBar: SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: _line)),
        ),
        child: BlocBuilder<VisitsCubit, VisitsState>(
          builder: (context, state) => SizedBox(
            height: 54,
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: state.saving ? null : _save,
              icon: state.saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.add_rounded),
              label: Text(state.saving ? 'Saving visit…' : 'Save visit'),
              style: FilledButton.styleFrom(
                backgroundColor: _ink,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _photoSelector() => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: _line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_photoPath != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Image.file(
              File(_photoPath!),
              width: double.infinity,
              height: 190,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => Container(
                height: 110,
                color: _canvas,
                alignment: Alignment.center,
                child: const Text(
                  'Photo could not be previewed',
                  style: TextStyle(color: _grey),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => setState(() => _photoPath = null),
              icon: const Icon(Icons.delete_outline, size: 18),
              label: const Text('Remove photo'),
            ),
          ),
        ] else
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Icon(Icons.photo_camera_outlined, color: _grey),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Add a photo of the shop front',
                    style: TextStyle(color: _grey, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        if (_pickingPhoto) const LinearProgressIndicator(color: _ink),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickingPhoto
                    ? null
                    : () => _pickPhoto(ImageSource.camera),
                icon: const Icon(Icons.camera_alt_outlined, size: 18),
                label: const Text('Take photo'),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickingPhoto
                    ? null
                    : () => _pickPhoto(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined, size: 18),
                label: const Text('Gallery'),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Future<void> _pickPhoto(ImageSource source) async {
    setState(() => _pickingPhoto = true);
    try {
      final image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1800,
      );
      if (mounted && image != null) setState(() => _photoPath = image.path);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not select photo: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _pickingPhoto = false);
    }
  }

  InputDecoration _decoration({required String hint, required IconData icon}) =>
      InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: _grey, fontSize: 13),
        prefixIcon: Icon(icon, size: 19, color: _grey),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: _line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: _ink, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: _ink),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: _ink, width: 1.4),
        ),
      );

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final cubit = context.read<VisitsCubit>();
    await cubit.save(
      _shopController.text,
      _outcome,
      _noteController.text,
      photoPath: _photoPath,
    );
    if (!mounted) return;
    if (cubit.state.error == null) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(cubit.state.error!)));
    }
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Text(
    label,
    style: const TextStyle(
      color: _ink,
      fontWeight: FontWeight.w600,
      fontSize: 13,
    ),
  );
}
