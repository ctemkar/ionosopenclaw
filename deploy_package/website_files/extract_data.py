#!/usr/bin/env python3
import re
import json
from pathlib import Path

def extract_happy_hours_data(sql_file_path):
    """Extract data from the SQL file and parse it into a structured format."""
    
    with open(sql_file_path, 'r', encoding='utf-8', errors='ignore') as f:
        content = f.read()
    
    # Find the INSERT statement for happy_hours_global_test
    # Look for the pattern that matches the actual format in the file
    pattern = r'insert\s+into\s+`happy_hours_global_test`[^)]+\)\s+values\s+(.*?);'
    match = re.search(pattern, content, re.DOTALL | re.IGNORECASE)
    
    if not match:
        print("Could not find INSERT statement for happy_hours_global_test")
        # Try alternative pattern
        pattern2 = r'INSERT INTO `happy_hours_global_test`[^)]+\) VALUES\s*(.*?);'
        match = re.search(pattern2, content, re.DOTALL | re.IGNORECASE)
        if not match:
            return []
    
    insert_values = match.group(1)
    
    # Parse the values - handle multi-line SQL INSERT format
    records = []
    current_record = []
    in_quotes = False
    escape_next = False
    current_value = ""
    
    i = 0
    while i < len(insert_values):
        char = insert_values[i]
        
        if escape_next:
            current_value += char
            escape_next = False
        elif char == '\\':
            current_value += char
            escape_next = True
        elif char == "'" and not escape_next:
            in_quotes = not in_quotes
            current_value += char
        elif char == ',' and not in_quotes:
            # End of a value
            current_record.append(current_value.strip())
            current_value = ""
        elif char == ')' and not in_quotes:
            # End of a record
            if current_value:
                current_record.append(current_value.strip())
            if current_record:
                # Clean up the record values
                cleaned_record = []
                for val in current_record:
                    # Remove surrounding quotes if present
                    if val and val.startswith("'") and val.endswith("'"):
                        val = val[1:-1]
                    # Handle NULL values
                    if val and val.upper() == 'NULL':
                        val = None
                    cleaned_record.append(val)
                records.append(cleaned_record)
            current_record = []
            current_value = ""
        elif char == '(' and not in_quotes:
            # Start of a record, skip
            pass
        elif char == ';':
            # End of all records
            break
        else:
            current_value += char
        
        i += 1
    
    return records

def determine_city_from_address(address):
    """Determine city from address string."""
    if not address:
        return None
    
    address_lower = address.lower()
    
    # Check for Mumbai indicators
    mumbai_indicators = ['mumbai', 'bandra', 'andheri', 'worli', 'khar', 'colaba']
    for indicator in mumbai_indicators:
        if indicator in address_lower:
            return 'Mumbai'
    
    # Check for Bangkok indicators
    bangkok_indicators = ['bangkok', 'sukhumvit', 'yaowaraj', 'ratchada', 'thong lo', 'silom']
    for indicator in bangkok_indicators:
        if indicator in address_lower:
            return 'Bangkok'
    
    return None

def parse_business_hours(hours_string):
    """Parse business hours from string."""
    if not hours_string:
        return {"open": None, "close": None, "original": None}
    
    # Common patterns
    patterns = [
        r'(\d{1,2}:\d{2})\s*(?:am|pm)?\s*to\s*(\d{1,2}:\d{2})\s*(?:am|pm)?',
        r'(\d{1,2}:\d{2})\s*-\s*(\d{1,2}:\d{2})',
        r'opens?\s*at\s*(\d{1,2}:\d{2}).*closes?\s*at\s*(\d{1,2}:\d{2})',
        r'(\d{1,2}:\d{2})\s*up\s*to\s*(\d{1,2}:\d{2})',
    ]
    
    for pattern in patterns:
        match = re.search(pattern, hours_string.lower())
        if match:
            return {
                "open": match.group(1),
                "close": match.group(2),
                "original": hours_string
            }
    
    return {"open": None, "close": None, "original": hours_string}

