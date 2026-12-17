
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/goal.dart';
import '../providers/goal_providers.dart';

class EditGoalPage extends ConsumerStatefulWidget {
  final Goal goal;

  const EditGoalPage({
    super.key,
    required this.goal,
  });

  @override
  ConsumerState<EditGoalPage> createState() => _EditGoalPageState();
}

class _EditGoalPageState extends ConsumerState<EditGoalPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _categoryController;
  late final TextEditingController _unitController;

  DateTime? _deadline;
  bool _isSaving = false;

  static const Color _background = Color(0xFF171927);
  static const Color _surface = Color(0xFF252A3B);
  static const Color _primary = Color(0xFFA68AF0);

  @override
  void initState() {
    super.initState();

    final goal = widget.goal;

    _titleController = TextEditingController(text: goal.title);
    _descriptionController = TextEditingController(
      text: goal.description,
    );
    _categoryController = TextEditingController(text: goal.category);
    _unitController = TextEditingController(text: goal.unit);

    _deadline = goal.deadline;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Future<void> _selectDeadline() async {
    final goal = widget.goal;

    final selected = await showDatePicker(
      context: context,
      initialDate: _deadline ?? goal.startDate,
      firstDate: DateTime(
        goal.startDate.year,
        goal.startDate.month,
        goal.startDate.day,
      ),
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
      _deadline = selected;
    });
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? hint,
    int maxLines = 1,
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

  Widget _buildDeadlineTile() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Deadline (Optional)',
          style: TextStyle(
            color: Colors.white70,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: _selectDeadline,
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
                    _deadline == null
                        ? 'No deadline'
                        : _formatDate(_deadline!),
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
      ],
    );
  }

  Future<void> _updateGoal() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final updatedGoal = Goal(
        id: widget.goal.id,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _categoryController.text.trim(),
        targetValue: widget.goal.targetValue,
        currentValue: widget.goal.currentValue,
        unit: _unitController.text.trim(),
        startDate: widget.goal.startDate,
        deadline: _deadline,
        status: widget.goal.status,
        milestoneCount: widget.goal.milestoneCount,
        linkedActivityIds: widget.goal.linkedActivityIds,
        createdAt: widget.goal.createdAt,
        updatedAt: widget.goal.updatedAt,
      );

      await ref.read(goalRepositoryProvider).updateGoal(updatedGoal);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Goal updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update Goal: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final goal = widget.goal;

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: const Text('Edit Goal'),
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
              'Update Your Goal',
              style: TextStyle(
                color: Colors.white,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Update your goal information without changing its progress.',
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

            _buildTextField(
              label: 'Unit',
              controller: _unitController,
              hint: 'Hours',
              validator: (value) =>
                  value == null || value.trim().isEmpty
                      ? 'Unit is required.'
                      : null,
            ),
            const SizedBox(height: 24),

            _buildDeadlineTile(),

            const SizedBox(height: 28),

            // Informasi yang tidak dapat diubah.
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Goal Configuration',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildInfoRow(
                    'Target',
                    '${goal.targetValue} ${goal.unit}',
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    'Current Progress',
                    '${goal.currentValue} ${goal.unit}',
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    'Milestones',
                    '${goal.milestoneCount}',
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    'Start Date',
                    _formatDate(goal.startDate),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _updateGoal,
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
                        'Save Changes',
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

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white54),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white70,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
