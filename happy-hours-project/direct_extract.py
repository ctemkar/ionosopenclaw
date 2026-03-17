#!/usr/bin/env python3
import re
import json

def extract_businesses():
    """Extract businesses directly from SQL file."""
    
    with open('/root/openclaw/custcalls_exp.sql', 'r', encoding='utf-8', errors='ignore') as f:
        lines = f.readlines()
    
    # Find the INSERT statement
    insert_start = None
    for i, line in enumerate(lines):
        if 'INSERT INTO `happy_hours_global_test`' in line.upper():
            insert_start = i
            break
    
    if insert_start is None:
        print("Could not find INSERT statement")
        return []
    
    # Collect all lines of the INSERT statement
    insert_lines = []
    for i in range(insert_start, len(lines)):
        insert_lines.append(lines[i])
        if lines[i].strip().endswith(';'):
            break
    
    insert_text = ''.join(insert_lines)
    
    # Extract values part
    match = re.search(r'VALUES\s*(.*?);', insert_text, re.DOTALL | re.IGNORECASE)
    if not match:
        return []
    
    values_text = match.group(1)
    
    # Parse records - each record is in parentheses
    records = []
    current_record = []
    in_quotes = False
    current_value = ""
    
    i = 0
    while i < len(values_text):
        char = values_text[i]
        
        if char == "'" and (i == 0 or values_text[i-1] != '\\'):
            in_quotes = not in_quotes
            current_value += char
        elif char == '(' and not in_quotes:
            # Start of new record
            if current_value.strip():
                current_record.append(current_value.strip())
                current_value = ""
        elif char == ')' and not in_quotes:
            # End of record
            if current_value.strip():
                current_record.append(current_value.strip())
            if current_record:
                records.append(current_record)
            current_record = []
            current_value = ""
        elif char == ',' and not in_quotes:
            # End of field
            if current_value.strip():
                current_record.append(current_value.strip())
            current_value = ""
        else:
            current_value += char
        
        i += 1
    
    return records

def parse_record(record):
    """Parse a single record."""
    if len(record) < 22:
        return None
    
    # Clean values
    cleaned = []
    for val in record:
        if val == 'NULL':
            cleaned.append(None)
        elif val.startswith("'") and val.endswith("'"):
            # Remove quotes and unescape
            val = val[1:-1]
            val = val.replace("\\'", "'")
            cleaned.append(val)
        else:
            cleaned.append(val)
    
    try:
        business = {
            'id': cleaned[0],
            'row_id': int(cleaned[1]) if cleaned[1] else None,
            'name': cleaned[2],
            'description': cleaned[3],
            'address': cleaned[4],
            'category': cleaned[5],
            'city': cleaned[6],
            'country': cleaned[7],
            'website': cleaned[8],
            'image_link': cleaned[9],
            'logo_link': cleaned[10],
            'open_hours': cleaned[11],
            'happy_hour_start': cleaned[12],
            'happy_hour_end': cleaned[13],
            'has_happy_hours': bool(int(cleaned[14])) if cleaned[14] and str(cleaned[14]).isdigit() else False,
            'telephone': cleaned[15],
            'remark': cleaned[16],
            'update_date': cleaned[17],
            'image': cleaned[18],
            'logo': cleaned[19],
            'latitude': float(cleaned[20]) if cleaned[20] else None,
            'longitude': float(cleaned[21]) if cleaned[21] else None
        }
        
        # Determine actual city
        address = business['address'] or ''
        address_lower = address.lower()
        
        if 'mumbai' in address_lower or 'bandra' in address_lower or 'andheri' in address_lower:
            business['actual_city'] = 'Mumbai'
        elif 'bangkok' in address_lower or 'sukhumvit' in address_lower:
            business['actual_city'] = 'Bangkok'
        else:
            business['actual_city'] = business['city'] or 'Unknown'
        
        return business
    except Exception as e:
        print(f"Error: {e}")
        print(f"Record: {record}")
        return None

def main():
    print("Extracting businesses...")
    records = extract_businesses()
    
    print(f"Found {len(records)} records")
    
    # Parse all records
    businesses = []
    for i, record in enumerate(records):
        business = parse_record(record)
        if business:
            businesses.append(business)
    
    print(f"Successfully parsed {len(businesses)} businesses")
    
    # Group by city
    cities = {}
    for business in businesses:
        city = business['actual_city']
        if city not in cities:
            cities[city] = []
        cities[city].append(business)
    
    print(f"\nBusinesses by city:")
    for city in sorted(cities.keys()):
        count = len(cities[city])
        print(f"  {city}: {count} businesses")
    
    # Save to JSON
    with open('businesses_clean.json', 'w', encoding='utf-8') as f:
        json.dump(businesses, f, indent=2, ensure_ascii=False)
    
    # Save cities data
    cities_data = {}
    for city, city_businesses in cities.items():
        cities_data[city] = {
            'count': len(city_businesses),
            'businesses': [
                {
                    'name': b['name'],
                    'address': b['address'],
                    'latitude': b['latitude'],
                    'longitude': b['longitude']
                }
                for b in city_businesses[:20]  # First 20 for each city
            ]
        }
    
    with open('cities_clean.json', 'w', encoding='utf-8') as f:
        json.dump(cities_data, f, indent=2, ensure_ascii=False)
    
    # Show samples
    print(f"\nSample businesses:")
    for i, business in enumerate(businesses[:5]):
        print(f"\n{i+1}. {business['name']}")
        print(f"   City: {business['actual_city']}")
        print(f"   Address: {business['address'][:80]}...")
        print(f"   Hours: {business['open_hours']}")
        print(f"   Happy Hours: {business['happy_hour_start']} - {business['happy_hour_end']}")
        print(f"   Location: {business['latitude']}, {business['longitude']}")

if __name__ == "__main__":
    main()