import 'package:flutter/material.dart';

void main() {
  runApp(const DailyCareApp());
}

class DailyCareApp extends StatelessWidget {
  const DailyCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DailyCare',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF16796F),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8F5),
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: Color(0xFFE2E6DC)),
          ),
        ),
      ),
      home: const ReminderHomePage(),
    );
  }
}

enum ReminderCategory {
  filter('Filter', Icons.air),
  service('Service', Icons.build_outlined),
  vehicle('Vehicle', Icons.directions_car_outlined),
  home('Home', Icons.home_repair_service_outlined),
  daily('Daily', Icons.today_outlined),
  health('Health', Icons.medical_services_outlined);

  const ReminderCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

enum ReminderPriority {
  normal('Normal'),
  important('Important'),
  critical('Critical');

  const ReminderPriority(this.label);

  final String label;
}

class CareReminder {
  CareReminder({
    required this.title,
    required this.detail,
    required this.category,
    required this.dueDate,
    required this.repeatEveryDays,
    required this.priority,
    this.lastDone,
  });

  final String title;
  final String detail;
  final ReminderCategory category;
  final int repeatEveryDays;
  final ReminderPriority priority;
  DateTime dueDate;
  DateTime? lastDone;

  int daysUntil(DateTime today) {
    final normalizedToday = DateUtils.dateOnly(today);
    final normalizedDue = DateUtils.dateOnly(dueDate);
    return normalizedDue.difference(normalizedToday).inDays;
  }

  void markDone(DateTime completedAt) {
    lastDone = completedAt;
    dueDate = DateUtils.dateOnly(
      completedAt,
    ).add(Duration(days: repeatEveryDays));
  }
}

class ReminderHomePage extends StatefulWidget {
  const ReminderHomePage({super.key});

  @override
  State<ReminderHomePage> createState() => _ReminderHomePageState();
}

class _ReminderHomePageState extends State<ReminderHomePage> {
  late final List<CareReminder> _reminders;
  ReminderCategory? _selectedCategory;

