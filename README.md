# 🎬 SnapMovies - Flutter Movie Booking App

A modern, full-featured movie booking application built with Flutter. This app provides a seamless user experience, from Browse movies to booking tickets, all powered by a Firebase backend.

## ✨ Features

* **Sleek & Modern UI:** A visually appealing interface with smooth animations and transitions.
* **Dynamic Home Screen:** Features a carousel for featured movies and lists for trending content with shimmer loading effects.
* **Interactive Movie Details:** A beautiful details screen with a collapsing image header and `Hero` animations.
* **User Authentication:** Secure login and signup powered by Firebase Authentication.
* **Digital Ticket Wallet:** A dedicated "My Bookings" page displaying all user tickets with QR codes in a stylish card format.
* **User Profile Management:** A clean profile page with user details and account management options.
* **Real-time Database:** Firestore is used to manage user bookings in real-time.
* **Payment Integration:** Ready for payment processing using Stripe.

## 📸 Screenshots

| Home Screen                                    | Movie Details                                    | My Bookings                                    | Profile                                    |
| ---------------------------------------------- | ------------------------------------------------ | ---------------------------------------------- | ------------------------------------------ |
| *\<-- Add your home_screen.png here -->* | *\<-- Add your detail_screen.png here -->* | *\<-- Add your booking_screen.png here -->* | *\<-- Add your profile_screen.png here -->* |

## 🛠️ Tech Stack & Packages

* **Framework:** Flutter
* **Language:** Dart
* **Backend & Database:** Firebase (Authentication, Firestore)
* **Payments:** Stripe
* **Key Packages:**
    * `cloud_firestore`
    * `firebase_auth`
    * `flutter_stripe`
    * `curved_navigation_bar` / Material 3 `NavigationBar`
    * `carousel_slider`
    * `shimmer`
    * `qr_flutter`

## 🚀 Getting Started

1.  **Clone the repository:**
    ```sh
    git clone [https://github.com/your-username/your-repo-name.git](https://github.com/your-username/your-repo-name.git)
    ```
2.  **Install dependencies:**
    ```sh
    flutter pub get
    ```
3.  **Setup Firebase:** Create a Firebase project and add your `google-services.json` (for Android) and `GoogleService-Info.plist` (for iOS) files.
4.  **Run the app:**
    ```sh
    flutter run
    ```
