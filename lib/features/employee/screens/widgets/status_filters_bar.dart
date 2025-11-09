import 'package:flutter/material.dart';
import 'package:task_manager_project/core/theme/app_color.dart';

class StatusFiltersBar extends StatelessWidget {
  const StatusFiltersBar({super.key});

  @override
  Widget build(BuildContext context) {
    final List<String> statusLabels = ['Pending', 'In-progress', 'Completed'];

    return Builder(
      builder: (context) {
        final TabController tabController = DefaultTabController.of(context);

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 15, 20, 10),
          child: AnimatedBuilder(
            animation: tabController,
            builder: (context, child) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: statusLabels.asMap().entries.map((entry) {
                    int index = entry.key;
                    String label = entry.value;
                    bool isSelected = tabController.index == index;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: GestureDetector(
                        onTap: () {
                          tabController.animateTo(index);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: AppColor.primary5.withOpacity(0.2),
                                blurRadius: 5,
                                offset: const Offset(0, 3),
                              ),
                            ],
                            color: isSelected
                                ? AppColor.primary3
                                : AppColor.primary5,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            label,
                            style: TextStyle(
                              color: isSelected
                                  ? AppColor.primary2
                                  : AppColor.primary3,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
