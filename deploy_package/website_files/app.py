#!/usr/bin/env python3
"""
Flask API for Happy Hours website - User Side Only
This serves JSON endpoints for the frontend to consume.
"""

from flask import Flask, jsonify, request, send_from_directory
from flask_cors import CORS
import json
import os

app = Flask(__name__)
CORS(app)  # Enable CORS for all routes

# Path to data files
DATA_DIR = os.path.dirname(os.path.abspath(__file__))
BUSINESSES_FILE = os.path.join(DATA_DIR, 'businesses_final.json')
CITIES_FILE = os.path.join(DATA_DIR, 'cities_summary.json')

def load_businesses():
    """Load businesses data from JSON file"""
    try:
        with open(BUSINESSES_FILE, 'r', encoding='utf-8') as f:
            return json.load(f)
    except (FileNotFoundError, json.JSONDecodeError):
        # Fallback to empty list if file doesn't exist or is invalid
        return []

def load_cities():
    """Load cities data from JSON file"""
    try:
        with open(CITIES_FILE, 'r', encoding='utf-8') as f:
            return json.load(f)
    except (FileNotFoundError, json.JSONDecodeError):
        # Fallback to empty list if file doesn't exist or is invalid
        return []

@app.route('/')
def index():
    """Serve the main HTML page"""
    return send_from_directory(DATA_DIR, 'index.html')

@app.route('/api/businesses', methods=['GET'])
def get_businesses():
    """
    Get all businesses with optional filtering
    Query parameters:
    - city: filter by city name
    - category: filter by category
    - has_happy_hours: filter by happy hours availability (true/false)
    - limit: limit number of results
    - search: search in name and description
    """
    businesses = load_businesses()
    
    # Apply filters
    city = request.args.get('city')
    category = request.args.get('category')
    has_happy_hours = request.args.get('has_happy_hours')
    search = request.args.get('search')
    limit = request.args.get('limit', type=int)
    
    filtered_businesses = businesses
    
    if city:
        filtered_businesses = [b for b in filtered_businesses if b.get('city', '').lower() == city.lower()]
    
    if category:
        filtered_businesses = [b for b in filtered_businesses if b.get('category', '').lower() == category.lower()]
    
    if has_happy_hours:
        has_hh = has_happy_hours.lower() == 'true'
        filtered_businesses = [b for b in filtered_businesses if b.get('has_happy_hours', False) == has_hh]
    
    if search:
        search_lower = search.lower()
        filtered_businesses = [
            b for b in filtered_businesses 
            if search_lower in b.get('name', '').lower() or 
               search_lower in b.get('description', '').lower() or
               search_lower in b.get('address', '').lower()
        ]
    
    if limit and limit > 0:
        filtered_businesses = filtered_businesses[:limit]
    
    return jsonify({
        'success': True,
        'count': len(filtered_businesses),
        'total': len(businesses),
        'businesses': filtered_businesses
    })

@app.route('/api/businesses/<business_id>', methods=['GET'])
def get_business(business_id):
    """Get a specific business by ID"""
    businesses = load_businesses()
    
    for business in businesses:
        if business.get('id') == business_id:
            return jsonify({
                'success': True,
                'business': business
            })
    
    return jsonify({
        'success': False,
        'error': 'Business not found'
    }), 404

@app.route('/api/cities', methods=['GET'])
def get_cities():
    """Get all cities with summary statistics"""
    cities = load_cities()
    
    # If cities file is empty, generate from businesses data
    if not cities:
        businesses = load_businesses()
        city_stats = {}
        
        for business in businesses:
            city = business.get('city')
            if city:
                if city not in city_stats:
                    city_stats[city] = {
                        'name': city,
                        'country': business.get('country', ''),
                        'business_count': 0,
                        'has_happy_hours_count': 0,
                        'categories': set()
                    }
                
                city_stats[city]['business_count'] += 1
                if business.get('has_happy_hours', False):
                    city_stats[city]['has_happy_hours_count'] += 1
                city_stats[city]['categories'].add(business.get('category', ''))
        
        # Convert sets to lists for JSON serialization
        cities = []
        for city_name, stats in city_stats.items():
            stats['categories'] = list(stats['categories'])
            cities.append(stats)
    
    return jsonify({
        'success': True,
        'count': len(cities),
        'cities': cities
    })

