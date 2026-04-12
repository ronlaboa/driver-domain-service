require 'rails_helper'

RSpec.shared_context 'driver API setup' do
  let(:valid_attributes) do
    {
      first_names: 'John',
      last_name: 'Smith',
      date_of_birth: '1990-04-10',
      driving_licence_type: 'Full'
    }
  end

  let(:invalid_attributes) do
    {
      first_names: '',
      last_name: '',
      date_of_birth: '',
      driving_licence_type: 'Invalid'
    }
  end
end