import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/task.dart';
import '../providers.dart';

// ignore_for_file: undefined_method

/// Widget for displaying a single task in a list.
class TaskTile extends ConsumerStatefulWidget {

  const TaskTile({
    required this.task,
    super.key,
  });
  final Task task;

  @override
  ConsumerState<TaskTile> createState() => _TaskTileState();
}

class _TaskTileState extends ConsumerState<TaskTile> {
  late bool _isCompleted;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _isCompleted = widget.task.completed;
  }

  Future<void> _toggleCompleted() async {
    setState(() {
      _isUpdating = true;
    });

    try {
      final updateUseCase = await ref.read(updateTaskUseCaseProvider.future);
      final result = await updateUseCase(
        id: widget.task.id,
        title: widget.task.title,
        description: widget.task.description,
        completed: !_isCompleted,
        attachmentUrl: widget.task.attachmentUrl,
      );

      result.when(
        success: (updatedTask) {
          if (mounted) {
            setState(() {
              _isCompleted = !_isCompleted;
            });
            ref.read(tasksProvider.notifier).fetchTasks();
          }
        },
        failure: (message, _) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to update task: $message')),
            );
          }
        },
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
      onTap: () {
        context.push('/task/edit/${widget.task.id}', extra: widget.task);
      },
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: _isCompleted,
                onChanged: _isUpdating ? null : (_) => _toggleCompleted(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.task.title,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            decoration: _isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                            color:
                                _isCompleted ? Colors.grey[600] : Colors.black,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (widget.task.description.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          widget.task.description,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        _formatDate(widget.task.createdAt),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Colors.grey[500],
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.task.attachmentUrl != null)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Icon(
                    Icons.image,
                    color: Colors.grey[400],
                    size: 20,
                  ),
                ),
            ],
          ),
        ),
      ),
    );

  String _formatDate(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final date = DateTime(dateTime.year, dateTime.month, dateTime.day);

    if (date == today) {
      return 'Today';
    } else if (date == yesterday) {
      return 'Yesterday';
    } else {
      return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
    }
  }
}
