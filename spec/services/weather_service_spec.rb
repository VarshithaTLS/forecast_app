require 'rails_helper'

RSpec.describe WeatherService, type: :service do
  let(:zip) { "10001" }
  let(:lat) { 37.3894 }
  let(:lon) { -122.0832 }
  let(:city) { "Mountain View" }

  let(:api_response) do
    {
      "name" => "Mountain View",
      "main" => { "temp" => 25, "temp_max" => 27, "temp_min" => 22 },
      "weather" => [{ "description" => "clear sky" }]
    }
  end

  before do
    Rails.cache.clear
  end

  describe ".fetch_from_api" do
    it "returns parsed response for valid zip" do
      allow(WeatherService).to receive(:get).and_return(double(success?: true, parsed_response: api_response))
      result = WeatherService.fetch_from_api(zip: zip)
      expect(result["name"]).to eq("Mountain View")
      expect(result["main"]["temp"]).to eq(25)
    end

    it "returns nil if API call fails" do
      allow(WeatherService).to receive(:get).and_raise(StandardError.new("API error"))
      result = WeatherService.fetch_from_api(zip: zip)
      expect(result).to be_nil
    end

    it "returns nil if all input parameters are nil" do
      allow(WeatherService).to receive(:get).and_return(double(success?: true, parsed_response: api_response))
      result = WeatherService.fetch_from_api()
      expect(result).to be_nil
    end
    
  end

  describe ".get_forecast" do
    it "returns forecast with API source when not cached" do
      allow(WeatherService).to receive(:fetch_from_api).and_return(api_response)
      forecast = WeatherService.get_forecast(zip: zip)
      expect(forecast[:city]).to eq("Mountain View")
      expect(forecast[:source]).to eq("api")
    end

    it "returns forecast with API source when lat and lon are given" do
        allow(WeatherService).to receive(:fetch_from_api).and_return(api_response)
        forecast = WeatherService.get_forecast(lat: lat, lon:lon)
        expect(forecast).not_to be_nil
    end

    it "returns forecast with API source when city is given" do
        allow(WeatherService).to receive(:fetch_from_api).and_return(api_response)
        forecast = WeatherService.get_forecast(city: city)
        expect(forecast).not_to be_nil
    end

    it "returns forecast from cache if cached" do
        allow(WeatherService).to receive(:fetch_from_api).and_return(api_response)
        # First fetch to cache it
        WeatherService.get_forecast(zip: zip)
        # Second fetch should be from cache
        forecast = WeatherService.get_forecast(zip: zip)
        expect(forecast[:source]).to eq("cache")
        expect(forecast[:city]).to eq("Mountain View")
    end

    it "returns nil for invalid input" do
      forecast = WeatherService.get_forecast
      expect(forecast).to be_nil
    end
  end
end