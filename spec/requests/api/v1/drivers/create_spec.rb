require 'rails_helper'
require_relative 'shared_context'

RSpec.describe 'POST /api/v1/drivers', type: :request do
  include_context 'driver API setup'

  describe 'POST /api/v1/drivers' do
    context 'with valid parameters' do
      it 'creates a new driver' do
        expect {
          post '/api/v1/drivers', params: { driver: valid_attributes }
        }.to change(Driver, :count).by(1)

        expect(response).to have_http_status(:created)
        json_response = JSON.parse(response.body)
        expect(json_response['first_names']).to eq('John')
        expect(json_response['driving_licence_number']).to be_present
      end

      it 'auto-generates driving licence number' do
        post '/api/v1/drivers', params: { driver: valid_attributes }

        json_response = JSON.parse(response.body)
        licence_number = json_response['driving_licence_number']
        
        expect(licence_number).to match(/\A[A-Z]{4}\d{2}\d{2}[A-Z]{4}\z/)
        expect(licence_number[0..3]).to eq('SMIT')  # Last name
        expect(licence_number[4..5]).to eq('04')    # Month
        expect(licence_number[6..7]).to eq('10')    # Day
        expect(licence_number[8..9]).to eq('JO')    # First names
      end

      it 'returns only essential driver data' do
        post '/api/v1/drivers', params: { driver: valid_attributes }

        json_response = JSON.parse(response.body)
        expect(json_response.keys).to contain_exactly(
          'driving_licence_number', 'first_names', 'last_name', 
          'date_of_birth', 'driving_licence_type'
        )
        expect(json_response).not_to have_key('id')
        expect(json_response).not_to have_key('created_at')
        expect(json_response).not_to have_key('updated_at')
      end

      it 'handles custom licence number' do
        custom_attributes = valid_attributes.merge(driving_licence_number: 'SMIT0410JOAB')
        
        post '/api/v1/drivers', params: { driver: custom_attributes }

        expect(response).to have_http_status(:created)
        json_response = JSON.parse(response.body)
        expect(json_response['driving_licence_number']).to eq('SMIT0410JOAB')
      end
    end

    context 'with invalid parameters' do
      it 'returns validation errors' do
        post '/api/v1/drivers', params: { driver: invalid_attributes }

        expect(response).to have_http_status(:unprocessable_content)
        json_response = JSON.parse(response.body)
        expect(json_response['first_names']).to include('First names must be present')
        expect(json_response['driving_licence_type']).to include('driving licence type must be full or provisional')
      end

      it 'does not create a driver' do
        expect {
          post '/api/v1/drivers', params: { driver: invalid_attributes }
        }.not_to change(Driver, :count)
      end

      it 'handles age validation errors' do
        young_driver = valid_attributes.merge(date_of_birth: 16.years.ago.to_date)
        
        post '/api/v1/drivers', params: { driver: young_driver }

        expect(response).to have_http_status(:unprocessable_content)
        json_response = JSON.parse(response.body)
        expect(json_response['date_of_birth']).to include('must be at least 17 years old')
      end
    end
  end
end