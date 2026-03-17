#!/usr/bin/env python3
import re
import json

def extract_records():
    """Extract all records from SQL file."""
    
    with open('/root/openclaw/custcalls_exp.sql', 'r', encoding='utf-8', errors='ignore') as f:
        content = f.read()
    
    # Find the INSERT statement
    insert_pattern = r"INSERT INTO `happy_hours_global_test`[^)]+\)\s+VALUES\s+(.*?);"
    match = re.search(insert_pattern, content, re.DOTALL | re.IGNORECASE)
    
    if not match:
        return []
    
    values_text = match.group(1)
    
    # Split into individual records
    records = []
    current_record = []
    in_quotes = False
    current_value = ""
    paren_depth = 0
    
    for char in values_text:
        if char == "'" and not (len(current_value) > 0 and current_value[-1] == '\\'):
            in_quotes = not in_quotes
            current_value += char
        elif char == '(' and not in_quotes:
            paren_depth += 1
            if paren_depth == 1:
                # Start of a new record
                current_record = []
                current_value = ""
            else:
                current_value += char
        elif char == ')' and not in_quotes:
            paren_depth -= 1
            if paren_depth == 0:
                # End of a record
                if current_value:
                    current_record.append(current_value.strip())
                if current_record:
                    records.append(current_record)
            else:
                current_value += char
        elif char == ',' and not in_quotes and paren_depth == 1:
            # End of a field
            current_record.append(current_value.strip())
            current_value = ""
        else:
            current_value += char
    
    return records

def parse_business_record(record):
    """Parse a single business record."""
    if len(record) < 22:  # Not enough fields
        return None
    
    # Clean the values
    cleaned = []
    for val in record:
        if val == 'NULL':
            cleaned.append(None)
        elif val.startswith("'") and val.endswith("'"):
            cleaned.append(val[1:-1])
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
            'has_happy_hours': bool(int(cleaned[14])) if cleaned[14] and cleaned[14].isdigit() else False,
            'telephone': cleaned[15],
            'remark': cleaned[16],
            'update_date': cleaned[17],
            'image': cleaned[18],
            'logo': cleaned[19],
            'latitude': float(cleaned[20]) if cleaned[20] else None,
            'longitude': float(cleaned[21]) if cleaned[21] else None
        }
        
        # Determine actual city
        address_lower = (business['address'] or '').lower()
        if 'mumbai' in address_lower or 'bandra' in address_lower or 'andheri' in address_lower:
            business['actual_city'] = 'Mumbai'
        else:
            business['actual_city'] = business['city']
        
        return business
    except Exception as e:
        print(f"Error parsing record: {e}")
        print(f"Record: {record}")
        return None

def main():
    print("Extracting records...")
    records = extract_records()
    
    print(f"Found {len(records)} records")
    
    # Parse business records (skip the first one which seems to be categories)
    businesses = []
    for i, record in enumerate(records):
        if i == 0:  # Skip first record (categories)
            continue
        business = parse_business_record(record)
        if business:
            businesses.append(business)
    
    print(f"Parsed {len(businesses)} businesses")
    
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
    
    # Save to JSON
    with open('businesses_final.json', 'w', encoding='utf-8') as f:
        json.dump(businesses, f, indent=2, ensure_ascii=False)
    
    # Show sample
    print(f"\nSample businesses:")
    for i, business in enumerate(businesses[:5]):
        print(f"\n{i+1}. {business['name']}")
        print(f"   City: {business['city']} -> {business['actual_city']}")
        print(f"   Address: {business['address'][:60]}...")
        print(f"   Hours: {business['open_hours']}")
        print(f"   Happy Hours: {business['happy_hour_start']} - {business['happy_hour_end']}")
        print(f"   Location: {business['latitude']}, {business['longitude']}")

if __name__ == "__main__":
    main()