@app.route('/api/cities/<city_name>', methods=['GET'])
def get_city(city_name):
    """Get detailed information about a specific city"""
    businesses = load_businesses()
    
    city_businesses = [b for b in businesses if b.get('city', '').lower() == city_name.lower()]
    
    if not city_businesses:
        return jsonify({
            'success': False,
            'error': 'City not found'
        }), 404
    
    # Calculate city statistics
    categories = set()
    has_happy_hours_count = 0
    avg_rating = 0
    
    for business in city_businesses:
        categories.add(business.get('category', ''))
        if business.get('has_happy_hours', False):
            has_happy_hours_count += 1
        avg_rating += business.get('rating', 0)
    
    avg_rating = avg_rating / len(city_businesses) if city_businesses else 0
    
    return jsonify({
        'success': True,
        'city': {
            'name': city_name,
            'business_count': len(city_businesses),
            'has_happy_hours_count': has_happy_hours_count,
            'categories': list(categories),
            'average_rating': round(avg_rating, 1),
            'businesses': city_businesses
        }
    })

@app.route('/api/stats', methods=['GET'])
def get_stats():
    """Get overall website statistics"""
    businesses = load_businesses()
    
    if not businesses:
        return jsonify({
            'success': True,
            'stats': {
                'total_businesses': 0,
                'cities_count': 0,
                'categories_count': 0,
                'happy_hours_percentage': 0,
                'average_rating': 0
            }
        })
    
    cities = set()
    categories = set()
    has_happy_hours_count = 0
    total_rating = 0
    
    for business in businesses:
        cities.add(business.get('city', ''))
        categories.add(business.get('category', ''))
        if business.get('has_happy_hours', False):
            has_happy_hours_count += 1
        total_rating += business.get('rating', 0)
    
    return jsonify({
        'success': True,
        'stats': {
            'total_businesses': len(businesses),
            'cities_count': len(cities),
            'categories_count': len(categories),
            'happy_hours_percentage': round((has_happy_hours_count / len(businesses)) * 100, 1),
            'average_rating': round(total_rating / len(businesses), 1)
        }
    })

@app.route('/api/search', methods=['GET'])
def search():
    """Search across all business fields"""
    query = request.args.get('q', '')
    
    if not query:
        return jsonify({
            'success': False,
            'error': 'Search query is required'
        }), 400
    
    businesses = load_businesses()
    query_lower = query.lower()
    
    results = []
    for business in businesses:
        # Search in multiple fields
        if (query_lower in business.get('name', '').lower() or
            query_lower in business.get('description', '').lower() or
            query_lower in business.get('address', '').lower() or
            query_lower in business.get('category', '').lower() or
            any(query_lower in offer.lower() for offer in business.get('offers', []))):
            results.append(business)
    
    return jsonify({
        'success': True,
        'query': query,
        'count': len(results),
        'results': results
    })

@app.route('/api/health', methods=['GET'])
def health_check():
    """Health check endpoint"""
    return jsonify({
        'success': True,
        'status': 'healthy',
        'service': 'Happy Hours API',
        'version': '1.0.0'
    })

if __name__ == '__main__':
    print("=" * 60)
    print("Happy Hours Flask API Server")
    print("=" * 60)
    print("API Endpoints:")
    print("  GET /api/businesses     - List all businesses (with filters)")
    print("  GET /api/businesses/:id - Get specific business")
    print("  GET /api/cities         - List all cities")
    print("  GET /api/cities/:name   - Get city details")
    print("  GET /api/stats          - Get overall statistics")
    print("  GET /api/search?q=      - Search businesses")
    print("  GET /api/health         - Health check")
    print("=" * 60)
    print("Starting server on http://localhost:5000")
    print("Press Ctrl+C to stop")
    print("=" * 60)
    
    app.run(debug=True, host='0.0.0.0', port=5000)