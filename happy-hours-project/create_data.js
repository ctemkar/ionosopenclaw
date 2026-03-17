// This script creates a sample data file for the Happy Hours website
// In a real implementation, this would be generated from the SQL database

const businesses = [
    {
        "id": "00e12267-9822-4d32-8bc8-5d1925f90b12",
        "name": "Axis & Spin Sky Lounge & Bar",
        "description": "Upscale rooftop lounge with panoramic city views",
        "address": "The Continent Hotel, Sukhumvit, Bangkok",
        "category": "Sky Lounge",
        "city": "Bangkok",
        "country": "Thailand",
        "image_link": "https://customercallsapp.com/prod/customercallsapp/business_images/axis_and_spin_lounge_bar.jpg",
        "open_hours": "5:00 PM–2:00 AM",
        "happy_hour_start": "5:00 PM",
        "happy_hour_end": "7:00 PM",
        "has_happy_hours": true,
        "telephone": "+6626867000",
        "latitude": 13.7563,
        "longitude": 100.5018,
        "rating": 4.5,
        "offers": ["20% off cocktails", "Free appetizers"],
        "payment_methods": ["Cash", "Credit Card", "Digital Wallet"]
    },
    {
        "id": "01f7acdd-0117-4433-b2e1-6a24e7f3d90b",
        "name": "Brewski Rooftop Bar",
        "description": "Craft beer rooftop with live music",
        "address": "Radisson Blu Plaza, Bangkok",
        "category": "Rooftop Bar",
        "city": "Bangkok",
        "country": "Thailand",
        "image_link": "https://app.lovehappyhours.com/business_images/brewski_rooftop_bar.jpg",
        "open_hours": "4:00 PM–1:00 AM",
        "happy_hour_start": "4:00 PM",
        "happy_hour_end": "6:00 PM",
        "has_happy_hours": true,
        "telephone": "+6623023333",
        "latitude": 13.7463,
        "longitude": 100.5118,
        "rating": 4.3,
        "offers": ["Buy 1 Get 1 Free beers", "Happy hour pricing"],
        "payment_methods": ["Cash", "Credit Card"]
    },
    {
        "id": "041f85b3-1ae1-4950-bad8-04fe303bc19a",
        "name": "Dry Wave Cocktail Studio",
        "description": "Artisanal cocktail bar with mixology classes",
        "address": "Sukhumvit Soi 11, Bangkok",
        "category": "Cocktail Bar",
        "city": "Bangkok",
        "country": "Thailand",
        "image_link": "https://www.instagram.com/drywavecocktailstudio",
        "open_hours": "6:00 PM–2:00 AM",
        "happy_hour_start": "6:00 PM",
        "happy_hour_end": "8:00 PM",
        "has_happy_hours": true,
        "telephone": "+6621234567",
        "latitude": 13.7400,
        "longitude": 100.5500,
        "rating": 4.7,
        "offers": ["30% off signature cocktails", "Free bar snacks"],
        "payment_methods": ["Cash", "Credit Card", "QR Payment"]
    },
    {
        "id": "mumbai-001",
        "name": "Bombay Cocktail Bar – Andheri West",
        "description": "Modern cocktail bar with fusion drinks",
        "address": "Deluxe House, Ground Floor, Plot No. 20, Veera Desai Road, Andheri West, Mumbai 400058",
        "category": "Cocktail Bar",
        "city": "Mumbai",
        "country": "India",
        "image_link": "https://example.com/bombay_cocktail_bar.jpg",
        "open_hours": "6:00 PM–1:00 AM",
        "happy_hour_start": "6:00 PM",
        "happy_hour_end": "8:00 PM",
        "has_happy_hours": true,
        "telephone": "+912244567890",
        "latitude": 19.1364,
        "longitude": 72.8296,
        "rating": 4.6,
        "offers": ["50% off on selected cocktails", "Complimentary starters"],
        "payment_methods": ["Cash", "Credit Card", "UPI"]
    },
    {
        "id": "mumbai-002",
        "name": "Aer Rooftop Bar – Four Seasons Hotel, Worli",
        "description": "Luxury rooftop bar with stunning sea views",
        "address": "34th Floor, Four Seasons Hotel, 1 Dr E. Moses Road, Worli, Mumbai 400018",
        "category": "Rooftop Bar",
        "city": "Mumbai",
        "country": "India",
        "image_link": "https://example.com/aer_rooftop.jpg",
        "open_hours": "5:00 PM–1:30 AM",
        "happy_hour_start": "5:00 PM",
        "happy_hour_end": "7:00 PM",
        "has_happy_hours": true,
        "telephone": "+912266543210",
        "latitude": 19.0176,
        "longitude": 72.8281,
        "rating": 4.8,
        "offers": ["Specialty cocktail discounts", "Live DJ during happy hours"],
        "payment_methods": ["Credit Card", "Digital Wallet"]
    },
    {
        "id": "mumbai-003",
        "name": "Opium Bar",
        "description": "Trendy bar with Asian fusion cuisine",
        "address": "101, HSBC Building, 1st Floor, Pali Road (Off Turner Road), Bandra West, Mumbai 400050",
        "category": "Lounge Bar",
        "city": "Mumbai",
        "country": "India",
        "image_link": "https://example.com/opium_bar.jpg",
        "open_hours": "7:00 PM–2:00 AM",
        "happy_hour_start": "7:00 PM",
        "happy_hour_end": "9:00 PM",
        "has_happy_hours": true,
        "telephone": "+912223456789",
        "latitude": 19.0550,
        "longitude": 72.8250,
        "rating": 4.4,
        "offers": ["2-for-1 drinks", "Discounted appetizers"],
        "payment_methods": ["Cash", "Credit Card", "UPI"]
    }
];

// Group by city
const cities = {
    "Bangkok": businesses.filter(b => b.city === "Bangkok"),
    "Mumbai": businesses.filter(b => b.city === "Mumbai")
};

// Create summary statistics
const stats = {
    totalBusinesses: businesses.length,
    bangkokCount: cities.Bangkok.length,
    mumbaiCount: cities.Mumbai.length,
    happyHourCount: businesses.filter(b => b.has_happy_hours).length
};

// Export data
const exportData = {
    businesses: businesses,
    cities: cities,
    stats: stats,
    lastUpdated: new Date().toISOString()
};

// Write to file (in Node.js environment)
if (typeof require !== 'undefined' && require.main === module) {
    const fs = require('fs');
    fs.writeFileSync('data.json', JSON.stringify(exportData, null, 2));
    console.log('Data file created: data.json');
    console.log(`Total businesses: ${stats.totalBusinesses}`);
    console.log(`Bangkok: ${stats.bangkokCount} businesses`);
    console.log(`Mumbai: ${stats.mumbaiCount} businesses`);
}

// For browser use
if (typeof window !== 'undefined') {
    window.businessData = exportData;
    console.log('Business data loaded:', exportData);
}