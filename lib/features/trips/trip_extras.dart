// the parts of a trip that live inside it on MockAPI, as JSON arrays:
// "checklist": [{"text": "Passport", "done": true}]
// "expenses": [{"title": "Hotel", "amount": 120000, "category": "stay"}]

class ChecklistItem {
  const ChecklistItem(this.text, {this.done = false});

  final String text;
  final bool done;

  ChecklistItem toggled() => ChecklistItem(text, done: !done);

  factory ChecklistItem.fromJson(Map<String, dynamic> json) => ChecklistItem(
    json['text'] as String,
    done: json['done'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {'text': text, 'done': done};
}

enum ExpenseCategory {
  stay('Stay'),
  food('Food'),
  transport('Transport'),
  fun('Fun'),
  other('Other');

  const ExpenseCategory(this.label);

  final String label;

  static ExpenseCategory fromName(String? name) =>
      values.where((c) => c.name == name).firstOrNull ?? other;
}

class Expense {
  const Expense(
    this.title,
    this.amount, {
    this.category = ExpenseCategory.other,
  });

  final String title;
  final double amount; // tenge
  final ExpenseCategory category;

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
    json['title'] as String,
    (json['amount'] as num).toDouble(),
    category: ExpenseCategory.fromName(json['category'] as String?),
  );

  Map<String, dynamic> toJson() => {
    'title': title,
    'amount': amount,
    'category': category.name,
  };
}

// a list from JSON that may be missing (trips saved before 1.3.0)
List<T> listFrom<T>(Object? json, T Function(Map<String, dynamic>) read) => [
  if (json is List)
    for (final e in json) read(e as Map<String, dynamic>),
];
