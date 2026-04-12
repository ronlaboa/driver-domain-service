require 'rails_helper'
require_relative 'shared_context'

RSpec.describe 'GET /api/v1/drivers', type: :request do
  include_context 'driver API setup'

  describe 'GET /api/v1/drivers' do
    it 'returns all drivers' do
      driver1 = create(:driver)
      driver2 = create(:driver, first_names: 'Jane', last_name: 'Doe')

      get '/api/v1/drivers'

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).size).to eq(2)
    end

    it 'returns empty array when no drivers exist' do
      get '/api/v1/drivers'

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)).to eq([])
    end

    it 'returns only essential driver data' do
      driver = create(:driver)

      get '/api/v1/drivers'

      json_response = JSON.parse(response.body).first
      expect(json_response.keys).to contain_exactly(
        'driving_licence_number', 'first_names', 'last_name', 
        'date_of_birth', 'driving_licence_type'
      )
      expect(json_response).not_to have_key('id')
      expect(json_response).not_to have_key('created_at')
      expect(json_response).not_to have_key('updated_at')
    end
  end

  describe 'GET /api/v1/drivers/:driving_licence_number' do
    let(:driver) { create(:driver) }

    it 'returns the driver' do
      get "/api/v1/drivers/#{driver.driving_licence_number}"

      expect(response).to have_http_status(:ok)
      json_response = JSON.parse(response.body)
      expect(json_response['first_names']).to eq(driver.first_names)
      expect(json_response['driving_licence_number']).to eq(driver.driving_licence_number)
    end

    it 'returns only essential driver data' do
      get "/api/v1/drivers/#{driver.driving_licence_number}"

      json_response = JSON.parse(response.body)
      expect(json_response.keys).to contain_exactly(
        'driving_licence_number', 'first_names', 'last_name', 
        'date_of_birth', 'driving_licence_type'
      )
    end

    it 'returns 404 when driver not found' do
      get '/api/v1/drivers/INVALID123'

      expect(response).to have_http_status(:not_found)
      json_response = JSON.parse(response.body)
      expect(json_response['error']).to eq('Driver not found')
    end
  end
end