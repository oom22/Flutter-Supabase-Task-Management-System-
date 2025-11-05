import 'package:flutter/material.dart';
import 'package:task_manager_project/features/employee/screens/widgets/task_card.dart';

class EmployeeDashboardScreen extends StatelessWidget {
  const EmployeeDashboardScreen({super.key});

  static const Color primaryColor = Color(0xFF673AB7);

  final Map<String, List<Map<String, dynamic>>> taskDataByStatus = const {
    'Pending': [
      {
        'title': 'Fix Auth Bug',
        'dueDate': 'mondy',
        'statusColor': Colors.red,
        'taskPriority': 'urgent',
        'taskId': 'TID-001',
      },
      {
        'title': 'Deploy V1.1',
        'dueDate': 'Today',
        'statusColor': Colors.red,
        'taskPriority': 'high',
        'taskId': 'TID-002',
      },
    ],
    'In-progress': [
      {
        'title': 'API Integration',
        'dueDate': '12 des',
        'statusColor': Colors.orange,
        'taskPriority': 'medium',
        'taskId': 'TID-003',
      },
    ],
    'Completed': [
      {
        'title': 'Database Optimization',
        'dueDate': '18 oct',
        'statusColor': Colors.green,
        'taskPriority': 'low',
        'taskId': 'TID-004',
      },
    ],
  };

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: taskDataByStatus.length,
      child: Scaffold(
        backgroundColor: Colors.white,

        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.menu),
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.person_outline),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Hello omar!',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F1F1F),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Have a nice day.',
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              // فلاتر حالة المهام
              _buildStatusFilters(primaryColor),

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      //TabBarView
                      SizedBox(
                        height: 400,
                        child: TabBarView(
                          children: taskDataByStatus.keys.map((statusKey) {
                            final tasks = taskDataByStatus[statusKey]!;

                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20.0,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Progress',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1F1F1F),
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  Expanded(
                                    child: ListView.builder(
                                      itemCount: tasks.length,
                                      itemBuilder: (context, index) {
                                        final task = tasks[index];
                                        return ProgressTaskItem(
                                          title: task['title']!,
                                          date: task['dueDate']!,
                                          statusIndicatorColor:
                                              task['statusColor']!,
                                          priorityText: task['taskPriority'],
                                          taskId: task['taskId']!,
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  //Filters Chip widget
  Widget _buildStatusFilters(Color primaryColor) {
    final List<String> statusLabels = ['Pending', 'In-progress', 'Completed'];

    return Builder(
      builder: (context) {
        final TabController? tabController = DefaultTabController.of(context);

        if (tabController == null) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 15, 20, 10),
          child: AnimatedBuilder(
            animation: tabController,
            builder: (context, child) {
              return Row(
                children: statusLabels.asMap().entries.map((entry) {
                  int index = entry.key;
                  String label = entry.value;
                  bool isSelected = tabController.index == index;

                  //Filter Chip Design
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
                          color: isSelected ? primaryColor : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? primaryColor
                                : primaryColor.withOpacity(0.5),
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          label,
                          style: TextStyle(
                            color: isSelected ? Colors.white : primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        );
      },
    );
  }

  // -------------------------------------------------------------------

  //   Widget _buildBottomNavigationBar(Color primaryColor) {
  //     return BottomNavigationBar(
  //       type: BottomNavigationBarType.fixed,
  //       selectedItemColor: primaryColor,
  //       unselectedItemColor: Colors.grey,
  //       showSelectedLabels: false,
  //       showUnselectedLabels: false,
  //       items: const [
  //         BottomNavigationBarItem(
  //           icon: Icon(Icons.home, size: 30),
  //           label: 'Home',
  //         ),
  //         BottomNavigationBarItem(
  //           icon: Icon(Icons.calendar_today_outlined),
  //           label: 'Calendar',
  //         ),
  //       ],
  //     );
  //   }
  // }

  // class ProjectCard extends StatelessWidget {
  //   final String title;
  //   final String category;
  //   final String date;
  //   final List<Color> gradientColors;

  //   const ProjectCard({
  //     required this.title,
  //     required this.category,
  //     required this.date,
  //     required this.gradientColors,
  //     super.key,
  //   });

  //   @override
  //   Widget build(BuildContext context) {
  //     return Container(
  //       width: 280,
  //       margin: const EdgeInsets.only(right: 15),
  //       padding: const EdgeInsets.all(20),
  //       decoration: BoxDecoration(
  //         borderRadius: BorderRadius.circular(20),
  //         gradient: LinearGradient(
  //           colors: gradientColors,
  //           begin: Alignment.topLeft,
  //           end: Alignment.bottomRight,
  //         ),
  //         boxShadow: [
  //           BoxShadow(
  //             color: gradientColors.last.withOpacity(0.4),
  //             blurRadius: 10,
  //             offset: const Offset(0, 5),
  //           ),
  //         ],
  //       ),
  //       child: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //         children: [
  //           Row(
  //             children: [
  //               const Icon(Icons.psychology_alt, color: Colors.white, size: 24),
  //               const SizedBox(width: 8),
  //               Text(
  //                 category,
  //                 style: const TextStyle(color: Colors.white70, fontSize: 14),
  //               ),
  //             ],
  //           ),
  //           const Spacer(),
  //           Text(
  //             title,
  //             style: const TextStyle(
  //               color: Colors.white,
  //               fontSize: 22,
  //               fontWeight: FontWeight.bold,
  //             ),
  //           ),
  //           const SizedBox(height: 5),
  //           Text(
  //             date,
  //             style: const TextStyle(color: Colors.white70, fontSize: 14),
  //           ),
  //         ],
  //       ),
  //     );
  //   }
  // }
}
