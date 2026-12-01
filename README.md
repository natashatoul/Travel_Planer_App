
# Travel Planner App

An iOS app for planning trips and recording memories in one place: find cities and places of interest, check weather and local info, and keep a travel journal with photos.


## Screenshots
<p align="center"> <img src="docs/screenshots/home.png" width="150" al t="Travel Planner home screen" /> <img src="docs/screenshots/about_Paris.png" width="150" alt="About Paris screen" /> <img src="docs/screenshots/fav_places.png" width="150" alt="Favorite places screen" /> <img src="docs/screenshots/Paris_favorite.png" width="150" alt="City favorite places screen" /> <img src="docs/screenshots/search.png" width="150" alt="Search screen" /> <img src="docs/screenshots/notebook.png" width="150" alt="Notebook screen" /> </p>
 
## Features
Find and save cities
Search for any city worldwide on the map (MapKit)
Save cities to My Trips with a heart and remove them again

Plan a city trip
Discover suggested places of interest around the city
Search for specific landmarks, museums and parks
Save places to a per-city itinerary and view them as a list

About the city
Photo, local time and short summary from Wikipedia
Current weather: temperature, feels-like, humidity and wind (OpenWeatherMap)
Exchange rate between EUR and GBP (Open Exchange Rates)

Budget planner
Enter flights, hotel per night, entry tickets, food and travel, days and people
Pick a currency and fetch the live rate against GBP
Save several budget quotes and review or delete them later

Travel Journal
Write and edit notes with optional photos stored on disk, organize entries by category (*Journal*, *Ideas*, *Food*, *Important*), pin important notes to the top, and search across notes or cities.

## Tech stack
Area	       Technology
UI	                SwiftUI, MapKit
Architecture	MVVM with a data-controller layer
Persistence	SwiftData
Concurrency	async/await, @MainActor
Networking	URLSession, Codable
APIs	        OpenWeatherMap, Wikipedia REST, Open Exchange Rates, MapKit Local Search
## Project structure
```swift
Secrets.swift              Reads API keys from Info.plist at runtime
travel-planner-app/
  Data/
    apis/                  Network services (weather, Wikipedia, forex)
    ModelControllers/      SwiftData access (locations, budgets)
  Models/                  SwiftData models and Codable API models
  ViewModels/              State and business logic for each screen
  Views/                   SwiftUI screens
  ContentView.swift        Tab bar and home screen
```
## Getting started

**Requirements:** Xcode 26, iOS 26.4 or later

## Clone the repository
bash
git clone https://github.com/natashatoul/Travel_Planer_App.git
cd <repo-name>
Get free API keys:
OpenWeatherMap
Open Exchange Rates
Create Secrets.xcconfig in the project root (it is gitignored):
WEATHER_API_KEY = your_openweathermap_key
FOREX_APP_ID = your_open_exchange_rates_app_id

You can copy Secrets.example.xcconfig as a starting point. 4. Open the project in Xcode and press Run.

API keys are read from Info.plist at runtime and never committed to the repository.

## What I learned
Structuring a SwiftUI app with MVVM and a separate data layer
Persisting related models (city → places) with SwiftData
Working with several REST APIs and handling errors in async code
Keeping secrets out of source control
