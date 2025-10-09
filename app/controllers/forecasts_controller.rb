class ForecastsController < ApplicationController
  def new
  end

  def show
    input = params[:location]

    if input.blank?
      redirect_to root_path, alert: "Please enter an address or ZIP code."
      return
    end

    # Determine location (either directly extract ZIP or trigger api to geocoding)
    location = GeocodeService.geocode(input)
    if location.blank?
      redirect_to root_path, alert: "Could not find ZIP for the given address."
      return
    end

    # Fetch weather info (with caching)
    forecast = WeatherService.get_forecast(
      lat: location[:lat],
      lon: location[:lon],
      city: location[:city],
      zip: location[:zip]
    )
    if forecast.nil?
      # Pass an error message to the view
      render :show, locals: { forecast: forecast, error_message: "Weather not found for '#{input}'. Try again with a valid address." }
    else
      render :show, locals: { forecast: forecast, error_message: nil }
    end
  end
end
