# Driver Domain Service

A Rails API for managing driver information with auto-generated driving licence numbers.

## Features

- CRUD operations for drivers
- Auto-generated driving licence numbers based on personal data
- Comprehensive validations for driver information
- Age restrictions (17-100 years old)
- Automatic licence number regeneration when personal data changes

## Setup

### Prerequisites

- Ruby 3.0+ 
- Rails 8.1+
- SQLite3

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/driver-domain-service.git
cd driver-domain-service
```

2. Install dependencies:
```bash
bundle install
```

3. Setup the database:
```bash
rails db:create
rails db:migrate
```

4. Start the server:
```bash
rails server
```

The API will be available at `http://localhost:3000`

## API Endpoints

### Base URL
```
http://localhost:3000/api/v1
```

### Driver Attributes

- `first_names` (string, required, max 32 chars, letters/spaces/hyphens/apostrophes only)
- `last_name` (string, required, max 32 chars, letters/spaces/hyphens/apostrophes only)  
- `date_of_birth` (date, required, YYYY-MM-DD format, age 17-100)
- `driving_licence_type` (string, required, "Full" or "Provisional")
- `driving_licence_number` (string, auto-generated if not provided)

## API Usage Examples

### 1. Get All Drivers
```bash
curl -X GET http://localhost:3000/api/v1/drivers
```

**Response:**
```json
[
  {
    "id": 1,
    "first_names": "John",
    "last_name": "Smith",
    "date_of_birth": "1990-04-10",
    "driving_licence_type": "Full",
    "driving_licence_number": "SMIT0410JOAB",
    "created_at": "2026-04-12T10:30:00.000Z",
    "updated_at": "2026-04-12T10:30:00.000Z"
  }
]
```

### 2. Get Single Driver
```bash
curl -X GET http://localhost:3000/api/v1/drivers/SMIT0410JOAB
```

### 3. Create New Driver
```bash
curl -X POST http://localhost:3000/api/v1/drivers \
  -H "Content-Type: application/json" \
  -d '{
    "driver": {
      "first_names": "John",
      "last_name": "Smith",
      "date_of_birth": "1990-04-10",
      "driving_licence_type": "Full"
    }
  }'
```

**Response:**
```json
{
  "id": 1,
  "first_names": "John",
  "last_name": "Smith",
  "date_of_birth": "1990-04-10",
  "driving_licence_type": "Full",
  "driving_licence_number": "SMIT0410JOAB",
  "created_at": "2026-04-12T10:30:00.000Z",
  "updated_at": "2026-04-12T10:30:00.000Z"
}
```

### 4. Update Driver
```bash
curl -X PUT http://localhost:3000/api/v1/drivers/SMIT0410JOAB \
  -H "Content-Type: application/json" \
  -d '{
    "driver": {
      "first_names": "Jane",
      "last_name": "Johnson",
      "driving_licence_type": "Provisional"
    }
  }'
```

**Note:** When personal data (names/date of birth) changes, the driving licence number is automatically regenerated.

### 5. Delete Driver
```bash
curl -X DELETE http://localhost:3000/api/v1/drivers/SMIT0410JOAB
```

**Response:** 204 No Content

## Driving Licence Number Format

Auto-generated licence numbers follow the format: `LLLL DD DD LL LL`

- **LLLL**: First 4 letters of last name (padded with X if needed)
- **DD**: Month of birth (zero-padded)
- **DD**: Day of birth (zero-padded)  
- **LL**: First 2 letters of first names (padded with X if needed)
- **LL**: Random letters for uniqueness

**Example:** 
- Name: John Smith
- DOB: 1990-04-10
- Generated: `SMIT0410JOAB`

## Validation Rules

### First Names & Last Name
- Required
- Maximum 32 characters
- Must contain at least one alphabetic character
- Only letters, spaces, hyphens, and apostrophes allowed

### Date of Birth
- Required
- YYYY-MM-DD format with zero padding
- Age must be between 17 and 100 years old

### Driving Licence Type
- Required
- Must be either "Full" or "Provisional"

### Driving Licence Number
- Auto-generated if not provided
- Must match personal data format
- Must be unique

## Error Responses

### Validation Errors (422 Unprocessable Content)
```json
{
  "first_names": ["First names are required"],
  "date_of_birth": ["must be at least 17 years old"],
  "driving_licence_type": ["Must be either Full or Provisional"]
}
```

### Not Found (404)
```json
{
  "error": "Record not found"
}
```

## Testing

Run the test suite:
```bash
# Install RSpec (if not already installed)
bundle install

# Run all tests
bundle exec rspec

# Run specific tests
bundle exec rspec spec/models/driver_spec.rb
bundle exec rspec spec/requests/api/v1/drivers_spec.rb
```

## Development

### Rails Console
```bash
rails console

# Create a driver
Driver.create!(
  first_names: "John",
  last_name: "Smith", 
  date_of_birth: "1990-04-10",
  driving_licence_type: "Full"
)

# View all drivers
Driver.all
```

### Database Operations
```bash
# Reset database
rails db:reset

# Run migrations
rails db:migrate

# Check migration status
rails db:migrate:status
```

## Health Check

Check if the API is running:
```bash
curl http://localhost:3000/up
```

## Project Structure

```
├── app/
│   ├── controllers/api/v1/
│   │   └── drivers_controller.rb
│   └── models/
│       └── driver.rb
├── config/
│   └── routes.rb
├── db/
│   └── migrate/
├── spec/
│   ├── factories/
│   ├── models/
│   └── requests/
└── README.md
```