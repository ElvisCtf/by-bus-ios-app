# ByBus

## Overview
ByBus is an iOS app for checking real-time estimated times of arrival (ETA) and route stops for Hong Kong Citybus routes. It supports Traditional Chinese, Simplified Chinese, and English, adapts to Light/Dark Mode, Dynamic Type, and iPhone Duo.

## Features

### 1. Browse & Search Citybus Routes
Search Citybus routes by route number, pull to refresh, and scan origin-to-destination details with high-contrast route plates.

<img alt="Routes" src="https://github.com/user-attachments/assets/fa4a7b0b-2a2e-4914-a79c-b1d403bf5cfd" width="220" />

### 2. Route Stops, Map & Real-Time ETA
Inspect the full stop sequence for a route, reverse direction with one tap, and view the route polyline and clustered stop markers on an interactive MapKit view. Expand any stop to load live arrivals (relative countdown and clock time) or bookmark it.

<img alt="Bus Stops and Map" src="https://github.com/user-attachments/assets/3799d7a7-813d-42ed-bbf3-82e27b67cc2e" width="220" />

### 3. Bookmarks
Save frequently used bus stops locally using SwiftData. Expand any bookmark to check upcoming arrivals, and delete items with swipe-to-delete or Edit mode.

<p>
  <img alt="Bookmarks" src="https://github.com/user-attachments/assets/f528dbea-5081-4ee0-9c18-5cb64642b856" width="220" />
  <img alt="Bookmarks Expanded ETA" src="https://github.com/user-attachments/assets/702f714c-385b-4046-b7d8-46406f0216c5" width="220" />
</p>

### 4. Settings & In-App Language Switching
Switch between **繁體中文 (Traditional Chinese)**, **简体中文 (Simplified Chinese)**, and **English** directly inside the app without changing your phone's language. On first launch, the app follows your device language (defaulting to English for other languages).

<img alt="Settings" src="https://github.com/user-attachments/assets/aa99c467-dbfe-46d2-b88b-b58944bd8a3c" width="220" />

## Tech Stack
- MVVM
- UIKit (programmatic layout with Auto Layout)
- MapKit & CoreLocation
- URLSession & Swift Concurrency (`async`/`await`)
- SwiftData
- String Catalogs (`Localizable.xcstrings`, `InfoPlist.xcstrings`)

## Requirements
- iOS: 17.0+
- Xcode: 26.0+ (uses iOS 26 SDK availability checks for Liquid Glass toolbar styling)
- Swift: 5

## Installation
1. Clone the repository:
   ```bash
   git clone https://github.com/ElvisCtf/by-bus-ios-app.git
   ```
2. Open `ByBus.xcodeproj` in Xcode (Swift Package Manager will resolve dependencies automatically).
3. Build and run on a simulator or device.

## Dependencies
Managed via Swift Package Manager (SwiftPM):
- [SnapKit](https://github.com/SnapKit/SnapKit)
