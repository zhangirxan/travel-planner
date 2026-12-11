import 'package:flutter/material.dart';

import '../trip_extras.dart';

// what to pack: tick, add, remove. the screen saves every change to the server
class ChecklistCard extends StatefulWidget {
  const ChecklistCard({
    super.key,
    required this.items,
    required this.onChanged,
  });

  final List<ChecklistItem> items;
  final ValueChanged<List<ChecklistItem>> onChanged;

  @override
  State<ChecklistCard> createState() => _ChecklistCardState();
}

class _ChecklistCardState extends State<ChecklistCard> {
  final _new = TextEditingController();

  @override
  void dispose() {
    _new.dispose();
    super.dispose();
  }

  void _add() {
    final text = _new.text.trim();
    if (text.isEmpty) return;
    _new.clear();
    widget.onChanged([...widget.items, ChecklistItem(text)]);
  }

  void _toggle(int i) => widget.onChanged([
    for (var j = 0; j < widget.items.length; j++)
      j == i ? widget.items[j].toggled() : widget.items[j],
  ]);

  void _remove(int i) => widget.onChanged([...widget.items]..removeAt(i));

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final done = items.where((i) => i.done).length;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            if (items.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: done / items.length,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text('$done of ${items.length} packed'),
                  ],
                ),
              ),
            for (var i = 0; i < items.length; i++)
              CheckboxListTile(
                value: items[i].done,
                onChanged: (_) => _toggle(i),
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  items[i].text,
                  style: items[i].done
                      ? const TextStyle(decoration: TextDecoration.lineThrough)
                      : null,
                ),
                secondary: IconButton(
                  tooltip: 'Remove',
                  icon: const Icon(Icons.close),
                  onPressed: () => _remove(i),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _new,
                      maxLength: 60,
                      decoration: const InputDecoration(
                        hintText: 'Add a thing to pack',
                        counterText: '',
                        border: InputBorder.none,
                      ),
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _add(),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Add',
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: _add,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
