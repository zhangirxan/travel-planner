import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/format.dart';
import 'trip.dart';
import 'trip_status.dart';
import 'trip_validators.dart';
import 'trips_model.dart';
import 'widgets/discard_dialog.dart';

// create and edit in one screen; pops with the saved Trip from the server
class TripFormScreen extends StatefulWidget {
  const TripFormScreen(this.trip, {super.key});

  final Trip trip; // a draft (no id) or an existing trip

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _budget = TextEditingController(
    text: widget.trip.budget.round().toString(),
  );
  late final _notes = TextEditingController(text: widget.trip.notes ?? '');
  late final _startText = TextEditingController(
    text: ymd(widget.trip.startDate),
  );
  late final _endText = TextEditingController(text: ymd(widget.trip.endDate));
  late DateTime _start = widget.trip.startDate;
  late DateTime _end = widget.trip.endDate;
  late TripStatus _status = widget.trip.status;
  late int? _rating = widget.trip.rating;
  bool _dirty = false;
  bool _saving = false;

  bool get _isNew => widget.trip.id == null;

  @override
  void dispose() {
    _budget.dispose();
    _notes.dispose();
    _startText.dispose();
    _endText.dispose();
    super.dispose();
  }

  void _changed() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _pickDate({required bool start}) async {
    final initial = start ? _start : _end;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null) return; // Cancel
    setState(() {
      _dirty = true;
      if (start) {
        _start = picked;
        _startText.text = ymd(picked);
      } else {
        _end = picked;
        _endText.text = ymd(picked);
      }
    });
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final notes = _notes.text.trim();
    final trip = widget.trip.copyWith(
      startDate: _start,
      endDate: _end,
      budget: double.parse(_budget.text.trim().replaceAll(' ', '')),
      status: _status,
      notes: notes.isEmpty ? null : notes,
      clearNotes: notes.isEmpty,
      rating: _rating,
      clearRating: _rating == null,
    );
    try {
      final saved = await context.read<TripsModel>().save(trip);
      if (!mounted) return;
      _dirty = false; // Save never asks
      Navigator.of(context).pop(saved);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      final text = switch (e) {
        NoConnectionException() => 'No connection, nothing was saved',
        ServerException(:final status) => 'Server error $status, try again',
        NotFoundException() => 'This trip was deleted on the server',
        _ => 'Could not save',
      };
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await confirmDiscard(context) && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _isNew ? 'New trip: ${widget.trip.cityName}' : 'Edit trip',
          ),
        ),
        body: Form(
          key: _form,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: _changed,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _startText,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'First day',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                onTap: () => _pickDate(start: true),
                validator: (_) => validateStartDate(_start),
              ),
              TextFormField(
                controller: _endText,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Last day',
                  suffixIcon: Icon(Icons.event),
                ),
                onTap: () => _pickDate(start: false),
                validator: (_) => validateEndDate(_start, _end),
              ),
              TextFormField(
                controller: _budget,
                decoration: const InputDecoration(
                  labelText: 'Budget',
                  suffixText: '₸',
                ),
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                validator: validateBudget,
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
              ),
              DropdownButtonFormField<TripStatus>(
                initialValue: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: [
                  for (final s in TripStatus.values)
                    DropdownMenuItem(value: s, child: Text(s.label)),
                ],
                onChanged: (s) => setState(() => _status = s ?? _status),
              ),
              DropdownButtonFormField<int?>(
                initialValue: _rating,
                decoration: const InputDecoration(labelText: 'Rating'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('No rating')),
                  for (var r = 1; r <= 5; r++)
                    DropdownMenuItem(value: r, child: Text('★' * r)),
                ],
                onChanged: (r) => setState(() => _rating = r),
              ),
              TextFormField(
                controller: _notes,
                decoration: const InputDecoration(labelText: 'Notes'),
                maxLines: 3,
                textInputAction: TextInputAction.done,
                validator: validateNotes,
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
              ),
              const SizedBox(height: 24),
              FilledButton(
                // null while saving: a double tap sends one request
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
