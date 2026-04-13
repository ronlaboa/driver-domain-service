require 'rails_helper'
require_relative 'shared_context'

RSpec.describe 'PUT/PATCH /api/v1/drivers/:driving_licence_number', type: :request do
  include_context 'driver API setup'

  let(:driver) { create(:driver) }

  describe 'PUT /api/v1/drivers/:driving_licence_number' do
    context 'with valid parameters' do
      let(:new_attributes) do
        {
          first_names: 'Jane',
          last_name: 'Johnson',
          date_of_birth: '1985-06-15',
          driving_licence_type: 'Provisional'
        }
      end

      it 'updates the driver' do
        put "/api/v1/drivers/#{driver.driving_licence_number}", params: { driver: new_attributes }

        expect(response).to have_http_status(:ok)
        driver.reload
        expect(driver.first_names).to eq('Jane')
        expect(driver.last_name).to eq('Johnson')
        expect(driver.driving_licence_type).to eq('Provisional')
      end

      it 'returns the updated driver' do
        put "/api/v1/drivers/#{driver.driving_licence_number}", params: { driver: new_attributes }

        json_response = JSON.parse(response.body)
        expect(json_response['first_names']).to eq('Jane')
        expect(json_response['last_name']).to eq('Johnson')
      end

      it 'returns only essential driver data' do
        put "/api/v1/drivers/#{driver.driving_licence_number}", params: { driver: new_attributes }

        json_response = JSON.parse(response.body)
        expect(json_response.keys).to contain_exactly(
          'driving_licence_number', 'first_names', 'last_name', 
          'date_of_birth', 'driving_licence_type'
        )
      end

      it 'regenerates driving licence number when personal data changes' do
        original_licence = driver.driving_licence_number
        
        put "/api/v1/drivers/#{driver.driving_licence_number}", params: { driver: new_attributes }
        
        driver.reload
        new_licence = driver.driving_licence_number
        
        expect(new_licence).not_to eq(original_licence)
        expect(new_licence[0..3]).to eq('JOHN')  # Johnson
        expect(new_licence[4..5]).to eq('06')    # June
        expect(new_licence[6..7]).to eq('15')    # 15th
        expect(new_licence[8..9]).to eq('JA')    # Jane
      end

      it 'keeps same licence number when only licence type changes' do
        original_licence = driver.driving_licence_number
        simple_update = { driving_licence_type: 'Provisional' }
        
        put "/api/v1/drivers/#{driver.driving_licence_number}", params: { driver: simple_update }

        expect(response).to have_http_status(:ok)
        driver.reload
        expect(driver.driving_licence_type).to eq('Provisional')
        expect(driver.driving_licence_number).to eq(original_licence)
      end
    end

    context 'with invalid parameters' do
      let(:invalid_update_attributes) do
        {
          first_names: '',
          driving_licence_type: 'Invalid'
        }
      end

      it 'returns validation errors' do
        put "/api/v1/drivers/#{driver.driving_licence_number}", params: { driver: invalid_update_attributes }

        expect(response).to have_http_status(:unprocessable_content)
        json_response = JSON.parse(response.body)
        expect(json_response['first_names']).to include('First names must be present')
        expect(json_response['driving_licence_type']).to include('driving licence type must be full or provisional')
      end

      it 'does not update the driver' do
        original_name = driver.first_names
        put "/api/v1/drivers/#{driver.driving_licence_number}", params: { driver: invalid_update_attributes }

        driver.reload
        expect(driver.first_names).to eq(original_name)
      end
    end

    it 'returns 404 when driver not found' do
      put '/api/v1/drivers/INVALID123', params: { driver: valid_attributes }

      expect(response).to have_http_status(:not_found)
    end
  end

  describe 'PATCH /api/v1/drivers/:driving_licence_number' do
    it 'works the same as PUT' do
      new_attributes = { first_names: 'Jane' }
      
      patch "/api/v1/drivers/#{driver.driving_licence_number}", params: { driver: new_attributes }

      expect(response).to have_http_status(:ok)
      driver.reload
      expect(driver.first_names).to eq('Jane')
    end
  end
end