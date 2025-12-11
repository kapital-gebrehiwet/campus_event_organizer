# Campus Event Organizer

A Flutter application for managing campus events where admins can create and manage events, and students can register as players or audience members with payment.

## Features

### Admin Features
- **Dashboard**: View statistics and upcoming events
- **Create Events**: Post new events with details like title, description, date, location, and fees
- **Manage Events**: View all events, see registrations, and delete events
- **Event Management**: Set different fees for players and audience, manage capacity limits

### Student Features
- **Browse Events**: View all upcoming events
- **Event Details**: See detailed information about each event
- **Register**: Register as a player or audience member
- **Payment**: Pay the required fee to join events
- **My Events**: View all registered events
- **Profile**: View personal information

## Getting Started

### Prerequisites
- Flutter SDK (3.10.3 or higher)
- Dart SDK

### Installation

1. Install dependencies:
```bash
flutter pub get
```

2. Run the app:
```bash
flutter run
```

### Default Admin Account

For testing purposes, a default admin account is created:
- **Email**: `admin@campus.edu`
- **Password**: `admin123`

You can use this account to log in as an admin and create events.

### User Registration

Students can register with:
- Full Name
- Email
- Password
- Student ID
- Role (Player or Audience)

Admins can also register new admin accounts.

## Project Structure

```
lib/
├── models/           # Data models (User, Event, Payment, EventRegistration)
├── services/         # Business logic (AuthService, EventService, PaymentService)
├── providers/        # State management (AuthProvider, EventProvider)
├── screens/          # UI screens
│   ├── auth/         # Login and Register screens
│   ├── admin/        # Admin dashboard and event management
│   └── student/      # Student dashboard and event browsing
└── main.dart  .dart     # App entry point
```

## Technologies Used

- **Flutter**: UI framework
- **Provider**: State management
- **SharedPreferences**: Local data storage
- **Intl**: Date formatting
- **UUID**: Unique ID generation

## Features in Detail

### Event Registration
- Students can choose to register as either a **Player** or **Audience** member
- Different fees apply for each role
- Capacity limits prevent over-registration
- Payment is processed automatically upon registration

### Payment System
- Simulated payment processing
- Payment records are stored locally
- Transaction IDs are generated for each payment

### Data Storage
- All data is stored locally using SharedPreferences
- User authentication and session management
- Event and registration data persistence

## Future Enhancements

- Real payment gateway integration
- Push notifications for event updates
- Event search and filtering
- Calendar view for events
- QR code check-in system
- Event analytics and reporting

## License

This project is for educational purposes.