  @override
  void initState() {
    super.initState();
    final today = DateUtils.dateOnly(DateTime.now());
    _reminders = [
      CareReminder(
        title: 'AC filter cleaning',
        detail: 'Clean indoor unit mesh filters and check airflow.',
        category: ReminderCategory.filter,
        dueDate: today.add(const Duration(days: 3)),
        repeatEveryDays: 30,
        priority: ReminderPriority.important,
      ),
      CareReminder(
        title: 'Water purifier service',
        detail: 'Book RO service and inspect pre-filter condition.',
        category: ReminderCategory.service,
        dueDate: today.add(const Duration(days: 12)),
        repeatEveryDays: 120,
        priority: ReminderPriority.critical,
      ),
      CareReminder(
        title: 'Car service check',
        detail: 'Check engine oil, coolant, tyre pressure, and service date.',
        category: ReminderCategory.vehicle,
        dueDate: today.add(const Duration(days: 21)),
        repeatEveryDays: 180,
        priority: ReminderPriority.important,
      ),
      CareReminder(
        title: 'Kitchen chimney filter',
        detail: 'Wash baffle filters and wipe grease around the hood.',
        category: ReminderCategory.filter,
        dueDate: today.subtract(const Duration(days: 1)),
        repeatEveryDays: 15,
        priority: ReminderPriority.normal,
      ),
      CareReminder(
        title: 'Daily essentials check',
        detail: 'Milk, vegetables, drinking water, and battery backups.',
        category: ReminderCategory.daily,
        dueDate: today,
        repeatEveryDays: 1,
        priority: ReminderPriority.normal,
      ),
      CareReminder(
        title: 'Medicine refill',
        detail: 'Check regular medicines and refill before stock runs low.',
        category: ReminderCategory.health,
        dueDate: today.add(const Duration(days: 7)),
        repeatEveryDays: 30,
        priority: ReminderPriority.important,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final filtered = _filteredReminders(today);
    final overdue =
        _reminders.where((item) => item.daysUntil(today) < 0).length;
    final dueToday =
        _reminders.where((item) => item.daysUntil(today) == 0).length;
    final upcoming = _reminders.where((item) {
      final days = item.daysUntil(today);
      return days > 0 && days <= 14;
    }).length;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Header(),
                    const SizedBox(height: 20),
                    _StatusGrid(
                      overdue: overdue,
                      dueToday: dueToday,
                      upcoming: upcoming,
                    ),
                    const SizedBox(height: 18),
                    _CategoryFilter(
                      selected: _selectedCategory,
                      onChanged: (category) {
                        setState(() => _selectedCategory = category);
                      },
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Text(
                          'Reminders',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const Spacer(),
                        FilledButton.icon(
                          onPressed: _showAddReminderSheet,
                          icon: const Icon(Icons.add),
                          label: const Text('Add'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverList.separated(
                itemCount: filtered.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final reminder = filtered[index];
                  return ReminderCard(
                    reminder: reminder,
                    today: today,
                    onDone: () {
                      setState(() => reminder.markDone(DateTime.now()));
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<CareReminder> _filteredReminders(DateTime today) {
    final reminders = _reminders
        .where(
          (item) =>
              _selectedCategory == null || item.category == _selectedCategory,
        )
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return reminders;
  }

  void _showAddReminderSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return AddReminderSheet(
          onAdd: (reminder) {
            setState(() => _reminders.add(reminder));
            Navigator.of(context).pop();
          },
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DailyCare',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Service, filter, and daily usage reminders',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF64716C),
                    ),
              ),
            ],
          ),
        ),
        CircleAvatar(
          radius: 24,
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Icon(
            Icons.notifications_active_outlined,
            color: Theme.of(context).colorScheme.onPrimaryContainer,
          ),
        ),
      ],
    );
  }
}

class _StatusGrid extends StatelessWidget {
  const _StatusGrid({
    required this.overdue,
    required this.dueToday,
    required this.upcoming,
  });

  final int overdue;
  final int dueToday;
  final int upcoming;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 520;
        return GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isNarrow ? 1 : 3,
            mainAxisExtent: 92,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
          ),
          children: [
            _StatusTile(
              label: 'Overdue',
              value: overdue,
              icon: Icons.warning_amber_rounded,
              color: const Color(0xFFC44536),
            ),
            _StatusTile(
              label: 'Due today',
              value: dueToday,
              icon: Icons.event_available_outlined,
              color: const Color(0xFF16796F),
            ),
            _StatusTile(
              label: 'Next 14 days',
              value: upcoming,
              icon: Icons.upcoming_outlined,
              color: const Color(0xFF6E5BBD),
            ),
          ],
        );
      },
    );
  }
}

class _StatusTile extends StatelessWidget {
  const _StatusTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    value.toString(),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF64716C),
                        ),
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

class _CategoryFilter extends StatelessWidget {
  const _CategoryFilter({required this.selected, required this.onChanged});

  final ReminderCategory? selected;
  final ValueChanged<ReminderCategory?> onChanged;

  @override
  Widget build(BuildContext context) {
    final categories = [null, ...ReminderCategory.values];
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = selected == category;
          return ChoiceChip(
            selected: isSelected,
            onSelected: (_) => onChanged(category),
            avatar: category == null ? null : Icon(category.icon, size: 18),
            label: Text(category?.label ?? 'All'),
          );
        },
      ),
    );
  }
}

class ReminderCard extends StatelessWidget {
  const ReminderCard({
    super.key,
    required this.reminder,
    required this.today,
    required this.onDone,
  });

