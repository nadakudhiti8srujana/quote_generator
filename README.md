
# Quote Generator App

A beautiful and inspiring Flutter application that displays random quotes sorted by category, featuring a dynamic UI, animations, and a favorites system.

## ✨ Features

* **Random Quotes:** Displays a new quote with author each time the "New Quote" button is pressed.
* **Categorized Content:** Quotes are loaded from a local `quotes.json` file and organized into categories (e.g., Inspiration, Wisdom, Life, Courage). Users can select a category to view relevant quotes.
* **Favorites System:** Users can mark quotes as favorites using the heart icon. Favorite quotes are saved locally using `shared_preferences` and can be viewed on a dedicated Favorites screen.
* **Copy to Clipboard:** Easily copy the current quote and author to the clipboard with a dedicated button.
* **Dynamic UI:** Features animated transitions between quotes, animated buttons, and a beautiful background gradient that changes with each new quote.
* **Custom Fonts:** Uses Google Fonts (`Playfair Display`, `Inter`, `Merriweather`, `Lato`) for enhanced typography.
* **Dark Theme:** Designed with an elegant dark theme for comfortable viewing.

## 🚀 Getting Started

To run this project locally, follow these steps:

### Prerequisites

* Make sure you have the [Flutter SDK](https://flutter.dev/docs/get-started/install) installed.
* An IDE like Android Studio or VS Code with the Flutter plugin installed.
* An Android device or emulator set up for running Flutter apps.

### Installation & Running

1.  **Clone the repository:**
    ```bash
    git clone [https://github.com/nadakudhiti8srujana/quote_generator_app.git](https://github.com/nadakudhiti8srujana/quote_generator_app.git)
    cd quote_generator_app
    ```

2.  **Get dependencies:**
    ```bash
    flutter pub get
    ```

3.  **Run the app:**
    Connect your device or start an emulator, then run:
    ```bash
    flutter run
    ```

## 📂 Project Structure

* `lib/main.dart`: Contains all the Dart code for the application logic and UI.
* `assets/quotes.json`: The JSON file storing all the categorized quotes.
* `pubspec.yaml`: Project configuration, including dependencies and asset declarations.

## 📦 Dependencies Used

* [`google_fonts`](https://pub.dev/packages/google_fonts): For using custom fonts easily.
* [`shared_preferences`](https://pub.dev/packages/shared_preferences): For saving favorite quotes locally on the device.

## 🤝 Contributing

Contributions are welcome! If you find any issues or have suggestions for improvements, please feel free to open an issue or submit a pull request.



*Built with ❤️ using Flutter.*
