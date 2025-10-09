class WeatherService
  include HTTParty
  base_uri 'https://api.openweathermap.org/data/2.5'

  def self.get_forecast(lat: nil, lon: nil, city: nil, zip:nil)
    cache_key = if zip
                  "forecast_#{zip}"
                elsif city
                  "forecast_#{city.downcase.strip}"
                elsif lat && lon
                  "forecast_#{lat}_#{lon}"
                else
                  return nil
                end
    # Reads from cache
    forecast = Rails.cache.read(cache_key)
    if forecast
      forecast[:source] = "cache" # If key present source value is changed in response
      return forecast
    end
    # method call to get weather information
    data = fetch_from_api(zip: zip, lat: lat, lon: lon, city: city)
    return nil unless data
    forecast = {
      city: data["name"],
      temperature: data.dig("main", "temp")&.round(1),
      high: data.dig("main", "temp_max")&.round(1),
      low: data.dig("main", "temp_min")&.round(1),
      condition: data.dig("weather", 0, "description")&.capitalize,
      source: "api"
    }
    # Value written to cache with expiry of 30 mins
    Rails.cache.write(cache_key, forecast, expires_in: 30.minutes)
    forecast
  end

  # Fetch weather information from api
  def self.fetch_from_api(zip: nil, lat: nil, lon: nil, city: nil)
    query = { units: "metric", appid: OPENWEATHER_API_KEY }
    if zip
      query[:zip] = zip
    elsif lat && lon
      query[:lat] = lat
      query[:lon] = lon
    elsif city
      query[:q] = city
    else
      return nil
    end
    response = get("/weather", query: query)
    return nil unless response.success?
    response.parsed_response
  rescue StandardError => e
    Rails.logger.error("Weather API error: #{e.message}")
    nil
  end
      
end