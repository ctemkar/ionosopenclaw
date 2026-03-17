# Happy Hours Website - Preview

## 🎯 Website URL
http://localhost:8080 (when server is running)

## 🎨 Design & Layout

### Header Section
- **Logo**: "HappyHours" with cocktail icon 🍸
- **City Selector**: Dropdown to choose "All Cities", "Bangkok", or "Mumbai"
- **Navigation**: Clean, dark theme with gradient background

### Hero Section
- **Main Heading**: "Discover the Best Happy Hours"
- **Description**: "Find bars, restaurants, and lounges with amazing happy hour deals in Bangkok and Mumbai"
- **Search Box**: Input field with search button

### Statistics Dashboard
Four stat cards showing:
1. **Total Venues**: 8 businesses
2. **Venues in Bangkok**: 5 businesses
3. **Venues in Mumbai**: 3 businesses
4. **Happy Hour Deals**: 8 deals available

### Main Content Area
**Two-column layout on desktop**:
- **Left Column (70%)**: Interactive map showing business locations
- **Right Column (30%)**: Scrollable business cards

### Business Cards Include:
- Business image with category badge
- Name and star rating
- Address with map pin icon
- Business hours section (regular + happy hours)
- Phone number and "View Details" button

### Footer Section
- Company information
- Quick links
- Contact details
- Social media icons

## 🗺️ Map Features
- Interactive Leaflet.js map
- Color-coded markers for businesses
- Click markers to see popup with business info
- Auto-centers based on selected city
- User location detection (with permission)

## 🔍 Filtering & Search
1. **City Filter**: Instantly shows only businesses in selected city
2. **Search**: Find businesses by name, category, or address
3. **Geolocation**: Auto-detects your location and suggests nearest city

## 📱 Responsive Design
- Works perfectly on mobile, tablet, and desktop
- Stacked layout on mobile devices
- Touch-friendly buttons and controls

## 🏢 Sample Businesses Included

### Bangkok (5 businesses):
1. **Axis & Spin Sky Lounge & Bar** - Upscale rooftop lounge
2. **Brewski Rooftop Bar** - Craft beer rooftop with live music
3. **Dry Wave Cocktail Studio** - Artisanal cocktail bar
4. **Sky Bar at Lebua** - World-famous rooftop bar
5. **TEP Bar - Cultural Bar** - Traditional Thai cultural bar

### Mumbai (3 businesses):
1. **Bombay Cocktail Bar – Andheri West** - Modern cocktail bar
2. **Aer Rooftop Bar – Four Seasons Hotel** - Luxury rooftop bar
3. **Opium Bar** - Trendy bar with Asian fusion cuisine

## 💡 Interactive Features
1. **Click Business Card** → Highlights on map and shows details
2. **Click Map Marker** → Highlights corresponding business card
3. **View Details Button** → Opens modal with complete business info
4. **City Selection** → Filters both map and cards instantly
5. **Search** → Real-time filtering of results

## 🎯 Key Functionality
- **Real-time filtering** by city
- **Interactive map** with business locations
- **Detailed business information** in modal popups
- **Statistics dashboard** with live counts
- **Responsive design** for all devices
- **Geolocation support** for personalized experience

## 🚀 How to Use
1. Select a city from dropdown (or leave as "All Cities")
2. Browse businesses on map or in cards list
3. Click any business to see details
4. Use search to find specific venues
5. Allow location access for personalized experience

## 🔧 Technology Used
- **Frontend**: HTML5, CSS3, JavaScript (ES6)
- **Mapping**: Leaflet.js
- **Icons**: Font Awesome
- **Fonts**: Google Fonts (Poppins, Montserrat)
- **Design**: Custom CSS with CSS variables

## 📊 Data Structure
Each business has:
- ID, name, description
- Address, coordinates (lat/lng)
- Category, city, country
- Opening hours, happy hour timings
- Contact information (phone)
- Offers, payment methods, rating
- Image URL

## 🎨 Color Scheme
- **Primary**: #FF6B6B (Coral red)
- **Secondary**: #4ECDC4 (Turquoise)
- **Dark**: #2C3E50 (Dark blue)
- **Light**: #F7F9FC (Light gray)
- **Accent**: #FFD166 (Yellow)

## ✅ Ready for Production
The website is fully functional and ready for:
1. Connecting to real database
2. Adding user authentication
3. Implementing booking system
4. Adding review/rating system
5. Integrating payment gateway
6. Admin dashboard for business owners

## 🔗 Access Instructions
1. Make sure Python is installed
2. Run: `python3 serve.py` in the happy-hours-project directory
3. Open: http://localhost:8080 in your browser
4. Explore the Happy Hours website!