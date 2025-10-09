class GeocodeService
  include HTTParty
  BASE_URL = "https://api.geoapify.com/v1/geocode/search"

  def self.geocode(input)
    # Check if zipcode is given as input
    if input.match?(/\b\d{5}\b/)
        return { zip: input[/\b\d{5}\b/] }
    end
    # Trigger api to get details of address
    response = get("#{BASE_URL}", query: { text: input, apiKey: GEOAPIFY_API_KEY })
    # Return nil if api fails i.e., if address cannot be extracted
    unless response.success?
      Rails.logger.error("Geoapify API Error: #{response.code} - #{response.message}")
      return nil
    end
    # Parse the results
    data = response.parsed_response
    first_result = data.dig("features", 0, "properties")
    geometry = data.dig("features", 0, "geometry")
    {
      zip: first_result["postcode"] || first_result["postal_code"],
      city: first_result["city"],
      lat: geometry["coordinates"][1],
      lon: geometry["coordinates"][0]
    }
  rescue StandardError => e
    Rails.logger.error("GeocodeService Error: #{e.message}")
    nil
  end
end
