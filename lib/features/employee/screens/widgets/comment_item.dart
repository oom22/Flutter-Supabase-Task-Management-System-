import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:task_manager_project/core/models/task_comment/task_comment_model.dart';
import 'package:task_manager_project/core/repo/supabase/supabase_int.dart';
import 'package:task_manager_project/core/theme/app_color.dart';
import 'package:get_it/get_it.dart';

class CommentItem extends StatelessWidget {
  final Map<String, dynamic> commentData;

  const CommentItem({
    required this.commentData,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final comment = TasksCommentsMapper.fromMap(commentData);
    final supabaseIntegration = GetIt.I<SupabaseIntegration>();

    return FutureBuilder<String?>(
      future: supabaseIntegration
          .getProfileById(comment.userId)
          .then((profile) => profile?.fullName),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting || !snapshot.hasData) {
          return Container(
            margin: const EdgeInsets.only(bottom: 15),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: AppColor.primary1,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColor.primary3.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 15),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: AppColor.primary1,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColor.primary3.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: AppColor.primary5,
                    child: const Icon(
                      Icons.person,
                      color: AppColor.primary3,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          snapshot.data!,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.primary2,
                            fontSize: 14,
                          ),
                        ),
                        if (comment.createdAt != null)
                          Text(
                            DateFormat('MMM dd, yyyy • HH:mm').format(comment.createdAt!),
                            style: TextStyle(
                              color: AppColor.primary2.withOpacity(0.5),
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                comment.comment ?? '',
                style: TextStyle(
                  color: AppColor.primary2.withOpacity(0.8),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

