import 'package:flutter/material.dart';
import 'package:flutter_ui_class/models/task_model.dart';
import 'package:flutter_ui_class/providers/task_management_provider.dart';
import 'package:flutter_ui_class/utils/validators.dart';
import 'package:flutter_ui_class/widgets/core_input_field.dart';
import 'package:provider/provider.dart';

class AddTaskPage extends StatefulWidget {
  final TaskModel? initialTask;

  const AddTaskPage({super.key, this.initialTask});

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  bool get _isEditMode => widget.initialTask != null;

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.initialTask?.title ?? '';
    _descriptionController.text = widget.initialTask?.description ?? '';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Task' : 'Add Task'),
        backgroundColor: Colors.purpleAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CoreInputField(
                controller: _titleController,
                keyboardType: TextInputType.text,
                maxLines: 1,
                labelText: 'Task Title',
                validator: CustomValidators.validateTaskTitle,
              ),

              const SizedBox(height: 20),
              CoreInputField(
                controller: _descriptionController,
                keyboardType: TextInputType.multiline,
                maxLines: 6,
                labelText: 'Task Description',
                validator: CustomValidators.validateDescription,
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: Consumer<TaskManagementProvider>(
        builder: (BuildContext context, TaskManagementProvider taskProvider, _) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
            child: ElevatedButton(
              onPressed: taskProvider.isSaving
                  ? null
                  : () async {
                      if (!_formKey.currentState!.validate()) {
                        return;
                      }

                      try {
                        if (_isEditMode) {
                          await taskProvider.updateTask(
                            id: widget.initialTask!.id,
                            title: _titleController.text,
                            description: _descriptionController.text,
                            createdAt: widget.initialTask!.createdAt,
                          );
                        } else {
                          await taskProvider.addTask(
                            title: _titleController.text,
                            description: _descriptionController.text,
                          );
                        }

                        if (!context.mounted) {
                          return;
                        }

                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              _isEditMode
                                  ? 'Task updated successfully'
                                  : 'Task added successfully',
                            ),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } catch (_) {
                        if (!context.mounted) {
                          return;
                        }

                        final String message = taskProvider.errorMessage ?? 'Failed to add task';

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(message),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purpleAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              child: taskProvider.isSaving
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(_isEditMode ? 'Update Task' : 'Add Task'),
            ),
          );
        },
      ),
    );
  }
}
