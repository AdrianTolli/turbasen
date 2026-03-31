import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../models/challenge_model.dart';
import '../../providers/destination_provider.dart';
import '../../services/firestore_service.dart';

class AdminChallengeFormScreen extends ConsumerStatefulWidget {
  final Challenge? challenge;

  const AdminChallengeFormScreen({super.key, this.challenge});

  @override
  ConsumerState<AdminChallengeFormScreen> createState() =>
      _AdminChallengeFormScreenState();
}

class _AdminChallengeFormScreenState
    extends ConsumerState<AdminChallengeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _countController;
  late final TextEditingController _windowDaysController;
  late ChallengeType _type;
  String? _selectedDestinationId;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isLoading = false;

  bool get _isEditing => widget.challenge != null;
  final _dateFormat = DateFormat('dd.MM.yyyy');

  @override
  void initState() {
    super.initState();
    final c = widget.challenge;
    _nameController = TextEditingController(text: c?.name ?? '');
    _descriptionController = TextEditingController(text: c?.description ?? '');
    _countController = TextEditingController(
        text: c?.requiredCount?.toString() ?? '');
    _windowDaysController = TextEditingController(
        text: c?.windowDays?.toString() ?? '');
    _type = c?.type ?? ChallengeType.countBased;
    _selectedDestinationId = c?.destinationId;
    _startDate = c?.startDate;
    _endDate = c?.endDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _countController.dispose();
    _windowDaysController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart
        ? (_startDate ?? DateTime.now())
        : (_endDate ?? _startDate ?? DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Velg start- og sluttdato')),
      );
      return;
    }

    if (_endDate!.isBefore(_startDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sluttdato m\u00e5 v\u00e6re etter startdato')),
      );
      return;
    }

    if (_type == ChallengeType.destinationSpecific &&
        _selectedDestinationId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Velg en destinasjon')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final challenge = Challenge(
        id: widget.challenge?.id ?? '',
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        type: _type,
        requiredCount: _type == ChallengeType.countBased
            ? int.parse(_countController.text.trim())
            : null,
        windowDays: _type == ChallengeType.countBased
            ? int.parse(_windowDaysController.text.trim())
            : null,
        destinationId: _type == ChallengeType.destinationSpecific
            ? _selectedDestinationId
            : null,
        startDate: _startDate!,
        endDate: _endDate!,
      );

      final firestoreService = FirestoreService();
      if (_isEditing) {
        await firestoreService.updateChallenge(challenge);
      } else {
        await firestoreService.createChallenge(challenge);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                _isEditing ? 'Utfordring oppdatert' : 'Utfordring opprettet'),
            backgroundColor: Colors.green,
          ),
        );
        context.go('/admin');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Feil: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final destinationsAsync = ref.watch(destinationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Rediger utfordring' : 'Legg til utfordring'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/admin'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _isLoading ? null : _save,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Navn',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'P\u00e5krevd' : null,
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Beskrivelse',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'P\u00e5krevd' : null,
                    ),
                    const SizedBox(height: 16),

                    DropdownButtonFormField<ChallengeType>(
                      initialValue: _type,
                      decoration: const InputDecoration(
                        labelText: 'Type',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: ChallengeType.countBased,
                          child: Text('Antallbasert'),
                        ),
                        DropdownMenuItem(
                          value: ChallengeType.destinationSpecific,
                          child: Text('Destinasjonsspesifikk'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => _type = value);
                      },
                    ),
                    const SizedBox(height: 16),

                    if (_type == ChallengeType.countBased) ...[
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _countController,
                              decoration: const InputDecoration(
                                labelText: 'P\u00e5krevde innsjekkinger',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'P\u00e5krevd';
                                }
                                final n = int.tryParse(v.trim());
                                if (n == null || n < 1) return 'Min 1';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _windowDaysController,
                              decoration: const InputDecoration(
                                labelText: 'Innen X dager',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'P\u00e5krevd';
                                }
                                final n = int.tryParse(v.trim());
                                if (n == null || n < 1) return 'Min 1';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],

                    if (_type == ChallengeType.destinationSpecific) ...[
                      destinationsAsync.when(
                        loading: () => const LinearProgressIndicator(),
                        error: (e, _) => Text('Feil ved lasting av destinasjoner: $e'),
                        data: (destinations) {
                          return DropdownButtonFormField<String>(
                            initialValue: _selectedDestinationId,
                            decoration: const InputDecoration(
                              labelText: 'Destinasjon',
                              border: OutlineInputBorder(),
                            ),
                            items: destinations
                                .map((d) => DropdownMenuItem(
                                      value: d.id,
                                      child: Text(d.name),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              setState(
                                  () => _selectedDestinationId = value);
                            },
                            validator: (v) =>
                                v == null ? 'Velg en destinasjon' : null,
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                    ],

                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _pickDate(isStart: true),
                            child: AbsorbPointer(
                              child: TextFormField(
                                decoration: InputDecoration(
                                  labelText: 'Startdato',
                                  border: const OutlineInputBorder(),
                                  suffixIcon:
                                      const Icon(Icons.calendar_today),
                                  hintText: _startDate != null
                                      ? _dateFormat.format(_startDate!)
                                      : 'Select',
                                ),
                                controller: TextEditingController(
                                  text: _startDate != null
                                      ? _dateFormat.format(_startDate!)
                                      : '',
                                ),
                                validator: (_) => _startDate == null
                                    ? 'P\u00e5krevd'
                                    : null,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _pickDate(isStart: false),
                            child: AbsorbPointer(
                              child: TextFormField(
                                decoration: InputDecoration(
                                  labelText: 'Sluttdato',
                                  border: const OutlineInputBorder(),
                                  suffixIcon:
                                      const Icon(Icons.calendar_today),
                                  hintText: _endDate != null
                                      ? _dateFormat.format(_endDate!)
                                      : 'Select',
                                ),
                                controller: TextEditingController(
                                  text: _endDate != null
                                      ? _dateFormat.format(_endDate!)
                                      : '',
                                ),
                                validator: (_) => _endDate == null
                                    ? 'P\u00e5krevd'
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    ElevatedButton(
                      onPressed: _isLoading ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(_isEditing ? 'Oppdater' : 'Opprett'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
