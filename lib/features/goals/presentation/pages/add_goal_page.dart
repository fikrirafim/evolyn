import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/goal.dart';
import '../providers/goal_providers.dart';

class AddGoalPage extends ConsumerStatefulWidget {
  const AddGoalPage({super.key});

  @override
  ConsumerState<AddGoalPage> createState() => _AddGoalPageState();
}

class _AddGoalPageState extends ConsumerState<AddGoalPage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _categoryController = TextEditingController();
  final _targetController = TextEditingController();
  final _unitController = TextEditingController();

  DateTime _startDate = DateTime.now();
  DateTime? _deadline;
  int _milestoneCount = 4;
  bool _isSaving = false;

  static const Color _background = Color(0xFF171927);
  static const Color _surface = Color(0xFF252A3B);
  static const Color _primary = Color(0xFFA68AF0);

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    _targetController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  Future<void> _selectDate({required bool isDeadline}) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: isDeadline
          ? (_deadline ?? _startDate)
          : _startDate,
      firstDate: isDeadline ? _startDate : DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: _primary,
              surface: _surface,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selected == null || !mounted) return;

    setState(() {
      if (isDeadline) {
        _deadline = selected;
      } else {
        _startDate = selected;

        if (_deadline != null &&
            _deadline!.isBefore(_startDate)) {
          _deadline = null;
        }
      }
    });
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Future<void> _saveGoal() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final goal = Goal(
        id: '',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _categoryController.text.trim(),
        targetValue: int.parse(_targetController.text.trim()),
        unit: _unitController.text.trim(),
        startDate: _startDate,
        deadline: _deadline,
        milestoneCount: _milestoneCount,
      );

      await ref.read(goalRepositoryProvider).createGoal(goal);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Goal created successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to create Goal: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          validator: validator,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white30),
            filled: true,
            fillColor: _surface,
            contentPadding: const EdgeInsets.all(16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            errorStyle: const TextStyle(color: Colors.redAccent),
          ),
        ),
      ],
    );
  }

  Widget _buildDateTile({
    required String label,
    required String value,
    required VoidCallback onTap,
    bool optional = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_month,
                  color: _primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    value,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const Icon(
                  Icons.edit_calendar,
                  color: Colors.white54,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: const Text('Create Goal'),
        backgroundColor: _surface,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Define Your Goal',
              style: TextStyle(
                color: Colors.white,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Set a target and track your progress over time.',
              style: TextStyle(color: Colors.white54),
            ),
            const SizedBox(height: 28),

            _buildTextField(
              label: 'Goal Title',
              controller: _titleController,
              hint: 'e.g. Learn Flutter',
              validator: (value) =>
                  value == null || value.trim().isEmpty
                      ? 'Goal title is required.'
                      : null,
            ),
            const SizedBox(height: 20),

            _buildTextField(
              label: 'Description',
              controller: _descriptionController,
              hint: 'Describe what you want to achieve',
              maxLines: 3,
            ),
            const SizedBox(height: 20),

            _buildTextField(
              label: 'Category',
              controller: _categoryController,
              hint: 'e.g. Learning, Health, Career',
              validator: (value) =>
                  value == null || value.trim().isEmpty
                      ? 'Category is required.'
                      : null,
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    label: 'Target Value',
                    controller: _targetController,
                    hint: '100',
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      final target = int.tryParse(value ?? '');
                      if (target == null || target <= 0) {
                        return 'Enter a valid target.';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTextField(
                    label: 'Unit',
                    controller: _unitController,
                    hint: 'Hours',
                    validator: (value) =>
                        value == null || value.trim().isEmpty
                            ? 'Unit is required.'
                            : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            _buildDateTile(
              label: 'Start Date',
              value: _formatDate(_startDate),
              onTap: () => _selectDate(isDeadline: false),
            ),
            const SizedBox(height: 20),

            _buildDateTile(
              label: 'Deadline (Optional)',
              value: _deadline == null
                  ? 'No deadline'
                  : _formatDate(_deadline!),
              optional: true,
              onTap: () => _selectDate(isDeadline: true),
            ),

            if (_deadline != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    setState(() => _deadline = null);
                  },
                  child: const Text(
                    'Remove deadline',
                    style: TextStyle(color: Colors.white54),
                  ),
                ),
              ),

            const SizedBox(height: 20),

            const Text(
              'Number of Milestones',
              style: TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Milestones',
                        style: TextStyle(color: Colors.white),
                      ),
                      Text(
                        '$_milestoneCount',
                        style: const TextStyle(
                          color: _primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _milestoneCount.toDouble(),
                    min: 1,
                    max: 10,
                    divisions: 9,
                    activeColor: _primary,
                    inactiveColor: Colors.white12,
                    onChanged: (value) {
                      setState(() {
                        _milestoneCount = value.round();
                      });
                    },
                  ),
                  const Text(
                    'Each milestone will be generated automatically. '
                    'Every newly completed milestone rewards 40 EXP.',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveGoal,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Create Goal',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
