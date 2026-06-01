# Priora ✅

**Priora** is an iOS application for creating, organizing, and tracking personal to-dos. Set priorities, move tasks through a simple status workflow, attach due dates, and optionally receive local reminders when a task is due. Built with UIKit and a clear MVC-style structure, Priora keeps all task data on your device with no account or backend required.

Developed by **Abdelrahman Waheed**.

<!--
## 📸 App Screenshots

| Task list | Add task | Edit task | Priority view |
|-----------|----------|-----------|---------------|
| <img src="..." width="220" alt="Task list"/> | <img src="..." width="220" alt="Add task"/> | <img src="..." width="220" alt="Edit task"/> | <img src="..." width="220" alt="Priority view"/> |
-->

---

## ✨ Features

### 📋 Task list and organization

- **Status filters at a glance:** Use the segmented control to show **All**, **To Do**, **In Progress**, or **Done** tasks.
- **Priority grouping:** The **Priority** segment groups tasks into sections from **High** down to **Low**, each with a clear section header.
- **Quick search:** Filter the list by title or description with a case-insensitive search bar.
- **Readable cards:** Each row shows the task title, description, due date, and a color-coded priority badge with an SF Symbol icon.
- **Empty state:** A friendly message when there are no tasks yet — tap **+** to get started.
- **Swipe to delete:** Remove a task with a trailing swipe and a confirmation alert.
- **Tap to edit:** Open any task in a sheet to update details or view completed work.

### ✏️ Create and edit tasks

- **Full task fields:** Title, description, priority (**Low**, **Medium**, **High**), and status.
- **Sensible defaults for new tasks:** Status is limited to **To Do** or **In Progress**; new tasks start as **To Do**.
- **Guided status workflow:** When editing, earlier status segments are disabled so you can only move forward; **Done** tasks open in a read-only **Task Details (Completed)** view.
- **Due dates:** Pick date and time from an action sheet with a wheel-style date picker (future dates only).
- **Optional reminders:** After setting a due date, choose whether to be notified when the task is due.
- **Validated saves:** Title and description are required; updates ask for confirmation before saving.
- **Modern sheets:** Add and edit screens use page sheets with medium and large detents and a visible grabber on iOS 15+.

### 💾 Persistence and reminders

- **On-device storage:** Tasks are saved locally with secure keyed archiving to `NSUserDefaults`; failed saves roll back in memory.
- **Rich task model:** Each task has a unique ID, creation timestamp, priority, status, optional due date, and reminder metadata.
- **Local notifications:** Due-date reminders use `UNUserNotificationCenter`; the app requests notification permission at launch.
- **Offline-first:** No network calls — your task list is always available without connectivity.

### 🎨 Polish

- **Branded navigation:** A custom **Priora** title in the navigation bar.
- **System appearance:** Dynamic system colors support light and dark mode automatically.
- **Launch screen:** Standard launch screen via storyboard.

---

## 🏗️ Project Architecture

Priora follows a **MVC-style layered structure**: view controllers own screen flow and user actions, a singleton store handles persistence, and small helpers cover cross-cutting concerns like notifications.

### Layers

| Layer | Responsibility | Key files |
|-------|----------------|-----------|
| **Controllers** | Task list, search/filter logic, add/edit sheets | `Priora/Controller/TaskListViewController`, `Priora/Controller/AddTaskViewController` |
| **Views** | Reusable table cell UI | `Priora/Views/TaskCell` |
| **Model** | Task entity and display helpers | `Priora/Model/Task` |
| **Store** | CRUD and local persistence | `Priora/Store/TaskStore` |
| **Helpers** | Schedule and cancel local notifications | `Priora/Helper/NotificationManager` |
| **Delegate protocol** | Refresh the list after add or edit | `Priora/Delegate/TaskListConsumerDelegate` |
| **App lifecycle** | Scene entry via storyboard, notification permission | `Priora/AppDelegate`, `Priora/SceneDelegate`, `Priora/Info.plist` |

### Data flow

- **`TaskListViewController`** reads from **`TaskStore`**, applies segment and search filters, and drives **`TaskCell`** rows.
- **`AddTaskViewController`** creates or updates **`Task`** instances through **`TaskStore`** and optionally calls **`NotificationManager`** when the user opts into a reminder.
- **`TaskStore`** serializes an array of **`Task`** objects to **`NSUserDefaults`** under the key `PrioraSavedTasks`.
- **`AppDelegate`** requests notification authorization when the app launches.

### Folder structure

```
Priora/
├── Controller/     # Task list & add/edit screens
├── Model/          # Task entity
├── Store/          # TaskStore singleton
├── Views/          # TaskCell
├── Helper/         # NotificationManager
├── Delegate/       # TaskListConsumerDelegate
├── Base.lproj/     # Main.storyboard, LaunchScreen
└── Assets.xcassets/
Priora.xcodeproj/
```

---

## 🛠️ Technology Stack

- **Language:** Objective-C
- **Minimum iOS (deployment target):** 15.2 — set in the Xcode project; run on a device or simulator with **iOS 15.2 or newer**.
- **UI:** UIKit, `Main.storyboard`, programmatic layout in `TaskListViewController` and `TaskCell`
- **Architecture:** MVC-style modules with a singleton `TaskStore`
- **Persistence:** `NSKeyedArchiver` / `NSKeyedUnarchiver` with secure coding, stored in `NSUserDefaults`
- **Notifications:** Apple `UserNotifications` framework (`UNUserNotificationCenter`)
- **Dependencies:** None — Apple system frameworks only
- **Tests:** No test target in this repository

---

## 🚀 Getting Started

### Prerequisites

- macOS with **Xcode** that supports an **iOS 15.2+** SDK
- An iPhone simulator or physical device running **iOS 15.2 or newer**
- No API keys, accounts, or backend setup required

### Clone the repository

```bash
git clone https://github.com/AbdoWa7eed/Priora.git
cd Priora
```

### Open and run

1. Open `Priora.xcodeproj` in Xcode.
2. Select the **Priora** scheme and a simulator or device, then run (**⌘R**).
3. When prompted on first launch, allow **notifications** if you want due-date reminders.
4. On the task list, tap **+** to add a task, or tap a row to view or edit it.
---

## 👤 Author

**Abdelrahman Waheed**

- **LinkedIn:** [Abdelrahman Waheed](https://www.linkedin.com/in/abdelrahmanwa7eed-dev/)
- **GitHub:** [@AbdoWa7eed](https://github.com/AbdoWa7eed)

---

## 📄 License

This project was developed as part of the **Native Mobile App Development Track** at **ITI (Information Technology Institute)**.
