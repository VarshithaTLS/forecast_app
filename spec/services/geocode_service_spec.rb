require 'rails_helper'

RSpec.describe GeocodeService, type: :service do
  let(:zip) { "10001" }
  let(:city_name) { "Mountain View" }
  let(:api_response) do
    {
      "features" => [
        {
          "properties" => {
            "postcode" => "94043",
            "city" => "Mountain View"
          },
          "geometry" => {
            "coordinates" => [-122.0832101, 37.3893889]
          }
        }
      ]
    }
  end

  describe ".geocode" do
   
    context "when input is already a ZIP code" do
      it "returns the zip" do
        result = GeocodeService.geocode(zip)
        expect(result[:zip]).to eq(zip)
        expect(result[:city]).to be_nil
        expect(result[:lat]).to be_nil
        expect(result[:lon]).to be_nil
      end
    end

    context "when input is a city/address" do
      it "returns zip, city, lat, lon from API" do
        allow(GeocodeService).to receive(:get).and_return(double(success?: true, parsed_response: api_response))
        result = GeocodeService.geocode(city_name)
        expect(result[:zip]).to eq("94043")
        expect(result[:city]).to eq("Mountain View")
        expect(result[:lat]).to eq(37.3893889)
        expect(result[:lon]).to eq(-122.0832101)
      end

      it "returns nil if API call fails" do
        allow(GeocodeService).to receive(:get).and_raise(StandardError.new("API error"))
        result = GeocodeService.geocode(city_name)
        expect(result).to be_nil
      end

      it "returns nil if API returns non-success response" do
        allow(GeocodeService).to receive(:get).and_return(double(success?: false, code: 500, message: "Server error"))
        result = GeocodeService.geocode(city_name)
        expect(result).to be_nil
      end
    end
  end
end