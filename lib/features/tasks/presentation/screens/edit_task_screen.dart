import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/error/result.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../domain/models/task_model.dart';
import '../controllers/tasks_controller.dart';

/// Screen for editing an existing task's title and description.
class EditTaskScreen extends ConsumerStatefulWidget {
  final Task task;

  const EditTaskScreen({super.key, required this.task});

  @override
  ConsumerState<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends ConsumerState<EditTaskScreen> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  final _formKey = GlobalKey<FormState>();
  bool _autoValidate = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.task.title);
    _descCtrl = TextEditingController(text: widget.task.description);
  }

  String? _validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) return 'Title is required';
    if (value.trim().length < 3) return 'At least 3 characters';
    return null;
  }

  bool get _hasChanges =>
      _titleCtrl.text.trim() != widget.task.title ||
      _descCtrl.text.trim() != widget.task.description;

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() => _autoValidate = true);
      return;
    }

    if (!_hasChanges) {
      context.pop();
      return;
    }

    setState(() => _isSaving = true);

    final result = await ref
        .read(tasksControllerProvider.notifier)
        .updateTask(
          widget.task.id,
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
        );

    if (!mounted) return;
    setState(() => _isSaving = false);

    switch (result) {
      case Success():
        AppSnackbar.success(context, 'Task updated!');
        context.pop();
      case Failure(:final exception):
        AppSnackbar.error(context, exception.userMessage);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Edit Task')),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _formKey,
                autovalidateMode: _autoValidate
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    const Text(
                      'Edit Task ✏️',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Update your task details',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7)),
                    ),
                    const SizedBox(height: 30),

                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          CustomTextField(
                            controller: _titleCtrl,
                            label: 'Title',
                            prefixIcon: Icons.title,
                            textInputAction: TextInputAction.next,
                            validator: _validateTitle,
                          ),
                          const SizedBox(height: 16),
                          CustomTextField(
                            controller: _descCtrl,
                            label: 'Description (optional)',
                            prefixIcon: Icons.notes,
                            maxLines: 4,
                            textInputAction: TextInputAction.newline,
                            keyboardType: TextInputType.multiline,
                          ),
                          const SizedBox(height: 24),
                          PrimaryButton(
                            text: 'Save Changes',
                            icon: Icons.save_outlined,
                            onPressed: _save,
                            isLoading: _isSaving,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
