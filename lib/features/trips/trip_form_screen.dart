import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/format.dart';
import 'trip.dart';
import 'trip_status.dart';
import 'trip_validators.dart';
import 'trips_model.dart';
import '../../core/widgets/save_button.dart';
import 'widgets/budget_field.dart';
import 'widgets/date_field.dart';
import 'widgets/notes_field.dart';
import 'widgets/discard_dialog.dart';
import 'widgets/rating_field.dart';
import 'widgets/status_field.dart';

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
    text: niceDate(widget.trip.startDate),
  );
  late final _endText = TextEditingController(
    text: niceDate(widget.trip.endDate),
  );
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
        _startText.text = niceDate(picked);
      } else {
        _end = picked;
        _endText.text = niceDate(picked);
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
      rating: _status == TripStatus.done ? _rating : null,
      clearRating: _status != TripStatus.done || _rating == null,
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
              DateField(
                controller: _startText,
                label: 'First day',
                icon: Icons.calendar_today,
                onTap: () => _pickDate(start: true),
                validator: () => validateStartDate(_start),
              ),
              // checks against the start date, the message shows under this field
              DateField(
                controller: _endText,
                label: 'Last day',
                icon: Icons.event,
                onTap: () => _pickDate(start: false),
                validator: () => validateEndDate(_start, _end),
              ),
              BudgetField(controller: _budget),
              StatusField(
                value: _status,
                onChanged: (s) => setState(() => _status = s),
              ),
              // a rating only makes sense after the trip
              if (_status == TripStatus.done)
                RatingField(
                  value: _rating,
                  onChanged: (r) => setState(() => _rating = r),
                ),
              NotesField(controller: _notes),
              const SizedBox(height: 24),
              SaveButton(busy: _saving, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
