# Southsea Cinema

Southsea Cinema is a Flutter application developed as a university coursework
project. It provides a small cinema booking experience with local movie data,
a ticket basket, booking history, customer settings, and light and dark themes.

## Current Features

- Browse movies loaded from `assets/data/movies.json`.
- View movie details and select a ticket quantity.
- Add tickets to a basket, remove them, and view the basket total.
- Check out the basket and view past bookings with their booking items.
- Edit and save customer profile details and email news preferences.
- Switch between light and dark themes. Dark mode is the default.
- Navigate between the home, basket, and settings screens.

## Install and Run on Android

Install Flutter and Android Studio, including the Android SDK. Start an Android
emulator or connect an Android device with USB debugging enabled. Check the
development setup with:

```bash
flutter doctor
```

From the project directory, install the dependencies:

```bash
flutter pub get
```

List available devices and run the app on the Android emulator or device:

```bash
flutter devices
flutter run -d <device-id>
```

Replace `<device-id>` with the Android device ID shown by `flutter devices`.
You can also run `flutter run` and select an available Android device.

## Data Persistence

### SQLite Bookings

The app uses the `sqflite` package and a local SQLite database named
`cinema.db`. Booking details are stored in the `bookings` table. Each film,
quantity, and ticket price is stored in a related `booking_items` table.
Checking out saves the booking and all its items in one database transaction.
If an item cannot be saved, the transaction rolls back so an incomplete
booking is not left in the database.

The database uses schema version 2. When an existing version 1 database is
opened, it is migrated by adding the `booking_items` table without deleting
existing bookings. Older bookings keep their original summaries and display
those summaries when they have no individual items. Newer bookings display
each film, its quantity and ticket price, and its line total. The database is
created on first use and is kept on the device between app launches.

### Customer Profile and Theme

The app uses `SharedPreferencesAsync` to save customer profile fields and the
email news preference when **Save Profile** is selected. It also saves the
selected theme when the **Dark Mode** setting changes. Theme changes apply
immediately, and the saved theme is restored when the app starts. If no theme
has been saved, the app starts in dark mode.

## Project Structure

```text
southsea_cinema/
├── android/                  # Android platform project
├── assets/
│   ├── data/movies.json      # Movie data
│   └── images/               # Movie images
├── lib/
│   ├── database/             # SQLite database access
│   ├── models/               # Movie and booking data models
│   ├── repositories/         # Movie and basket data access
│   ├── views/                # App screens
│   ├── widgets/              # Shared interface widgets
│   ├── constants.dart        # Shared app styling and constants
│   └── main.dart             # App setup, themes, and routes
├── test/                     # Automated tests
├── pubspec.yaml              # Dependencies and asset configuration
└── README.md
```

## Automated Tests

Run all unit and widget tests from the project directory:

```bash
flutter test
```

The project currently has 49 passing automated tests, up from 44. They cover
models, repositories, SQLite bookings, settings, and app widgets, including
database migration and transaction rollback when saving a booking item fails.
Additional tests cover:

- Adding multiple quantities of the same movie.
- Navigation drawer options and closing the drawer.
- Navigating to the basket and settings pages.

Test coverage increased from 89.90% to 96.04%, an improvement of 6.14
percentage points. Measure coverage with:

```bash
flutter test --coverage
```
