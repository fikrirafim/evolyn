import 'package:evolyn/features/goals/domain/models/goal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/activity.dart';
import '../providers/activity_providers.dart';

// import 'package:evolyn/features/goals/domain/models/goal.dart';
import 'package:evolyn/features/goals/presentation/providers/goal_providers.dart';

class AddActivityPage extends ConsumerStatefulWidget {
  const AddActivityPage({super.key});

  @override
  ConsumerState<AddActivityPage> createState() => _AddActivityPageState();
}

class _AddActivityPageState extends ConsumerState<AddActivityPage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _categoryController = TextEditingController();
  final Set<String> _selectedGoalIds = {};
  final Map<String, TextEditingController> _goalContributionControllers = {};

  void _toggleGoal(String goalId, bool selected) {
    setState(() {
      if (selected) {
        _selectedGoalIds.add(goalId);
        _goalContributionControllers.putIfAbsent(
          goalId,
          () => TextEditingController(),
        );
      } else {
        _selectedGoalIds.remove(goalId);
        _goalContributionControllers.remove(goalId)?.dispose();
      }
    });
  }

  ActivityDifficulty _difficulty = ActivityDifficulty.easy;
  ActivityScheduleType _scheduleType = ActivityScheduleType.once;

  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());

  final Set<int> _selectedWeekdays = {};

  bool _isSaving = false;

  final List<Map<String, dynamic>> _weekdays = [
    {'day': 1, 'label': 'Sen'},
    {'day': 2, 'label': 'Sel'},
    {'day': 3, 'label': 'Rab'},
    {'day': 4, 'label': 'Kam'},
    {'day': 5, 'label': 'Jum'},
    {'day': 6, 'label': 'Sab'},
    {'day': 7, 'label': 'Min'},
  ];

  @override
  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();

    for (final controller in _goalContributionControllers.values) {
      controller.dispose();
    }

    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateUtils.dateOnly(DateTime.now()),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  Future<void> _saveActivity() async {
    final Map<String, int> goalContributions = {};

    for (final goalId in _selectedGoalIds) {
      final value = int.tryParse(
        _goalContributionControllers[goalId]?.text.trim() ?? '',
      );

      if (value == null || value <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kontribusi setiap Goal harus berupa angka positif.'),
          ),
        );
        return;
      }

      goalContributions[goalId] = value;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_scheduleType == ActivityScheduleType.weekly &&
        _selectedWeekdays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih minimal satu hari aktivitas.')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final activity = Activity(
        id: '',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _categoryController.text.trim(),
        difficulty: _difficulty,
        scheduleType: _scheduleType,
        scheduledDate: _scheduleType == ActivityScheduleType.once
            ? _selectedDate
            : null,
        weekdays: _scheduleType == ActivityScheduleType.weekly
            ? (_selectedWeekdays.toList()..sort())
            : [],
        startDate: _selectedDate,
        endDate: null,
        linkedGoalIds: _selectedGoalIds.toList(),
        goalContributions: goalContributions,
        isActive: true,
      );

      await ref.read(activityRepositoryProvider).createActivity(activity);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Activity berhasil ditambahkan!')),
      );

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menambahkan Activity: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  String _difficultyLabel(ActivityDifficulty difficulty) {
    switch (difficulty) {
      case ActivityDifficulty.easy:
        return 'Easy (10 EXP)';
      case ActivityDifficulty.medium:
        return 'Medium (20 EXP)';
      case ActivityDifficulty.hard:
        return 'Hard (30 EXP)';
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel =
        '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}';
    final goalsAsync = ref.watch(goalsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Add Activity')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Activity Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),

            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Activity Name',
                hintText: 'Contoh: Belajar Flutter',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama aktivitas wajib diisi.';
                }
                if (value.trim().length > 100) {
                  return 'Maksimal 100 karakter.';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Jelaskan aktivitasmu...',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _categoryController,
              decoration: const InputDecoration(
                labelText: 'Category',
                hintText: 'Contoh: Learning, Health, Career',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Kategori wajib diisi.';
                }
                return null;
              },
            ),

            const SizedBox(height: 24),

            const Text(
              'Difficulty',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            DropdownButtonFormField<ActivityDifficulty>(
              initialValue: _difficulty,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: ActivityDifficulty.values.map((difficulty) {
                return DropdownMenuItem(
                  value: difficulty,
                  child: Text(_difficultyLabel(difficulty)),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _difficulty = value;
                  });
                }
              },
            ),

            const SizedBox(height: 24),

            const Text(
              'Schedule',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            DropdownButtonFormField<ActivityScheduleType>(
              initialValue: _scheduleType,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(
                  value: ActivityScheduleType.once,
                  child: Text('Once'),
                ),
                DropdownMenuItem(
                  value: ActivityScheduleType.weekly,
                  child: Text('Weekly'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _scheduleType = value;
                    _selectedWeekdays.clear();
                  });
                }
              },
            ),

            const SizedBox(height: 20),

            if (_scheduleType == ActivityScheduleType.weekly) ...[
              const Text(
                'Select Activity Days',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),

              Wrap(
                spacing: 8,
                children: _weekdays.map((weekday) {
                  final day = weekday['day'] as int;
                  final label = weekday['label'] as String;

                  return FilterChip(
                    label: Text(label),
                    selected: _selectedWeekdays.contains(day),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedWeekdays.add(day);
                        } else {
                          _selectedWeekdays.remove(day);
                        }
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),
            ],
            const SizedBox(height: 24),

            const Text(
              'Linked Goals',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Pilih Goal yang ingin kamu tingkatkan melalui aktivitas ini.',
              style: TextStyle(color: Colors.white70),
            ),

            const SizedBox(height: 12),

            goalsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Text(
                'Gagal memuat Goal: $error',
                style: const TextStyle(color: Colors.redAccent),
              ),
              data: (goals) {
                final activeGoals = goals
                    .where((goal) => goal.status == GoalStatus.active)
                    .toList();

                if (activeGoals.isEmpty) {
                  return const Text(
                    'Belum ada Goal aktif. Kamu bisa menambahkan Goal terlebih dahulu.',
                    style: TextStyle(color: Colors.white70),
                  );
                }

                return Column(
                  children: activeGoals.map((goal) {
                    final isSelected = _selectedGoalIds.contains(goal.id);

                    return Card(
                      color: const Color(0xFF252A3B),
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              value: isSelected,
                              title: Text(
                                goal.title,
                                style: const TextStyle(color: Colors.white),
                              ),
                              subtitle: Text(
                                'Progress: ${goal.currentValue}/${goal.targetValue} '
                                '${goal.unit}',
                                style: const TextStyle(color: Colors.white70),
                              ),
                              onChanged: (value) {
                                _toggleGoal(goal.id, value ?? false);
                              },
                            ),

                            if (isSelected) ...[
                              const SizedBox(height: 8),

                              TextFormField(
                                controller:
                                    _goalContributionControllers[goal.id],
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: 'Contribution (${goal.unit})',
                                  hintText: 'Contoh: 2',
                                  border: const OutlineInputBorder(),
                                  helperText: 'Nilai yang ditambahkan setiap aktivitas selesai.',
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 20),
            const Text(
              'Start Date',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today),
              label: Text(dateLabel),
            ),

            const SizedBox(height: 32),

            ElevatedButton(
              onPressed: _isSaving ? null : _saveActivity,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFA68AF0),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isSaving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save Activity'),
            ),
          ],
        ),
      ),
    );
  }
}
