# auto_wallet

## Smart Student Bill Splitting App

**auto_wallet** is a student-focused expense tracking and bill-splitting application designed to make shared payments simple, fair, and easy to manage.

## About the App

When students go out together, one friend may pay 100 PKR, another may pay 200 PKR, and someone else may not pay at that time. Later, it becomes confusing to remember who paid what and who still owes money.

**auto_wallet** solves this problem by recording every payment, calculating the total expense, dividing the amount fairly among group members, and showing exactly who needs to pay whom.

## Key Features

* 💰 Record daily shared expenses
* 👥 Create groups for friends, classmates, or roommates
* 🧾 Track who paid each bill
* 🔄 Automatically calculate each member’s balance
* 📊 Show who owes money and who should receive money
* ✅ Manage settlements and payment history
* 💬 Group chat for expense discussion
* 🔐 Firebase authentication
* 🎨 Modern colorful UI with animations

## How It Works

1. Create a group.
2. Add students as group members.
3. Enter expenses paid by different students.
4. auto_wallet calculates everyone’s fair share.
5. The app shows who needs to pay whom.
6. Students can settle payments easily.

## Example

| Student |    Paid |
| ------- | ------: |
| Ali     | 100 PKR |
| Ahmed   | 200 PKR |
| Sara    |   0 PKR |

auto_wallet calculates the total amount, divides it equally among the members, and shows the final balance for each student.

## Tech Stack

| Technology      | Purpose                |
| --------------- | ---------------------- |
| Flutter         | App UI development     |
| Dart            | Programming language   |
| Firebase Auth   | Login and registration |
| Cloud Firestore | Database               |
| Provider        | State management       |

## App Description

auto_wallet helps students manage shared daily bills without confusion. It keeps a clear record of expenses, automatically splits payments between group members, and shows the exact amount each student needs to pay or receive.

This app is useful for meals, trips, hostel expenses, classroom events, and any situation where friends or classmates share costs.

## Run the Project

```bash
flutter pub get
flutter run
```

## Generate App Icons

```bash
dart run flutter_launcher_icons
```

## Project Status

* ✅ UI redesigned
* ✅ App renamed to auto_wallet
* ✅ New logo added
* ✅ Colors and animations improved
* ✅ Professional student bill-splitting concept added

## Future Improvements

* 📱 Mobile wallet integration
* 🔔 Payment reminders
* 📤 Export expense reports
* 🌙 Improved dark mode
* 📸 Receipt image upload

## Developed For

Students who want a simple, smart, and fair way to manage shared expenses.
