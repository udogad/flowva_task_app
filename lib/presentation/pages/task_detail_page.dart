import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/task.dart';
import '../providers.dart';

// ignore_for_file: undefined_method

/// Task detail page for creating and editing tasks.
class TaskDetailPage extends ConsumerStatefulWidget {

  const TaskDetailPage({
    super.key,
    this.task,
  });
  final Task? task;

  @override
  ConsumerState<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends ConsumerState<TaskDetailPage> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  bool _isCompleted = false;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task?.title ?? '');
    _descriptionController =
        TextEditingController(text: widget.task?.description ?? '');
    _isCompleted = widget.task?.completed ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_titleController.text.trim().isEmpty) {
      setState(() {
        _errorMessage = 'Title cannot be empty';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (widget.task == null) {
        final createUseCase = await ref.read(createTaskUseCaseProvider.future);
        final result = await createUseCase(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
        );

        result.when(
          success: (newTask) {
            if (mounted) {
              ref.read(tasksProvider.notifier).fetchTasks();
              context.pop();
            }
          },
          failure: (message, _) {
            setState(() {
              _errorMessage = message;
            });
          },
        );
      } else {
        final updateUseCase = await ref.read(updateTaskUseCaseProvider.future);
        final result = await updateUseCase(
          id: widget.task!.id,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          completed: _isCompleted,
          attachmentUrl: widget.task!.attachmentUrl,
        );

        result.when(
          success: (updatedTask) {
            if (mounted) {
              ref.read(tasksProvider.notifier).fetchTasks();
              context.pop();
            }
          },
          failure: (message, _) {
            setState(() {
              _errorMessage = message;
            });
          },
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleDelete() async {
    if (widget.task == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() {
        _isLoading = true;
      });

      try {
        final deleteUseCase = await ref.read(deleteTaskUseCaseProvider.future);
        final result = await deleteUseCase(widget.task!.id);

        result.when(
          success: (_) {
            if (mounted) {
              ref.read(tasksProvider.notifier).fetchTasks();
              context.pop();
            }
          },
          failure: (message, _) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Delete failed: $message')),
              );
              setState(() {
                _isLoading = false;
              });
            }
          },
        );
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Delete failed: $e')),
          );
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? 'New Task' : 'Edit Task'),
        actions: [
          if (widget.task != null)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _isLoading ? null : _handleDelete,
              tooltip: 'Delete task',
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      border: Border.all(color: Colors.red[200]!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red[700]),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(color: Colors.red[700]),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Title',
                  hintText: 'What do you need to do?',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                enabled: !_isLoading,
                maxLength: 200,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'Description',
                  hintText: 'Add more details...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                enabled: !_isLoading,
                maxLines: 5,
                maxLength: 1000,
              ),
              const SizedBox(height: 16),
              if (widget.task != null)
                CheckboxListTile(
                  title: const Text('Completed'),
                  value: _isCompleted,
                  onChanged: _isLoading
                      ? null
                      : (value) {
                          setState(() {
                            _isCompleted = value ?? false;
                          });
                        },
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSave,
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          widget.task == null ? 'Create Task' : 'Save Changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
}
