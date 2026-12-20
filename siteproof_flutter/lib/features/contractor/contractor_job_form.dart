// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'contractor_repository.dart';
import 'contractor_site_location.dart';
import 'contractor_state.dart';
import 'contractor_ui.dart';

class ContractorJobForm extends ConsumerStatefulWidget {
  const ContractorJobForm({super.key});

  @override
  ConsumerState<ContractorJobForm> createState() => _ContractorJobFormState();
}

class _ContractorJobFormState extends ConsumerState<ContractorJobForm> {
  final _form = GlobalKey<FormState>();
  final _site = GlobalKey<FormFieldState<SiteLocation>>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _latitude = TextEditingController();
  final _longitude = TextEditingController();
  final _radius = TextEditingController(text: '100');
  final _items = [TextEditingController()];
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final controller in [
      _name,
      _description,
      _latitude,
      _longitude,
      _radius,
      ..._items,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _required(String? value, String message, {int? maxLength}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return message;
    if (maxLength != null && text.runes.length > maxLength) {
      return 'Use at most $maxLength characters.';
    }
    return null;
  }

  String? _coordinate(String? value, int limit) {
    final number = double.tryParse(value?.trim() ?? '');
    return number == null || !number.isFinite || number.abs() > limit
        ? 'Enter a number from -$limit to $limit.'
        : null;
  }

  String? _validateRadius(String? value) {
    final number = double.tryParse(value?.trim() ?? '');
    return number == null || !number.isFinite || number <= 0
        ? 'Enter a radius greater than 0.'
        : null;
  }

  void _removeItem(TextEditingController controller) {
    setState(() => _items.remove(controller));
    WidgetsBinding.instance.addPostFrameCallback((_) => controller.dispose());
  }

  Future<void> _submit() async {
    final form = _form.currentState;
    if (_saving || form == null) return;
    FocusScope.of(context).unfocus();
    final firstInvalid = form.validateGranularly().firstOrNull;
    if (firstInvalid != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (firstInvalid.mounted) {
          Scrollable.ensureVisible(firstInvalid.context, alignment: .15);
        }
      });
      return;
    }
    final state = ref.read(contractorJobsProvider.notifier);
    final isDemo = ref.read(contractorRepositoryProvider).isDemo;
    final site = isDemo
        ? SiteLocation.fromCoordinates(_latitude.text, _longitude.text)
        : _site.currentState?.value;
    if (site == null) {
      setState(() => _error = 'Choose the site location.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final job = await state.create(
        JobDraft(
          title: _name.text.trim(),
          description: _description.text.trim(),
          latitude: site.latitude,
          longitude: site.longitude,
          radiusMetres: double.parse(_radius.text.trim()),
          checklistTitles: _items.map((item) => item.text.trim()),
        ),
      );
      if (!mounted) return;
      setState(() => _saving = false);
      Navigator.of(context).pop(job.id);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error is ContractorFailure
            ? error.message
            : 'Could not create the job. Try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDemo = ref.watch(contractorRepositoryProvider).isDemo;
    return PopScope(
      canPop: !_saving,
      child: Form(
        key: _form,
        child: ContractorPage(
          title: 'Create job',
          children: [
            if (isDemo) ...[
              const DemoNotice(),
              const SizedBox(height: 14),
            ],
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Heading('Job and site'),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _name,
                    enabled: !_saving,
                    decoration: const InputDecoration(labelText: 'Job name'),
                    textCapitalization: TextCapitalization.sentences,
                    validator: (value) => _required(
                      value,
                      'Enter a job name.',
                      maxLength: isDemo ? null : 100,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _description,
                    enabled: !_saving,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Site description',
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    validator: (value) => _required(
                      value,
                      'Describe the site.',
                      maxLength: isDemo ? null : 500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (!isDemo)
                    ContractorSiteLocationField(
                      fieldKey: _site,
                      enabled: !_saving,
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final latitude = _numberField(
                          controller: _latitude,
                          label: 'Latitude',
                          validator: (value) => _coordinate(value, 90),
                          signed: true,
                        );
                        final longitude = _numberField(
                          controller: _longitude,
                          label: 'Longitude',
                          validator: (value) => _coordinate(value, 180),
                          signed: true,
                        );
                        return constraints.maxWidth < 430
                            ? Column(
                                children: [
                                  latitude,
                                  const SizedBox(height: 12),
                                  longitude,
                                ],
                              )
                            : Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: latitude),
                                  const SizedBox(width: 12),
                                  Expanded(child: longitude),
                                ],
                              );
                      },
                    ),
                  const SizedBox(height: 12),
                  _numberField(
                    controller: _radius,
                    label: 'Verification radius (metres)',
                    decimal: isDemo,
                    validator: isDemo
                        ? _validateRadius
                        : (value) {
                            final radius = int.tryParse(
                              value?.trim() ?? '',
                              radix: 10,
                            );
                            return radius == null || radius < 25 || radius > 500
                                ? 'Enter a whole number from 25 to 500.'
                                : null;
                          },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Heading('Checklist'),
                  const SizedBox(height: 5),
                  MutedText(
                    isDemo
                        ? 'Add at least one task for workers to document.'
                        : 'Add 1 to 20 tasks. The checklist is fixed after creation.',
                  ),
                  const SizedBox(height: 14),
                  for (final (index, item) in _items.indexed)
                    Padding(
                      key: ObjectKey(item),
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: item,
                              enabled: !_saving,
                              textCapitalization: TextCapitalization.sentences,
                              decoration: InputDecoration(
                                labelText: 'Task ${index + 1}',
                              ),
                              validator: (value) => _required(
                                value,
                                'Enter a task name.',
                                maxLength: isDemo ? null : 100,
                              ),
                            ),
                          ),
                          if (_items.length > 1)
                            IconButton(
                              tooltip: 'Remove task ${index + 1}',
                              onPressed: _saving
                                  ? null
                                  : () => _removeItem(item),
                              icon: const Icon(Icons.delete_outline),
                            ),
                        ],
                      ),
                    ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      onPressed: _saving || (!isDemo && _items.length >= 20)
                          ? null
                          : () => setState(
                              () => _items.add(TextEditingController()),
                            ),
                      icon: const Icon(Icons.add),
                      label: const Text('Add task'),
                    ),
                  ),
                ],
              ),
            ),
            if (_error case final message?) ...[
              const SizedBox(height: 14),
              FormFeedback(message),
            ],
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: _saving ? null : _submit,
                child: SubmitLabel(label: 'Create job', saving: _saving),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _numberField({
    required TextEditingController controller,
    required String label,
    required FormFieldValidator<String> validator,
    bool signed = false,
    bool decimal = true,
  }) => TextFormField(
    controller: controller,
    enabled: !_saving,
    keyboardType: TextInputType.numberWithOptions(
      decimal: decimal,
      signed: signed,
    ),
    decoration: InputDecoration(labelText: label),
    validator: validator,
  );
}