def process_records(records):
    """Process raw SQL records into structured business data."""
    businesses = []
    
    # Field indices based on the actual INSERT statement
    # From the sample data, the order matches the CREATE TABLE
    field_indices = {
        'happy_hours_id': 0,
        'row_id': 1,
        'owner_name': 2,
        'email': 3,
        'password': 4,
        'Name': 5,
        'Description': 6,
        'Address': 7,
        'business_category': 8,
        'city': 9,
        'country': 10,
        'Google_Marker': 11,
        'image_link': 12,
        'logo_link': 13,
        'Open_hours': 14,
        'Happy_hour_start': 15,
        'Happy_hour_end': 16,
        'Happy_hours_yes_no': 17,
        'Telephone': 18,
        'Remark': 19,
        'Update': 20,
        'image': 21,
        'logo': 22,
        'latitude': 23,
        'longitude': 24,
        'token': 25,
        'verified': 26
    }
    
    for record in records:
        if len(record) < 27:  # Not enough fields
            continue
        
        business = {
            'id': record[field_indices['happy_hours_id']],
            'name': record[field_indices['Name']],
            'description': record[field_indices['Description']],
            'address': record[field_indices['Address']],
            'category': record[field_indices['business_category']],
            'city': record[field_indices['city']],
            'country': record[field_indices['country']],
            'image_link': record[field_indices['image_link']],
            'open_hours': record[field_indices['Open_hours']],
            'happy_hour_start': record[field_indices['Happy_hour_start']],
            'happy_hour_end': record[field_indices['Happy_hour_end']],
            'has_happy_hours': bool(int(record[field_indices['Happy_hours_yes_no']])) if record[field_indices['Happy_hours_yes_no']] and record[field_indices['Happy_hours_yes_no']].isdigit() else False,
            'telephone': record[field_indices['Telephone']],
            'latitude': float(record[field_indices['latitude']]) if record[field_indices['latitude']] and record[field_indices['latitude']].replace('.', '', 1).isdigit() else None,
            'longitude': float(record[field_indices['longitude']]) if record[field_indices['longitude']] and record[field_indices['longitude']].replace('.', '', 1).isdigit() else None
        }
        
        # Determine actual city from address if city field is incorrect
        address_lower = (business['address'] or '').lower()
        if business['city'] == 'Bangkok' and 'mumbai' in address_lower:
            business['actual_city'] = 'Mumbai'
        elif business['city'] == 'Bangkok' and any(indicator in address_lower for indicator in ['bandra', 'andheri', 'worli', 'khar', 'colaba']):
            business['actual_city'] = 'Mumbai'
        else:
            business['actual_city'] = business['city']
        
        # Parse business hours
        business['parsed_hours'] = parse_business_hours(business['open_hours'])
        
        businesses.append(business)
    
    return businesses

def main():
    sql_file = Path('/root/openclaw/custcalls_exp.sql')
    
    print(f"Extracting data from {sql_file}...")
    records = extract_happy_hours_data(sql_file)
    
    print(f"Found {len(records)} records")
    
    if records:
        print(f"Sample record length: {len(records[0])}")
        print(f"Sample record fields: {records[0][:10]}...")
        
        businesses = process_records(records[:50])  # Process first 50 for testing
        
        print(f"\nProcessed {len(businesses)} businesses")
        
        # Group by city
        cities = {}
        for business in businesses:
            city = business['actual_city']
            if city not in cities:
                cities[city] = []
            cities[city].append(business)
        
        print(f"\nBusinesses by city:")
        for city, city_businesses in cities.items():
            print(f"  {city}: {len(city_businesses)} businesses")
        
        # Save to JSON for web app
        output_file = Path('businesses_data.json')
        with open(output_file, 'w', encoding='utf-8') as f:
            json.dump(businesses, f, indent=2, ensure_ascii=False)
        
        print(f"\nData saved to {output_file}")
        
        # Save cities data separately
        cities_file = Path('cities_data.json')
        cities_summary = {
            city: {
                'count': len(city_businesses),
                'businesses': [b['name'] for b in city_businesses[:5]]  # First 5 names
            }
            for city, city_businesses in cities.items()
        }
        with open(cities_file, 'w', encoding='utf-8') as f:
            json.dump(cities_summary, f, indent=2, ensure_ascii=False)
        
        print(f"Cities summary saved to {cities_file}")
        
        # Show sample business
        if businesses:
            print(f"\nSample business:")
            sample = businesses[0]
            for key, value in sample.items():
                if value and key not in ['parsed_hours']:
                    print(f"  {key}: {value}")
            print(f"  parsed_hours: {sample['parsed_hours']}")

if __name__ == "__main__":
    main()