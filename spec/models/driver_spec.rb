require 'rails_helper'

RSpec.describe Driver, type: :model do
  describe 'validations' do
    context 'first_names' do
      it 'is required' do
        driver = build(:driver, first_names: nil)
        expect(driver).not_to be_valid
        expect(driver.errors[:first_names]).to include('First names must be present')
      end

      it 'cannot exceed 32 characters' do
        driver = build(:driver, first_names: 'a' * 33)
        expect(driver).not_to be_valid
        expect(driver.errors[:first_names]).to include('First names over 32 characters')
      end

      it 'must contain at least one alphabetic character' do
        driver = build(:driver, first_names: '123')
        expect(driver).not_to be_valid
        expect(driver.errors[:first_names]).to include('must contain at least one alphabetic character and only letters, spaces, hyphens, and apostrophes')
      end

      it 'allows valid names with special characters' do
        valid_names = ['John', 'Mary-Jane', "O'Connor", 'Jean Pierre']
        valid_names.each do |name|
          driver = build(:driver, first_names: name)
          expect(driver).to be_valid, "#{name} should be valid"
        end
      end
    end

    context 'last_name' do
      it 'is required' do
        driver = build(:driver, last_name: nil)
        expect(driver).not_to be_valid
        expect(driver.errors[:last_name]).to include('Last name must be present')
      end

      it 'cannot exceed 32 characters' do
        driver = build(:driver, last_name: 'a' * 33)
        expect(driver).not_to be_valid
        expect(driver.errors[:last_name]).to include('Last name is over 32 characters')
      end

      it 'allows valid names with special characters' do
        driver = create(:driver, :with_hyphenated_name)
        expect(driver).to be_valid
      end
    end

    context 'date_of_birth' do
      it 'is required' do
        driver = build(:driver, date_of_birth: nil)
        expect(driver).not_to be_valid
        expect(driver.errors[:date_of_birth]).to include('Date of birth must be present')
      end

      it 'rejects age under 17' do
        driver = build(:driver, :underage)
        expect(driver).not_to be_valid
        expect(driver.errors[:date_of_birth]).to include('must be at least 17 years old')
      end

      it 'rejects age over 100' do
        driver = build(:driver, :too_old)
        expect(driver).not_to be_valid
        expect(driver.errors[:date_of_birth]).to include('cannot be older than 100 years')
      end

      it 'accepts valid age' do
        driver = build(:driver, :young_driver)
        expect(driver).to be_valid
      end
    end

    context 'driving_licence_type' do
      it 'is required' do
        driver = build(:driver, driving_licence_type: nil)
        expect(driver).not_to be_valid
        expect(driver.errors[:driving_licence_type]).to include('Driving licence type must be present')
      end

      it 'must be Full or Provisional' do
        driver = build(:driver, driving_licence_type: 'Invalid')
        expect(driver).not_to be_valid
        expect(driver.errors[:driving_licence_type]).to include('driving licence type must be full or provisional')
      end

      it 'accepts Full licence' do
        driver = build(:driver, driving_licence_type: 'Full')
        expect(driver).to be_valid
      end

      it 'accepts Provisional licence' do
        driver = build(:driver, :provisional)
        expect(driver).to be_valid
      end
    end
  end

  describe 'driving licence number generation' do
    it 'generates licence number automatically when not provided' do
      driver = create(:driver)

      expect(driver.driving_licence_number).not_to be_nil
      expect(driver.driving_licence_number).to match(/\A[A-Z]{4}\d{2}\d{2}[A-Z]{4}\z/)
    end

    it 'generates correct format based on personal data' do
      driver = create(:driver,
        first_names: 'John',
        last_name: 'Smith',
        date_of_birth: '1990-04-10'
      )

      licence = driver.driving_licence_number
      expect(licence[0..3]).to eq('SMIT')  # Last name
      expect(licence[4..5]).to eq('04')    # Month
      expect(licence[6..7]).to eq('10')    # Day
      expect(licence[8..9]).to eq('JO')    # First names
    end

    it 'pads short names with X' do
      driver = create(:driver, :with_short_names)

      licence = driver.driving_licence_number
      expect(licence[0..3]).to eq('LIXX')  # Last name padded
      expect(licence[8..9]).to eq('JO')    # First names (no padding needed)
    end

    it 'ensures uniqueness' do
      # Create first driver
      driver1 = create(:driver,
        first_names: 'John',
        last_name: 'Smith',
        date_of_birth: '1990-04-10'
      )

      # Create second driver with same data
      driver2 = create(:driver,
        first_names: 'John',
        last_name: 'Smith',
        date_of_birth: '1990-04-10'
      )

      expect(driver1.driving_licence_number).not_to eq(driver2.driving_licence_number)
    end

    it 'does not override provided licence number' do
      custom_licence = 'SMIT0410JOAB'
      driver = create(:driver,
        first_names: 'John',
        last_name: 'Smith',
        date_of_birth: '1990-04-10',  # Match the licence number date
        driving_licence_number: custom_licence
      )

      expect(driver.driving_licence_number).to eq(custom_licence)
    end
  end

  describe 'driving licence number validation' do
    it 'validates name part matches last name' do
      driver = build(:driver,
        first_names: 'John',
        last_name: 'Smith',
        date_of_birth: '1990-04-10',
        driving_licence_number: 'WRON0410JOAB'  # Wrong name part but correct format
      )

      expect(driver).not_to be_valid
      expect(driver.errors[:driving_licence_number]).to include("name part doesn't match last name")
    end

    it 'validates month matches date of birth' do
      driver = build(:driver,
        first_names: 'John',
        last_name: 'Smith',
        date_of_birth: '1990-04-10',
        driving_licence_number: 'SMIT0510JOAB'  # Wrong month (05 instead of 04)
      )

      expect(driver).not_to be_valid
      expect(driver.errors[:driving_licence_number]).to include("month doesn't match date of birth")
    end

    it 'validates day matches date of birth' do
      driver = build(:driver,
        first_names: 'John',
        last_name: 'Smith',
        date_of_birth: '1990-04-10',
        driving_licence_number: 'SMIT0415JOAB'  # Wrong day (15 instead of 10)
      )

      expect(driver).not_to be_valid
      expect(driver.errors[:driving_licence_number]).to include("day doesn't match date of birth")
    end

    it 'validates first name part matches first names' do
      driver = build(:driver,
        first_names: 'John',
        last_name: 'Smith',
        date_of_birth: '1990-04-10',
        driving_licence_number: 'SMIT0410XXAB'  # Wrong first name part (XX instead of JO)
      )

      expect(driver).not_to be_valid
      expect(driver.errors[:driving_licence_number]).to include("first name part doesn't match first names")
    end

    it 'accepts valid licence number format' do
      driver = build(:driver,
        first_names: 'John',
        last_name: 'Smith',
        date_of_birth: '1990-04-10',
        driving_licence_number: 'SMIT0410JOAB'
      )

      expect(driver).to be_valid
    end
  end
end
