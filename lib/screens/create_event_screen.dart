import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/widgets/custom_text_field.dart';
import '../core/widgets/event_cover.dart';
import '../models/event.dart';
import '../state/dashboard_data_state.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key, this.eventId, this.event})
    : assert((eventId == null) == (event == null));

  final int? eventId;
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

  EventCoverType get _coverType =>
      widget.event?.coverType ?? EventCoverType.general;

  @override
  void dispose() {
    _titleController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _saveEvent() {
    if (!_formKey.currentState!.validate()) return;

    final event = Event(
      title: _titleController.text.trim(),
      date: _dateController.text.trim(),
      time: _timeController.text.trim(),
      location: _locationController.text.trim(),
      coverType: _coverType,
    );
    final data = context.read<DashboardDataState>();
    final id = widget.eventId;
    final saved = id == null
        ? data.createEvent(event)
        : data.updateEvent(id, event);
    if (!saved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не вдалося зберегти подію.')),
      );
      return;
    }
    if (id == null) {
      FirebaseAnalytics.instance.logEvent(
        name: 'event_created',
        parameters: {'event_title': event.title},
      );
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
                          child: EventCover(type: _coverType),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Скасувати'),
                          ),
                          FilledButton(
                            onPressed: _saveEvent,
                            child: const Text('Зберегти подію'),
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
