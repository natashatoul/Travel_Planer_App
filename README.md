
# Travel Planner App

An iOS app for planning trips in one place: find cities and places of interest, check the weather and local info, and build a travel budget with live exchange rates.
## Screenshots
```html
<p align="center">
<img src="docs/screenshotrs/home.png"
       width="220"
       alt="Travel Planner home screen" />
<img src="docs/screenshotrs/about_Paris.png"
       width="220"
       alt="About Paris screen" />
<img src="docs/screenshotrs/fav_places.png"
       width="220"
       alt="Favorite places screen" />
<img src="docs/screenshotrs/Paris_favorite.png"
       width="220"
       alt="City favorite places screen" />
<img src="docs/screenshotrs/search.png"
       width="220"
       alt="Search screen" />   
</p>
```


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

Persistence
Saved cities, places and budgets are stored on the device with SwiftData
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
