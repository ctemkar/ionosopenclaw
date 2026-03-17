# Happy Hours Website

A complete web application for discovering happy hour deals in Bangkok and Mumbai.

## Features

1. **Interactive Map** - Leaflet.js map showing business locations
2. **City Filter** - Dropdown to filter businesses by city (Bangkok/Mumbai)
3. **Business Cards** - Detailed cards for each venue with:
   - Business name and category
   - Address and contact information
   - Opening hours and happy hour timings
   - Special offers and payment methods
   - Ratings
4. **Search Functionality** - Search by name, category, or address
5. **Geolocation** - Detects user's location and suggests nearest city
6. **Statistics Dashboard** - Shows counts of businesses in each city
7. **Responsive Design** - Works on desktop and mobile devices

## Files Structure

- `index.html` - Main website file
- `data.js` - Sample business data
- `app.js` - Main application logic
- `README.md` - This file

## How to View the Website

### Option 1: Simple Python HTTP Server
```bash
# In the happy-hours-project directory
python3 -m http.server 8080
```
Then open: http://localhost:8080

### Option 2: Node.js HTTP Server
```bash
# Install http-server if needed
npm install -g http-server

# Run server
http-server -p 8080
```
Then open: http://localhost:8080

### Option 3: Direct File Access
Open `index.html` directly in a web browser.

## Business Data

The website includes sample data for:
- **Bangkok (5 businesses)**: Sky lounges, rooftop bars, cocktail bars
- **Mumbai (3 businesses)**: Cocktail bars, rooftop bars, lounge bars

Each business includes:
- Name and description
- Address and coordinates
- Opening hours and happy hour timings
- Contact information
- Special offers
- Payment methods accepted
- Ratings

## Features in Detail

### 1. Map Integration
- Interactive Leaflet.js map
- Business markers with popups
- Click markers to highlight corresponding business cards
- Auto-centers based on selected city

### 2. City Filtering
- Dropdown to select "All Cities", "Bangkok", or "Mumbai"
- Updates map markers and business cards in real-time
- Adjusts map view to show businesses in selected city

### 3. Business Cards
- Hover effects and animations
- Click to select and view details
- Responsive design for all screen sizes
- Scrollable container for easy browsing

### 4. Search Functionality
- Search by business name, category, or address
- Real-time filtering of results
- Clear search to return to full list

### 5. Geolocation
- Asks for user's location (with permission)
- Adds user marker to map
- Determines closest city (Bangkok or Mumbai)
- Can auto-select city based on location

### 6. Statistics
- Total businesses count
- Bangkok businesses count
- Mumbai businesses count
- Businesses with happy hours count

## Technology Stack

- **HTML5** - Structure
- **CSS3** - Styling with custom variables and responsive design
- **JavaScript (ES6)** - Interactive functionality
- **Leaflet.js** - Map library
- **Font Awesome** - Icons
- **Google Fonts** - Typography

## Customization

To add more businesses, edit `data.js` and add to the `businesses` array.

To change styling, edit the CSS in `index.html`.

To modify functionality, edit `app.js`.

## Next Steps

1. Connect to real database (MySQL/PostgreSQL)
2. Add user authentication
3. Implement reviews and ratings
4. Add booking/reservation system
5. Integrate with payment gateways
6. Add admin dashboard for business owners
7. Implement real-time updates for happy hour deals

## License

This project is for demonstration purposes.