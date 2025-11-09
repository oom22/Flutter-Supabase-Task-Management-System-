import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_manager_project/core/theme/app_color.dart';
import 'package:task_manager_project/features/task/bloc/task_bloc.dart';

class CommentBottomSheet extends StatelessWidget {
  final String taskId;
  final String taskTitle;

  const CommentBottomSheet({
    super.key,
    required this.taskId,
    required this.taskTitle,
  });

  static void show(BuildContext context, String taskId, String taskTitle) {
    final taskBloc = context.read<TaskBloc>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColor.primary1,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return BlocProvider.value(
          value: taskBloc,
          child: CommentBottomSheet(
            taskId: taskId,
            taskTitle: taskTitle,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return CommentBottomSheetContent(
      taskId: taskId,
      taskTitle: taskTitle,
    );
  }
}

class CommentBottomSheetContent extends StatefulWidget {
  final String taskId;
  final String taskTitle;

  const CommentBottomSheetContent({
    super.key,
    required this.taskId,
    required this.taskTitle,
  });

  @override
  State<CommentBottomSheetContent> createState() =>
      CommentBottomSheetContentState();
}

class CommentBottomSheetContentState
    extends State<CommentBottomSheetContent> {
  late TextEditingController commentController;
  bool _wasAddingComment = false;

  @override
  void initState() {
    super.initState();
    commentController = TextEditingController();
  }

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final taskBloc = context.read<TaskBloc>();

    return BlocListener<TaskBloc, TaskState>(
      listener: (context, state) {
        if (state is AddingCommentState) {
          _wasAddingComment = true;
          return;
        }

        if (_wasAddingComment && state is! AddingCommentState) {
          _wasAddingComment = false;
          
          if (state is SuccessState || 
              state is TasksLoadedState || 
              state is CommentsLoadedState) {
            commentController.clear();
            
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Comment added successfully'),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 2),
              ),
            );
            
            if (mounted && Navigator.canPop(context)) {
              Navigator.pop(context);
            }
            return;
          }
          
          if (state is ErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: ${state.msg}'),
                backgroundColor: Colors.red,
              ),
            );
            return;
          }
        }
      },
      child: Padding(
        padding: EdgeInsets.all(20).copyWith(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add Comment to: ${widget.taskTitle}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColor.primary2,
              ),
            ),
            const SizedBox(height: 15),
            BlocBuilder<TaskBloc, TaskState>(
              builder: (context, state) {
                final isLoading = state is AddingCommentState;

                return Column(
                  children: [
                    TextField(
                      controller: commentController,
                      enabled: !isLoading,
                      decoration: InputDecoration(
                        hintText: 'Type your comment here...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColor.primary5,
                            width: 2,
                          ),
                        ),
                      ),
                      maxLines: 4,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isLoading
                            ? null
                            : () {
                                final comment = commentController.text.trim();
                                if (comment.isNotEmpty) {
                                  taskBloc.add(
                                    AddCommentEvent(
                                      taskId: widget.taskId,
                                      comment: comment,
                                    ),
                                  );
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.primary5,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Submit Comment',
                                style: TextStyle(
                                  color: AppColor.primary3,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