  final CareReminder reminder;
  final DateTime today;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final days = reminder.daysUntil(today);
    final urgencyColor = switch (days) {
      < 0 => const Color(0xFFC44536),
      0 => const Color(0xFF16796F),
      <= 7 => const Color(0xFFB47400),
      _ => const Color(0xFF64716C),
    };
    final dueText = switch (days) {
      < 0 => '${days.abs()} day${days.abs() == 1 ? '' : 's'} overdue',
      0 => 'Due today',
      1 => 'Due tomorrow',
      _ => 'Due in $days days',
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 42,
                  width: 42,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    reminder.category.icon,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reminder.title,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        reminder.detail,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: const Color(0xFF64716C),
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _InfoPill(
                  icon: Icons.schedule,
                  label: dueText,
                  color: urgencyColor,
                ),
                _InfoPill(
                  icon: Icons.repeat,
                  label: 'Every ${reminder.repeatEveryDays} days',
                  color: const Color(0xFF64716C),
                ),
                _InfoPill(
                  icon: Icons.flag_outlined,
                  label: reminder.priority.label,
                  color: priorityColor(reminder.priority),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onDone,
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Mark done'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class AddReminderSheet extends StatefulWidget {
  const AddReminderSheet({super.key, required this.onAdd});

  final ValueChanged<CareReminder> onAdd;

  @override
  State<AddReminderSheet> createState() => _AddReminderSheetState();
}

class _AddReminderSheetState extends State<AddReminderSheet> {
  final _titleController = TextEditingController();
  final _detailController = TextEditingController();
  ReminderCategory _category = ReminderCategory.service;
  ReminderPriority _priority = ReminderPriority.normal;
  int _repeatDays = 30;
  int _dueInDays = 7;

  @override
  void dispose() {
    _titleController.dispose();
    _detailController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _titleController.addListener(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          18,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add reminder',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'Example: Bike service',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _detailController,
                minLines: 2,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Details',
                  hintText: 'What should be checked?',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ReminderCategory>(
                value: _category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: ReminderCategory.values
                    .map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(category.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _category = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ReminderPriority>(
                value: _priority,
                decoration: const InputDecoration(
                  labelText: 'Priority',
                  border: OutlineInputBorder(),
                ),
                items: ReminderPriority.values
                    .map(
                      (priority) => DropdownMenuItem(
                        value: priority,
                        child: Text(priority.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _priority = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              _NumberStepper(
                label: 'Due in',
                value: _dueInDays,
                suffix: 'days',
                min: 0,
                max: 365,
                onChanged: (value) => setState(() => _dueInDays = value),
              ),
              const SizedBox(height: 10),
              _NumberStepper(
                label: 'Repeat every',
                value: _repeatDays,
                suffix: 'days',
                min: 1,
                max: 730,
                onChanged: (value) => setState(() => _repeatDays = value),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _canSubmit ? _submit : null,
                  icon: const Icon(Icons.add_alert_outlined),
                  label: const Text('Create reminder'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool get _canSubmit => _titleController.text.trim().isNotEmpty;

  void _submit() {
    final now = DateTime.now();
    widget.onAdd(
      CareReminder(
        title: _titleController.text.trim(),
        detail: _detailController.text.trim().isEmpty
            ? 'No extra details added.'
            : _detailController.text.trim(),
        category: _category,
        dueDate: DateUtils.dateOnly(now).add(Duration(days: _dueInDays)),
        repeatEveryDays: _repeatDays,
        priority: _priority,
      ),
    );
  }
}

class _NumberStepper extends StatelessWidget {
  const _NumberStepper({
    required this.label,
    required this.value,
    required this.suffix,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final String suffix;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        IconButton.filledTonal(
          tooltip: 'Decrease',
          onPressed: value <= min ? null : () => onChanged(value - 1),
          icon: const Icon(Icons.remove),
        ),
        SizedBox(
          width: 96,
          child: Text(
            '$value $suffix',
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        IconButton.filledTonal(
          tooltip: 'Increase',
          onPressed: value >= max ? null : () => onChanged(value + 1),
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

Color priorityColor(ReminderPriority priority) {
  return switch (priority) {
    ReminderPriority.normal => const Color(0xFF64716C),
    ReminderPriority.important => const Color(0xFFB47400),
    ReminderPriority.critical => const Color(0xFFC44536),
  };
}
