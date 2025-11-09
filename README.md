# Task Manager Project - Team Task Management System 🎯

A comprehensive Flutter application for managing tasks in a team environment, where managers can create, assign, and track tasks, while employees can view their assigned tasks, update their status, and add comments.

---

## 📋 Table of Contents

- [Features](#-features)
- [Technologies Used](#-technologies-used)
- [Prerequisites](#-prerequisites)
- [Installation](#-installation)
- [Configuration](#-configuration)
- [Project Structure](#-project-structure)
- [Database Schema](#-database-schema)
- [Usage](#-usage)
- [Architecture](#-architecture)
- [Screenshots](#-screenshots)
- [Contributing](#-contributing)
- [License](#-license)

---

## ✨ Features

### 🔐 Authentication
- **Sign Up**: Register new users with email/password
- **Role Selection**: Choose between Manager or Employee role during registration
- **Sign In**: Secure login with email and password
- **Error Handling**: User-friendly error messages for authentication failures
- **Session Management**: Automatic session handling with Supabase

### 👨‍💼 Manager Features
- **Dashboard**: Overview with statistics and charts
- **Create Tasks**: Create new tasks with title, description, priority, and due date
- **Assign Tasks**: Assign tasks to specific employees
- **Edit Tasks**: Modify existing tasks
- **Delete Tasks**: Cancel/delete tasks (sets status to 'cancelled')
- **View All Tasks**: See all tasks created by the manager
- **Statistics**: Pie charts and stat cards showing task distribution
- **Overdue Tasks**: Visual highlighting of overdue tasks
- **Real-time Updates**: Instant updates when tasks are modified

### 👤 Employee Features
- **Dashboard**: View all assigned tasks
- **Task Status Update**: Update task status (Pending → In Progress → Completed)
- **Task Details**: View complete task information
- **Add Comments**: Add comments to tasks for communication
- **Real-time Updates**: Instant updates when new tasks are assigned
- **Overdue Highlighting**: Visual indicators for overdue tasks

### 🔄 Real-time Features
- **Real-time Task Updates**: Automatic updates using Supabase streams
- **Live Task Status**: Instant status changes across all users
- **Real-time Comments**: Comments appear immediately for all users

---

## 🛠 Technologies Used

### Frontend
- **Flutter** (SDK: ^3.9.2)
- **flutter_bloc** (^9.1.1) - State management
- **get_it** (^9.0.5) - Dependency injection
- **fl_chart** (^0.69.0) - Charts and statistics
- **calendar_date_picker2** (^2.0.1) - Date picker
- **dart_mappable** (^4.6.1) - Object mapping

### Backend & Database
- **Supabase** (^2.10.3) - Backend as a Service
  - Authentication
  - PostgreSQL Database
  - Real-time subscriptions
- **flutter_dotenv** (^6.0.0) - Environment variables

### Development Tools
- **build_runner** (^2.10.1) - Code generation
- **dart_mappable_builder** (^4.6.1) - Mapper code generation
- **flutter_lints** (^5.0.0) - Linting rules

---

## 📦 Prerequisites

Before you begin, ensure you have the following installed:

- **Flutter SDK** (3.9.2 or higher)
- **Dart SDK** (included with Flutter)
- **Android Studio** / **VS Code** with Flutter extensions
- **Supabase Account** - [Create one here](https://supabase.com)
- **Git** - For version control

---

## 🚀 Installation

### 1. Clone the Repository

```bash
git clone <repository-url>
cd bloc-gitit-supabase-project-sao
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Generate Code

Run the build runner to generate mapper code:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 4. Configure Environment Variables

Create a `.env` file in the root directory:

```env
urlSupa=your_supabase_url
keySupa=your_supabase_anon_key
```

**Note**: Replace `your_supabase_url` and `your_supabase_anon_key` with your actual Supabase credentials.

### 5. Setup Supabase Database

You need to create the following database structure in your Supabase project:

#### Required Tables

1. **Profiles Table**
   - `id` (UUID, Primary Key, references auth.users)
   - `full_name` (TEXT, NOT NULL)
   - `role` (user_role enum, default: 'employee')
   - `avatar_url` (TEXT, optional)
   - `created_at` (TIMESTAMP, default: NOW())

2. **Tasks Table**
   - `id` (UUID, Primary Key)
   - `title` (TEXT, NOT NULL)
   - `description` (TEXT, optional)
   - `status` (task_status enum, default: 'pending')
   - `priority` (task_priority enum, default: 'medium')
   - `due_date` (TIMESTAMP, optional)
   - `created_by` (UUID, references auth.users, NOT NULL)
   - `assigned_to` (UUID, references auth.users, optional)
   - `created_at` (TIMESTAMP, default: NOW())
   - `updated_at` (TIMESTAMP, default: NOW())
   - `completed_at` (TIMESTAMP, optional)

3. **Task Comments Table**
   - `id` (UUID, Primary Key)
   - `task_id` (UUID, references tasks, ON DELETE CASCADE)
   - `user_id` (UUID, references auth.users)
   - `comment` (TEXT, NOT NULL)
   - `created_at` (TIMESTAMP, default: NOW())

#### Required Enums

1. **user_role**: 'manager', 'employee'
2. **task_status**: 'pending', 'in_progress', 'completed', 'cancelled'
3. **task_priority**: 'low', 'medium', 'high', 'urgent'

#### Required Triggers

- Create a trigger function to automatically create a profile when a new user signs up
- The trigger should extract role and full_name from user metadata
- Default role to 'employee' if not specified or invalid

#### Setup Row Level Security (RLS)

Enable RLS on all tables and create appropriate policies for your use case to ensure data security.

### 6. Run the Application

```bash
flutter run
```

---

## 📁 Project Structure

```
lib/
├── core/
│   ├── locator/          # Dependency injection setup
│   ├── models/           # Data models (Tasks, Profile, Comments)
│   ├── repo/             # Supabase integration
│   ├── root/             # App initialization
│   ├── theme/            # App theme and colors
│   └── utils/            # Utility functions (TaskUtils)
├── features/
│   ├── auth/             # Authentication
│   │   ├── bloc/         # AuthBloc (state management)
│   │   └── screens/      # Sign In, Sign Up screens
│   ├── employee/         # Employee features
│   │   └── screens/      # Employee Dashboard, Task Detail
│   ├── manager/          # Manager features
│   │   └── screens/      # Manager Dashboard
│   ├── notifications/    # Notifications screen
│   ├── splash/           # Splash screen
│   └── task/             # Task features
│       ├── bloc/         # TaskBloc (state management)
│       └── screens/      # Create/Edit Task screen
└── main.dart             # App entry point
```

---

## 🗄️ Database Schema

### Tables Overview

```
auth.users (Supabase Auth)
    ↓
    ├─→ profiles (1:1)
    │     ↓
    │     └─→ role (manager/employee)
    │
    ├─→ tasks (1:Many) as created_by
    │     ↓
    │     └─→ tasks (1:Many) as assigned_to
    │
    └─→ task_comments (1:Many)

tasks
    ↓
    └─→ task_comments (1:Many)
```

### Relationships

- **Users → Profiles**: One-to-one relationship
- **Users → Tasks**: One-to-many (as creator and assignee)
- **Tasks → Comments**: One-to-many relationship
- **Users → Comments**: One-to-many relationship

---

## 🏗️ Architecture

### State Management

The application uses the **BLoC (Business Logic Component) pattern** for state management:

- **AuthBloc**: Manages authentication state (login, signup, logout)
- **TaskBloc**: Manages task-related state (fetching, creating, updating, deleting tasks)

### Dependency Injection

**GetIt** is used for dependency injection:
- `SupabaseIntegration`: Singleton instance for database operations

### Real-time Updates

**Supabase Streams** are used for real-time updates:
- Employee tasks stream
- Manager tasks stream
- Automatic UI updates when data changes

---

## 📱 Usage

### For Managers

1. **Sign Up** as a Manager
2. **Create Tasks** using the Floating Action Button
3. **Assign Tasks** to employees
4. **View Statistics** on the dashboard
5. **Edit/Delete Tasks** from task details
6. **Monitor Progress** through real-time updates

### For Employees

1. **Sign Up** as an Employee
2. **View Assigned Tasks** on the dashboard
3. **Update Task Status** (Pending → In Progress → Completed)
4. **Add Comments** to communicate with managers
5. **View Task Details** for complete information

---

## 🎨 Features in Detail

### Manager Dashboard

- **Statistics Cards**: Display count of tasks by status (Pending, In Progress, Completed, Total)
- **Pie Chart**: Visual representation of task distribution
- **Task List**: All tasks created by the manager
- **Overdue Highlighting**: Red styling for overdue tasks
- **Real-time Updates**: Automatic refresh when tasks change

### Employee Dashboard

- **Task Tabs**: Tasks organized by status (Pending, In Progress, Completed)
- **Task Cards**: Display task title, priority, due date, and status
- **Status Filters**: Filter tasks by status
- **Real-time Updates**: Automatic refresh when new tasks are assigned

### Task Detail Screen

- **Complete Information**: Title, description, priority, status, due date
- **Created By**: Name of the manager who created the task
- **Assigned To**: Name of the employee assigned to the task
- **Comments Section**: View and add comments
- **Status Update**: Change task status (Employees only)
- **Edit Task**: Edit task details (Managers only)
- **Delete Task**: Cancel/delete task (Managers only)

### Create/Edit Task Screen

- **Title**: Task title (required)
- **Description**: Task description (optional)
- **Priority**: Low, Medium, High, Urgent
- **Due Date**: Select due date using date picker
- **Assign Employee**: Select employee from dropdown
- **Save/Update**: Create new task or update existing task

---

## 🔒 Security

- **Row Level Security (RLS)**: Enabled on all tables
- **Authentication**: Secure email/password authentication via Supabase
- **Role-based Access**: Different permissions for managers and employees
- **Environment Variables**: Sensitive data stored in `.env` file (not committed to Git)

---

## 🐛 Error Handling

The application includes comprehensive error handling:

- **Authentication Errors**: User-friendly error messages
  - Invalid credentials
  - Email not confirmed
  - Network connection errors
  - User not found

- **Task Operations**: Error handling for all CRUD operations
- **Loading States**: Visual indicators during data fetching
- **Empty States**: User-friendly messages when no data is available

---

## 🧪 Testing

To run tests:

```bash
flutter test
```

---

## 📝 Code Generation

After modifying models, regenerate mapper code:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

---

## 🚀 Deployment

### Android

```bash
flutter build apk --release
```

### iOS

```bash
flutter build ios --release
```

---

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License.

---

## 👥 Authors

- Your Team Name

---

## 🙏 Acknowledgments

- **Supabase** for providing an excellent backend solution
- **Flutter Team** for the amazing framework
- **BLoC Library** for state management
- **fl_chart** for beautiful charts

---

## 📞 Support

For support, email your-email@example.com or create an issue in the repository.

---

## 🎯 Future Enhancements

- [ ] Push notifications
- [ ] Advanced search and filters
- [ ] Calendar view for tasks
- [ ] Performance reports
- [ ] File attachments
- [ ] Task templates
- [ ] Recurring tasks
- [ ] Email notifications

---

**Built with ❤️ using Flutter and Supabase**
