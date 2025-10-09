# README

Weather Forecast App
    A simple Ruby on Rails app that fetches and displays current weather information based on a user-provided location (ZIP code or address). Forecasts are cached for 30 minutes to improve performance.

Features
    Accepts ZIP code or address as input.
    Fetches weather data (temperature, high/low, condition) via OpenWeatherMap API.
    Geocodes addresses to ZIP, latitude, and longitude using Geoapify API.
    Caches forecasts for 30 minutes; indicates if data is from cache or API.
    Simple HTML interface for displaying forecasts.

Clone the repo:
    git clone <repository-url>
    cd forecast_app

Install dependencies:
    bundle install

Set API keys in config/initializers/constants.rb file:
    OPENWEATHER_API_KEY=your_openweathermap_api_key
    GEOAPIFY_API_KEY=your_geoapify_api_key


Start the Rails server:
    rails server

Visit http://localhost:3000 and enter a location to see the forecast.

Testing
    Uses RSpec for unit tests on services (WeatherService, GeocodeService) and ForecastConroller.

Run tests:
    bundle exec rspec

Design
    Service objects handle API calls.
    Controller handles input and passes data to views.
    Caching implemented via Rails.cache.

APIs Used
    OpenWeatherMap – current weather data.
    Geoapify – geocoding addresses to lat/lon and ZIP.
