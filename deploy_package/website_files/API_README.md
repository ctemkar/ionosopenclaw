# Happy Hours Flask API

This is the Flask backend API for the Happy Hours website. It serves JSON endpoints for the frontend to consume.

## Features

- RESTful JSON API endpoints
- CORS enabled for cross-origin requests
- Filtering and search capabilities
- Health check endpoint
- Error handling

## API Endpoints

### Business Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/businesses` | Get all businesses (with optional filters) |
| GET | `/api/businesses/<id>` | Get specific business by ID |
| GET | `/api/search?q=<query>` | Search across all business fields |

### City Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/cities` | Get all cities with statistics |
| GET | `/api/cities/<name>` | Get detailed information about a city |

### Utility Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/stats` | Get overall website statistics |
| GET | `/api/health` | Health check endpoint |

## Query Parameters for `/api/businesses`

- `city`: Filter by city name (e.g., `?city=Bangkok`)
- `category`: Filter by category (e.g., `?category=Sky+Lounge`)
- `has_happy_hours`: Filter by happy hours availability (e.g., `?has_happy_hours=true`)
- `search`: Search in name, description, and address (e.g., `?search=rooftop`)
- `limit`: Limit number of results (e.g., `?limit=10`)

## Example Requests

```bash
# Get all businesses
curl http://localhost:5000/api/businesses

# Get businesses in Bangkok
curl http://localhost:5000/api/businesses?city=Bangkok

# Search for rooftop bars
curl http://localhost:5000/api/search?q=rooftop

# Get city statistics
curl http://localhost:5000/api/cities

# Get overall stats
curl http://localhost:5000/api/stats
```

## Installation and Running

1. Install dependencies:
```bash
pip install -r requirements.txt
```

2. Run the Flask app:
```bash
python app.py
```

3. The API will be available at `http://localhost:5000`

## Data Files

The API reads from these JSON files:
- `businesses_final.json` - Business data
- `cities_summary.json` - City summary data

If these files don't exist or are empty, the API will generate data from the available business data.

## Frontend Integration

To use this API from your frontend:

```javascript
// Fetch all businesses
fetch('http://localhost:5000/api/businesses')
  .then(response => response.json())
  .then(data => {
    console.log(data.businesses);
  });

// Fetch businesses in a specific city
fetch('http://localhost:5000/api/businesses?city=Bangkok')
  .then(response => response.json())
  .then(data => {
    console.log(data.businesses);
  });
```

## Note

This is the **user-side only** API. It does not handle business-side operations like adding/editing businesses, which would require authentication and a separate admin interface.