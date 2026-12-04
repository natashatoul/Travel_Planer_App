
# Travel Planner App

An iOS app for planning trips and recording memories in one place: find cities and places of interest, check weather and local info, and keep a travel journal with photos.

## Screenshots

<p align="center">
  <img src="docs/screenshots/home.png" width="120" alt="Travel Planner home screen" />
  <img src="docs/screenshots/about_Paris.png" width="120" alt="About Paris screen" />
  <img src="docs/screenshots/fav_places.png" width="120" alt="Favorite places screen" />
  <img src="docs/screenshots/Paris_favorite.png" width="120" alt="City favorite places screen" />
  <img src="docs/screenshots/search.png" width="120" alt="Search screen" />
  <img src="docs/screenshots/notebook.png" width="120" alt="Notebook screen" />
</p>

## Features

**Find and save cities**
- Search for any city worldwide on the map (MapKit)
- Save cities to My Trips with a heart and remove them again

**Plan a city trip**
- Discover suggested places of interest around the city
- Search for specific landmarks, museums and parks
- Save places to each city's list and view them as a list

**About the city**
- Photo, local time and short summary from Wikipedia
- Current weather: temperature, feels-like, humidity and wind (OpenWeatherMap)
- Exchange rate between EUR and GBP (Open Exchange Rates)

**Travel Journal**
- Write and edit notes with optional photos stored on disk
- Organize entries by category (*Journal*, *Ideas*, *Food*, *Important*)
- Pin important notes to the top, and search across notes or cities

**Persistence**
- Saved cities, places and journal notes are stored on the device with SwiftData

## Tech stack

| Area | Technology |
| --- | --- |
| UI | SwiftUI, MapKit |
| Architecture | MVVM with a data-controller layer |
| Persistence | SwiftData |
| Concurrency | async/await, `@MainActor` |
| Networking | URLSession, Codable |
| APIs | OpenWeatherMap, Wikipedia REST, Open Exchange Rates, MapKit Local Search |
| Swift Test | Run the unit tests with ⌘U in Xcode|

## Project structure

```
Secrets.swift              Reads API keys from Info.plist at runtime
Secrets.example.xcconfig   Template for your local Secrets.xcconfig
travel-planner-app/
  Controller/              SwiftData access (locations, journal notes)
  Data/apis/               Network services (weather, Wikipedia, forex)
  Models/                  SwiftData models and Codable API models
  ViewModels/              State and business logic for each screen
  Views/                   SwiftUI screens
  ContentView.swift        Tab bar and home screen
travel-planner-appTests/
  travel_planner_appTests/
```

## Getting started

**Requirements:** Xcode 26, iOS 26.4 or later

1. Clone the repository
   ```bash
   git clone https://github.com/natashatoul/Travel_Planer_App.git
   cd Travel_Planer_App
   ```
2. Get free API keys:
   - [OpenWeatherMap](https://openweathermap.org/api)
   - [Open Exchange Rates](https://openexchangerates.org/)
3. Create `Secrets.xcconfig` in the project root (it is gitignored). You can copy `Secrets.example.xcconfig` as a starting point:
   ```
   WEATHER_API_KEY = your_openweathermap_key
   FOREX_APP_ID = your_open_exchange_rates_app_id
   ```
4. Open `travel-planner-app.xcodeproj` in Xcode and press **Run**.

> API keys are read from `Info.plist` at runtime and never committed to the repository.

## What I learned

- Structuring a SwiftUI app with MVVM and a separate data layer
- Persisting related models (city → places) with SwiftData
- Working with several REST APIs and handling errors in async code
- Keeping secrets out of source control
