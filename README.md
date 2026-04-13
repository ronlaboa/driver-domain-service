# Driver Domain Service

An api created in ruby on rails to create driver records

### Installation

# Setup
# to setup run the following commands

`bundle install`  
`rails db:create`  
`rails db:migrate`  
`rails server`  


APi base url `http://localhost:3000`

to get all drivers run the following command

curl -X GET http://localhost:3000/api/v1/drivers


the response should return an array of drivers
```
[
  {
    "first_names": "John",
    "last_name": "Smith",
    "date_of_birth": "1990-04-10",
    "driving_licence_type": "Full",
    "driving_licence_number": "SMIT0410JOAB",
  }
]
```

to get a single driver record

curl -X GET http://localhost:3000/api/v1/drivers/SMIT0410JOAB


to create a new driver record
```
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

the response will return a single driver record
```
{
  "first_names": "John",
  "last_name": "Smith",
  "date_of_birth": "1990-04-10",
  "driving_licence_type": "Full",
  "driving_licence_number": "SMIT0410JOAB",
}
```

to update a driver 

```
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

When personal data (names/date of birth) changes, the driving licence number is automatically regenerated.

to delete a driver
```bash
curl -X DELETE http://localhost:3000/api/v1/drivers/SMIT0410JOAB
```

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

## Testing

Run the test suite:

`bundle exec rspec`