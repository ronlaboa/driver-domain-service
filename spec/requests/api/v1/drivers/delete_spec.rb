require 'rails_helper'
require_relative 'shared_context'

RSpec.describe 'DELETE /api/v1/drivers/:driving_licence_number', type: :request do
  include_context 'driver API setup'

  describe 'DELETE /api/v1/drivers/:driving_licence_number' do
    let!(:driver) { create(:driver) }

    it 'deletes the driver' do
      expect {
        delete "/api/v1/drivers/#{driver.driving_licence_number}"
      }.to change(Driver, :count).by(-1)

      expect(response).to have_http_status(:no_content)
      expect(response.body).to be_empty
    end

    it 'returns 404 when driver not found' do
      delete '/api/v1/drivers/INVALID123'

      expect(response).to have_http_status(:not_found)
      json_response = JSON.parse(response.body)
      expect(json_response['error']).to eq('Driver not found')
    end

    it 'actually removes the driver from database' do
      licence_number = driver.driving_licence_number
      delete "/api/v1/drivers/#{licence_number}"

      expect(Driver.find_by(driving_licence_number: licence_number)).to be_nil
    end

    it 'allows deletion of driver with special characters in name' do
      special_driver = create(:driver, :with_hyphenated_name)
      
      expect {
        delete "/api/v1/drivers/#{special_driver.driving_licence_number}"
      }.to change(Driver, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end

    context 'when multiple drivers exist' do
      let!(:driver2) { create(:driver, first_names: 'Jane', last_name: 'Doe') }

      it 'only deletes the specified driver' do
        delete "/api/v1/drivers/#{driver.driving_licence_number}"

        expect(response).to have_http_status(:no_content)
        expect(Driver.find_by(driving_licence_number: driver2.driving_licence_number)).to be_present
        expect(Driver.count).to eq(1)
      end
    end
  end
end