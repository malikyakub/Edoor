# eCodeey

eCodeey is a comprehensive e-voting application designed for Somali National University students. It comprises a mobile application built with Flutter for core voting functionalities and a web application built with Next.js for administrative and broader data browsing features.

## Features

### Mobile Application (Flutter)
The mobile application focuses on core user interactions and voting:
*   User authentication
*   Browsing active elections
*   Casting votes securely

### Web Application (Next.js)
The web application provides additional administrative and data management capabilities:
*   Creating and managing elections
*   Browsing general election data and results
*   (Potentially other administrative functions)

## Technology Stack

*   **Mobile (Flutter):**
    *   Developed using Flutter, a UI toolkit for building natively compiled applications for mobile, web, and desktop from a single codebase.
    *   State management will be implemented using a widely adopted solution (e.g., Provider, BLoC, Riverpod).
*   **Web (Next.js):**
    *   Frontend developed with Next.js, a React framework for building full-stack web applications.
    *   Backend services and database managed by Supabase, an open-source Firebase alternative.

## Getting Started

Follow these instructions to get a copy of the project up and running on your local machine for development and testing purposes.

### Prerequisites

You need to have the Flutter SDK installed on your machine for the mobile application. For instructions on how to install Flutter, see the [online documentation](httpss://docs.flutter.dev/get-started/install).

For the web application, ensure you have Node.js and npm/yarn installed.

### Installation

1.  **Clone the repository:**
    ```sh
    git clone https://github.com/malikyakub/eCodeey.git
    ```
2.  **Navigate to the project directory:**
    ```sh
    cd ecodeey
    ```

### Mobile Application Setup

1.  **Navigate to the mobile directory:**
    ```sh
    cd mobile
    ```
2.  **Install dependencies:**
    ```sh
    flutter pub get
    ```
3.  **Run the application:**
    ```sh
    flutter run
    ```
    *Note: The `assets/data` directory contains mock data for initial development. A connection to the Supabase backend will replace this for production use.*

### Web Application Setup

1.  **Navigate to the web directory:**
    ```sh
    cd web
    ```
2.  **Install dependencies:**
    ```sh
    npm install
    # or yarn install
    ```
3.  **Configure Supabase:**
    *   Set up your Supabase project.
    *   Create a `.env.local` file in the `web` directory and add your Supabase project URL and anonymous key.
        ```
        NEXT_PUBLIC_SUPABASE_URL=YOUR_SUPABASE_URL
        NEXT_PUBLIC_SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
        ```
4.  **Run the application:**
    ```sh
    npm run dev
    # or yarn dev
    ```

## Project Structure

This repository is a monorepo containing the mobile and web applications for eCodeey.

```
.
├── mobile/                   # Flutter mobile application
│   ├── android/              # Android-specific files
│   ├── ios/                  # iOS-specific files
│   ├── lib/                  # Main application source code
│   │   ├── src/
│   │   │   ├── api/
│   │   │   ├── models/
│   │   │   ├── screens/
│   │   │   ├── utils/
│   │   │   └── widgets/
│   │   └── main.dart         # Application entry point
│   ├── assets/               # Static assets like images and mock data
│   │   ├── data/
│   │   ├── fonts/
│   │   └── images/
│   └── pubspec.yaml          # Flutter dependencies
│
├── web/                      # Next.js web application
│   ├── app/                  # Next.js App Router
│   │   ├── (pages)/          # Page routes
│   │   ├── components/       # Page-specific components
│   │   ├── layout.tsx        # Root layout
│   │   └── page.tsx          # Root page
│   ├── components/           # Shared UI components
│   │   └── ui/
│   ├── lib/                  # Utility functions
│   ├── public/               # Static assets
│   ├── next.config.ts        # Next.js configuration
│   └── package.json          # Node.js dependencies
│
└── README.md                 # This README file
```

## Collaboration

Contributions are welcome! If you'd like to contribute, please fork the repository and create a pull request. You can also open an issue with the tag "enhancement".

1.  Fork the Project
2.  Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3.  Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4.  Push to the Branch (`git push origin feature/AmazingFeature`)
5.  Open a Pull Request


Happy hacking! 🚀
