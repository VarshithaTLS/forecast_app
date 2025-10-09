require 'rails_helper'

RSpec.describe ForecastsController, type: :controller do
  let(:zip) { "10001" }
  let(:city) { "Mountain View" }
  let(:lat) { 37.3894 }
  let(:lon) { -122.0832 }
  let(:location) { { zip: zip, city: city, lat: lat, lon: lon } }

  let(:forecast_data) do
    {
      city: city,
      temperature: 25,
      high: 27,
      low: 22,
      condition: "Clear sky",
      source: "api"
    }
  end

  describe "GET #new" do
    it "renders the new template" do
      get :new
      expect(response).to render_template(:new)
    end
  end

  describe "GET #show" do
    context "when input is blank" do
      it "redirects to root with alert" do
        get :show, params: { location: "" }
        expect(response).to redirect_to(root_path)
        expect(flash[:alert]).to eq("Please enter an address or ZIP code.")
      end
    end

    context "when geocoding fails" do
      it "redirects to root with alert" do
        allow(GeocodeService).to receive(:geocode).and_return(nil)
        get :show, params: { location: "invalid city" }
        expect(response).to redirect_to(root_path)
        expect(flash[:alert]).to eq("Could not find ZIP for the given address.")
      end
    end

    context "when forecast is found" do
      before do
        allow(GeocodeService).to receive(:geocode).and_return(location)
        allow(WeatherService).to receive(:get_forecast).and_return(forecast_data)
      end

      it "renders the show template with forecast" do
        get :show, params: { location: city }
        expect(response).to render_template(:show)
      end
    end
  end
end
