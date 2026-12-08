import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_analytics.dart';
import '../core/widgets/custom_text_field.dart';
import '../core/widgets/event_cover.dart';
import '../models/event.dart';
import '../models/image_upload.dart';
import '../state/dashboard_data_state.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key, this.eventId, this.event})
    : assert((eventId == null) == (event == null));

  final String? eventId;
  final Event? event;

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _titleController = TextEditingController(
    text: widget.event?.title,
  );
  late final _dateController = TextEditingController(text: widget.event?.date);
  late final _timeController = TextEditingController(text: widget.event?.time);
  late final _locationController = TextEditingController(
    text: widget.event?.location,
  );
  late final _descriptionController = TextEditingController(
    text: widget.event?.description,
  );
  ImageUpload? _cover;
  bool _picking = false;
  String? _fileError;
  String? _saveError;

  EventCoverType get _coverType =>
      widget.event?.coverType ?? EventCoverType.general;

  @override
  void dispose() {
    _titleController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickCover() async {
    setState(() {
      _picking = true;
      _fileError = null;
    });
    try {
      final file = await ImageUpload.pick();
      if (mounted && file != null) setState(() => _cover = file);
    } on FormatException catch (error) {
      if (mounted) setState(() => _fileError = error.message);
    } catch (_) {
      if (mounted) setState(() => _fileError = 'Не вдалося відкрити файл.');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _saveEvent() async {
    final data = context.read<DashboardDataState>();
    if (data.isSaving || _picking || !_formKey.currentState!.validate()) return;
    setState(() => _saveError = null);

    final event = Event(
      title: _titleController.text.trim(),
      date: _dateController.text.trim(),
      time: _timeController.text.trim(),
      location: _locationController.text.trim(),
      description: _descriptionController.text.trim(),
      coverType: _coverType,
    );
    final id = widget.eventId;
    final saved = id == null
        ? await data.createEvent(event, _cover)
        : await data.updateEvent(id, event, _cover);
    if (!mounted) return;
    if (!saved) {
      setState(
        () => _saveError = data.writeError ?? 'Не вдалося зберегти подію.',
      );
      return;
    }
    if (id == null) {
      appAnalytics?.logEvent(name: 'event_created');
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          id == null ? 'Подію успішно створено!' : 'Подію оновлено.',
        ),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.of(context).pop();
  }

  String? _validateDate(String? value) {
    final date = value?.trim() ?? '';
    if (date.isEmpty) return 'Вкажіть дату';
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date)) {
      return 'Формат: РРРР-ММ-ДД';
    }
    final parsed = DateTime.tryParse(date);
    if (parsed == null || !parsed.toIso8601String().startsWith('${date}T')) {
      return 'Вкажіть коректну дату';
    }
    return null;
  }

  String? _validateTime(String? value) {
    final time = value?.trim() ?? '';
    if (time.isEmpty) return 'Вкажіть час';
    if (!RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(time)) {
      return 'Вкажіть час у форматі ГГ:ХХ (00:00–23:59)';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.event != null;
    final cover = _cover;
    final saving = context.select((DashboardDataState data) => data.isSaving);
    final errorStyle = TextStyle(color: Theme.of(context).colorScheme.error);
    final dateField = CustomTextField(
      label: 'Дата (РРРР-ММ-ДД)',
      controller: _dateController,
      validator: _validateDate,
    );
    final timeField = CustomTextField(
      label: 'Час (ГГ:ХХ)',
      controller: _timeController,
      validator: _validateTime,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Редагувати подію' : 'Створити нову подію'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CustomTextField(
                        label: 'Назва події',
                        controller: _titleController,
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Введіть назву події'
                            : value.trim().length > 160
                            ? 'Щонайбільше 160 символів'
                            : null,
                      ),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          if (constraints.maxWidth < 460) {
                            return Column(children: [dateField, timeField]);
                          }
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: dateField),
                              const SizedBox(width: 16),
                              Expanded(child: timeField),
                            ],
                          );
                        },
                      ),
                      CustomTextField(
                        label: 'Локація (адреса або посилання)',
                        controller: _locationController,
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Вкажіть локацію проведення'
                            : value.trim().length > 300
                            ? 'Щонайбільше 300 символів'
                            : null,
                      ),
                      TextFormField(
                        controller: _descriptionController,
                        minLines: 2,
                        maxLines: 5,
                        decoration: const InputDecoration(
                          labelText: 'Опис події',
                        ),
                        validator: (value) => (value?.trim().length ?? 0) > 4000
                            ? 'Щонайбільше 4000 символів'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Обкладинка події',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          height: 144,
                          child: cover != null
                              ? Image.memory(cover.bytes, fit: BoxFit.cover)
                              : EventCover(
                                  type: _coverType,
                                  path: widget.event?.coverPath,
                                ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          onPressed: saving || _picking ? null : _pickCover,
                          icon: const Icon(Icons.image_outlined),
                          label: const Text('Вибрати обкладинку'),
                        ),
                      ),
                      Text(_cover?.name ?? 'JPG або PNG, до 5 МіБ'),
                      if (_fileError case final error?)
                        Text(error, style: errorStyle),
                      if (saving || _picking) const LinearProgressIndicator(),
                      if (_saveError case final error?)
                        Text(error, style: errorStyle),
                      const SizedBox(height: 24),
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          TextButton(
                            onPressed: saving
                                ? null
                                : () => Navigator.of(context).pop(),
                            child: const Text('Скасувати'),
                          ),
                          FilledButton(
                            onPressed: saving || _picking ? null : _saveEvent,
                            child: Text(
                              saving
                                  ? (_cover == null
                                        ? 'Збереження…'
                                        : 'Завантаження обкладинки…')
                                  : 'Зберегти подію',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
