# Task Manager Project 🎯

A Flutter application for managing tasks in a team environment using Supabase.

## ✨ Features

### Manager
- Create, assign, and track tasks
- View statistics and charts
- Edit/delete tasks
- Real-time updates

### Employee
- View assigned tasks
- Update task status (Pending → In Progress → Completed)
- Add comments to tasks
- Real-time updates


## Splash Screen With Animations 


## ✅ Auth & Data Handling Improvements

* **Secure Error Handling:** Abstracted **Supabase database errors** and replaced them with clear, user-friendly messages.
* **Input Validation:** Enhanced front-end validation (e.g., precise email format checking).
* **Code Cleanliness:** Consolidated error notifications for a clean user experience.


## 🛠 Technologies

- **Flutter** (^3.9.2)
- **flutter_bloc** - State management
- **Supabase** - Backend & Database
- **get_it** - Dependency injection
- **fl_chart** - Charts

## 🚀 Installation

1. Clone the repository
```bash
git clone <repository-url>
cd bloc-gitit-supabase-project-sao
```

2. Install dependencies
```bash
flutter pub get
```

3. Generate code
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

4. Create `.env` file
```env
urlSupa=your_supabase_url
keySupa=your_supabase_anon_key
```

5. Setup Supabase database
   - Create `profiles` table (id, full_name, role, avatar_url, created_at)
   - Create `tasks` table (id, title, description, status, priority, due_date, created_by, assigned_to, created_at, updated_at, completed_at)
   - Create `task_comments` table (id, task_id, user_id, comment, created_at)
   - Create enums: `user_role` (manager, employee), `task_status` (pending, in_progress, completed, cancelled), `task_priority` (low, medium, high, urgent)

6. Run the app
```bash
flutter run
```

## 📁 Project Structure

```
lib/
├── core/
│   ├── locator/
│   │   └── get_it_instant.dart          # Dependency injection setup
│   ├── models/
│   │   ├── profile/
│   │   │   ├── profile_model.dart       # Profile model
│   │   │   └── profile_model.mapper.dart # Profile mapper (generated)
│   │   ├── task_comment/
│   │   │   ├── task_comment_model.dart  # Task comment model
│   │   │   └── task_comment_model.mapper.dart # Comment mapper (generated)
│   │   └── tasks/
│   │       ├── tasks_model.dart         # Task model
│   │       └── tasks_model.mapper.dart  # Task mapper (generated)
│   ├── repo/
│   │   └── supabase/
│   │       └── supabase_int.dart        # Supabase integration & API calls
│   ├── root/
│   │   └── init_root.dart               # App initialization
│   └── utils/
│       └── task_utils.dart              # Task utility functions
├── features/
│   ├── auth/
│   │   ├── bloc/
│   │   │   ├── auth_bloc.dart          # Auth BLoC (business logic)
│   │   │   ├── auth_event.dart         # Auth events
│   │   │   └── auth_state.dart         # Auth states
│   │   └── screens/
│   │       ├── sign_in.dart            # Sign in screen
│   │       └── sign_up.dart            # Sign up screen
│   ├── employee/
│   │   └── screens/
│   │       ├── emploee_dashboard_screen.dart  # Employee dashboard
│   │       ├── task_detail_screen.dart        # Task detail screen
│   │       └── widgets/
│   │           ├── comment_bottom_sheet.dart  # Comment bottom sheet
│   │           ├── comment_item.dart          # Comment item widget
│   │           ├── status_filters_bar.dart    # Status filters bar
│   │           └── task_card.dart             # Task card widget
│   ├── manager/
│   │   └── screens/
│   │       └── manager_dashboard_screen.dart  # Manager dashboard
│   ├── notifications/
│   │   └── notifications_screen.dart          # Notifications screen
│   ├── splash/
│   │   └── splash_screen.dart                 # Splash screen
│   └── task/
│       ├── bloc/
│       │   ├── task_bloc.dart           # Task BLoC (business logic)
│       │   ├── task_event.dart          # Task events
│       │   └── task_state.dart          # Task states
│       └── screens/
│           └── create_edit_task.dart    # Create/Edit task screen
├── widgets/
│   └── custom_field                     # Custom field widget
└── main.dart                            # App entry point
```

## 🏗️ Architecture

- **BLoC Pattern** for state management
- **GetIt** for dependency injection
- **Supabase Streams** for real-time updates


## 🎬 Demo Videos

### Manager Flow
👉 [Watch Manager Flow Video](https://github.com/user-attachments/assets/3c2b65cc-8b6c-4ff8-8fbb-f9f8e1738707)

### Employee Flow
👉 [Watch Employee Flow Video](https://github.com/user-attachments/assets/86eafdfc-d8c1-4648-bd4e-3c290ed1d3fa)






## 👥 Authors

- Sa'ad Alharbi
- Omar Alharbi
- Talal Alharthi

---

