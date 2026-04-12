class Driver < ApplicationRecord

  validates :first_names, presence: { message: "First names are required" }

  validates :first_names,
            length: { maximum: 32, message: "First names cannot exceed 32 characters" },
            format: {
              with: /\A(?=.*[a-zA-Z])[a-zA-Z\s\-']+\z/,
              message: "must contain at least one alphabetic character and only letters, spaces, hyphens, and apostrophes"
            },
            if: -> { first_names.present? }


  validates :last_name, presence: { message: "Last name is required" }

  validates :last_name,
            length: { maximum: 32, message: "Last name cannot exceed 32 characters" },
            format: {
              with: /\A(?=.*[a-zA-Z])[a-zA-Z\s\-']+\z/,
              message: "must contain at least one alphabetic character and only letters, spaces, hyphens, and apostrophes"
            },
            if: -> { last_name.present? }

  validates :driving_licence_number,
            uniqueness: { message: "This driving licence number already exists" },
            format: {
              with: /\A[A-Z]{4}\d{2}\d{2}[A-Z]{4}\z/,
              message: "must be in format LLLL DD DD LL LL (4 letters, 2 digits, 2 digits, 4 letters)"
            },
            if: -> { driving_licence_number.present? }

  validate :driving_licence_format_matches_personal_data, if: -> { driving_licence_number.present? && first_names.present? && last_name.present? && date_of_birth.present? && new_record? }

  before_create :generate_licence_number, if: -> { driving_licence_number.blank? }
  before_update :regenerate_licence_number_if_personal_data_changed

  private

  def generate_licence_number
    name_part = build_name_part(last_name)
    month_part = date_of_birth.month.to_s.rjust(2, '0')
    day_part = date_of_birth.day.to_s.rjust(2, '0')
    first_name_part = build_first_name_part(first_names)
    random_part = 2.times.map { ('A'..'Z').to_a.sample }.join

    candidate = "#{name_part}#{month_part}#{day_part}#{first_name_part}#{random_part}"

    # Ensure uniqueness
    while Driver.exists?(driving_licence_number: candidate)
      random_part = 2.times.map { ('A'..'Z').to_a.sample }.join
      candidate = "#{name_part}#{month_part}#{day_part}#{first_name_part}#{random_part}"
    end

    self.driving_licence_number = candidate
  end

  def regenerate_licence_number_if_personal_data_changed
    # Check if any personal data that affects licence number has changed
    if first_names_changed? || last_name_changed? || date_of_birth_changed?
      generate_licence_number
    end
  end

  def driving_licence_format_matches_personal_data
    return unless driving_licence_number.match?(/\A[A-Z]{4}\d{2}\d{2}[A-Z]{4}\z/)

    # Extract parts from licence number
    name_part = driving_licence_number[0..3]
    month_part = driving_licence_number[4..5]
    day_part = driving_licence_number[6..7]
    first_name_part = driving_licence_number[8..9]

    # Build expected parts
    expected_name_part = build_name_part(last_name)
    expected_month = date_of_birth.month.to_s.rjust(2, '0')
    expected_day = date_of_birth.day.to_s.rjust(2, '0')
    expected_first_name_part = build_first_name_part(first_names)

    errors.add(:driving_licence_number, "name part doesn't match last name") if name_part != expected_name_part
    errors.add(:driving_licence_number, "month doesn't match date of birth") if month_part != expected_month
    errors.add(:driving_licence_number, "day doesn't match date of birth") if day_part != expected_day
    errors.add(:driving_licence_number, "first name part doesn't match first names") if first_name_part != expected_first_name_part
  end

  def build_name_part(name)
    letters = name.upcase.gsub(/[^A-Z]/, '')[0..3] || ''
    letters.ljust(4, 'X')
  end

  def build_first_name_part(names)
    letters = names.upcase.gsub(/[^A-Z]/, '')[0..1] || ''
    letters.ljust(2, 'X')
  end



  validates :date_of_birth, presence: { message: "Date of birth is required" }

  validates :date_of_birth,
            format: {
              with: /\A\d{4}-\d{2}-\d{2}\z/,
              message: "must be in YYYY-MM-DD format with zero padding"
            },
            if: -> { date_of_birth.present? }

  validate :age_within_range, if: -> { date_of_birth.present? }

  private

  def age_within_range
    return unless date_of_birth.present?

    birth_date = date_of_birth.is_a?(String) ? Date.parse(date_of_birth) : date_of_birth
    today = Date.current

    # Calculate exact age in days, then convert to years
    age_in_days = today - birth_date
    age_in_years = (age_in_days / 365.25).to_f

    if age_in_years < 17
      errors.add(:date_of_birth, "must be at least 17 years old")
    elsif age_in_years > 100
      errors.add(:date_of_birth, "cannot be older than 100 years")
    end
  end

  validates :driving_licence_type,
            presence: { message: "Driving licence type is required" },
            inclusion: {
              in: %w[Full Provisional],
              message: "Must be either Full or Provisional"
            }
end
