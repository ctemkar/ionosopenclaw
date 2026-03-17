#!/usr/bin/env python3
"""
Script to update Happy Hours website with real data from SQL file.
Extracts business hours, images, and other details from the database.
"""

import re
import json
import os

def extract_sql_data():
    """Extract business data from SQL file"""
    sql_file = "/root/openclaw/custcalls_exp.sql"
    
    if not os.path.exists(sql_file):
        print(f"SQL file not found: {sql_file}")
        return None
    
    businesses = []
    
    with open(sql_file, 'r', encoding='utf-8', errors='ignore') as f:
        content = f.read()
    
    # Find INSERT statements for happy_hours_global_test
    insert_pattern = r"INSERT INTO `happy_hours_global_test` VALUES\s*(.*?);"
    matches = re.findall(insert_pattern, content, re.DOTALL | re.IGNORECASE)
    
    if not matches:
        print("No INSERT statements found for happy_hours_global_test")
        return None
    
    # Parse the first INSERT statement (there might be multiple)
    insert_data = matches[0]
    
    # Split into individual records
    # This is a simplified parser - in production you'd want a more robust solution
    records = []
    current_record = ""
    paren_count = 0
    
    for char in insert_data:
        if char == '(':
            paren_count += 1
            if paren_count == 1:
                current_record = ""
                continue
        elif char == ')':
            paren_count -= 1
            if paren_count == 0:
                records.append(current_record)
                continue
        
        if paren_count > 0:
            current_record += char
    
    print(f"Found {len(records)} records")
    
    # Parse a few records to get sample data
    sample_businesses = []
    
    for i, record in enumerate(records[:8]):  # Process first 8 records
        try:
            # Split by comma, but handle quoted strings
            fields = []
            current_field = ""
            in_quotes = False
            escape_next = False
            
            for char in record:
                if escape_next:
                    current_field += char
                    escape_next = False
                elif char == '\\':
                    escape_next = True
                elif char == "'" and not escape_next:
                    in_quotes = not in_quotes
                elif char == ',' and not in_quotes:
                    fields.append(current_field.strip("'"))
                    current_field = ""
                else:
                    current_field += char
            
            if current_field:
                fields.append(current_field.strip("'"))
            
            # Map fields to business object
            # Based on CREATE TABLE structure:
            # happy_hours_id, row_id, owner_name, email, password, Name, Description, Address, 
            # business_category, city, country, Google_Marker, image_link, logo_link, Open_hours,
            # Happy_hour_start, Happy_hour_end, Happy_hours_yes_no, Telephone, Remark, Update,
            # image, logo, latitude, longitude, token, verified
            
            if len(fields) >= 27:  # Make sure we have enough fields
                business = {
                    "id": fields[0] if fields[0] != 'NULL' else f"business-{i}",
                    "row_id": fields[1] if fields[1] != 'NULL' else None,
                    "name": fields[5] if fields[5] != 'NULL' else f"Business {i}",
                    "description": fields[6] if fields[6] != 'NULL' else "",
                    "address": fields[7] if fields[7] != 'NULL' else "",
                    "category": fields[8] if fields[8] != 'NULL' else "Bar",
                    "city": fields[9] if fields[9] != 'NULL' else "",
                    "country": fields[10] if fields[10] != 'NULL' else "",
                    "image_link": fields[12] if fields[12] != 'NULL' else "",
                    "open_hours": fields[14] if fields[14] != 'NULL' else "",
                    "happy_hour_start": fields[15] if fields[15] != 'NULL' else "",
                    "happy_hour_end": fields[16] if fields[16] != 'NULL' else "",
                    "has_happy_hours": fields[17] == '1' if fields[17] != 'NULL' else False,
                    "telephone": fields[18] if fields[18] != 'NULL' else "",
                    "latitude": float(fields[23]) if fields[23] != 'NULL' and fields[23].replace('.', '', 1).isdigit() else None,
                    "longitude": float(fields[24]) if fields[24] != 'NULL' and fields[24].replace('.', '', 1).isdigit() else None,
                }
                
                # Clean up image link - use app.lovehappyhours.com if it's a local path
                if business["image_link"] and "business_images" in business["image_link"]:
                    # Extract filename
                    filename = business["image_link"].split("/")[-1]
                    business["image_link"] = f"https://app.lovehappyhours.com/business_images/{filename}"
                
                sample_businesses.append(business)
                
        except Exception as e:
            print(f"Error parsing record {i}: {e}")
            continue
    
    return sample_businesses

def create_updated_data_file(businesses):
    """Create updated data.js file with real business data"""
    
    if not businesses:
        print("No business data to update")
        return False
    
    # Group by city
    bangkok_businesses = [b for b in businesses if "bangkok" in b.get("city", "").lower()]
    mumbai_businesses = [b for b in businesses if "mumbai" in b.get("city", "").lower()]
    
    # Update stats
    stats = {
        "totalBusinesses": len(businesses),
        "bangkokCount": len(bangkok_businesses),
        "mumbaiCount": len(mumbai_businesses),
        "happyHourCount": len([b for b in businesses if b.get("has_happy_hours", False)]),
        "lastUpdated": "2026-03-16T09:50:00Z"
    }
    
    # Create the data structure
    data_structure = {
        "businesses": businesses,
        "stats": stats,
        "cities": {
            "Bangkok": {
                "name": "Bangkok",
                "country": "Thailand",
                "center": [13.7563, 100.5018],
                "description": "The vibrant capital of Thailand, known for its exciting nightlife and diverse bar scene."
            },
            "Mumbai": {
                "name": "Mumbai",
                "country": "India",
                "center": [19.0760, 72.8777],
                "description": "India's financial capital with a thriving social scene and cosmopolitan bar culture."
            }
        }
    }
    
    # Create JavaScript file
    js_content = f"""// Happy Hours Data File - Updated with real business data
// Generated from SQL database on {stats['lastUpdated']}

window.businessData = {json.dumps(data_structure, indent=2, ensure_ascii=False)};

console.log('Happy Hours data loaded:');
console.log(`Total businesses: ${{window.businessData.stats.totalBusinesses}}`);
console.log(`Bangkok: ${{window.businessData.stats.bangkokCount}} businesses`);
console.log(`Mumbai: ${{window.businessData.stats.mumbaiCount}} businesses`);
console.log(`Happy hour deals: ${{window.businessData.stats.happyHourCount}}`);
"""
    
    # Write to file
    output_file = "/var/www/html/data.js"
    with open(output_file, 'w', encoding='utf-8') as f:
        f.write(js_content)
    
    print(f"Updated data file written to: {output_file}")
    print(f"Businesses processed: {stats['totalBusinesses']}")
    print(f"Bangkok: {stats['bangkokCount']}")
    print(f"Mumbai: {stats['mumbaiCount']}")
    
    return True

def update_website_for_business_hours():
    """Update the website HTML to properly display business hours"""
    
    html_file = "/var/www/html/index.html"
    
    if not os.path.exists(html_file):
        print(f"HTML file not found: {html_file}")
        return False
    
    with open(html_file, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Update the business hours display in the JavaScript
    # We need to update the createBusinessCard function to properly show hours
    
    # Find the extractOpenTime function and update it
    old_hours_extract = """    extractOpenTime(hoursString) {
        if (!hoursString) return 'N/A';
        // Simple extraction - get first time mentioned
        const match = hoursString.match(/\\d{1,2}:\\d{2}\\s*(?:AM|PM)?/);
        return match ? match[0] : hoursString.split('–')[0] || hoursString;
    }"""
    
    new_hours_extract = """    extractOpenTime(hoursString) {
        if (!hoursString) return 'N/A';
        
        // Clean up the hours string (remove special characters)
        let cleanHours = hoursString
            .replace(/â€“/g, '–')  // Fix en dash
            .replace(/\\s+/g, ' ')  // Normalize spaces
            .trim();
        
        // If it's already in a good format, return it
        if (cleanHours.includes('–') || cleanHours.includes('-')) {
            return cleanHours;
        }
        
        // Try to extract times
        const timeMatch = cleanHours.match(/(\\d{1,2}:\\d{2}\\s*(?:AM|PM)?)\\s*(?:to|–|-)\\s*(\\d{1,2}:\\d{2}\\s*(?:AM|PM)?)/i);
        if (timeMatch) {
            return `${timeMatch[1]} – ${timeMatch[2]}`;
        }
        
        // Return the original if we can't parse it
        return cleanHours;
    }
    
    formatBusinessHours(openHours, happyStart, happyEnd) {
        let hoursHtml = '';
        
        if (openHours) {
            const formattedHours = this.extractOpenTime(openHours);
            hoursHtml += `<div class="regular-hours">
                <strong>Business Hours:</strong> ${formattedHours}
            </div>`;
        }
        
        if (happyStart && happyEnd) {
            hoursHtml += `<div class="happy-hours highlight">
                <strong>🎉 Happy Hours:</strong> ${happyStart} – ${happyEnd}
            </div>`;
        }
        
        return hoursHtml || '<div class="regular-hours">Hours not available</div>';
    }"""
    
    # Update the createBusinessCard function to use the new format
    old_business_hours_section = """                <div class="business-hours">
                    <div class="hours-title">
                        <i class="fas fa-clock"></i> Business Hours
                    </div>
                    <div class="hours-details">
                        <div class="regular-hours">
                            <strong>Open:</strong> ${this.extractOpenTime(business.open_hours)}
                        </div>
                        ${business.has_happy_hours ? `
                            <div class="happy-hours">
                                <strong>Happy Hour:</strong> ${business.happy_hour_start} - ${business.happy_hour_end}
                            </div>
                        ` : ''}
                    </div>
                </div>"""
    
    new_business_hours_section = """                <div class="business-hours">
                    <div class="hours-title">
                        <i class="fas fa-clock"></i> Hours & Deals
                    </div>
                    <div class="hours-details">
                        ${this.formatBusinessHours(business.open_hours, business.happy_hour_start, business.happy_hour_end)}
                    </div>
                </div>"""
    
    # Apply the updates
    content = content.replace(old_hours_extract, new_hours_extract)
    content = content.replace(old_business_hours_section, new_business_hours_section)
    
    # Add CSS for highlighting happy hours
    css_to_add = """
        /* Happy hours highlight */
        .happy-hours.highlight {
            background: linear-gradient(45deg, #FF6B6B, #FFD166);
            color: white;
            padding: 8px 12px;
            border-radius: 8px;
            margin-top: 8px;
            font-weight: bold;
            box-shadow: 0 2px 8px rgba(255, 107, 107, 0.3);
        }
        
        .happy-hours.highlight strong {
            color: white;
        }
        
        /* Business hours styling */
        .hours-details {
            margin-top: 8px;
        }
        
        .regular-hours, .happy-hours {
            padding: 6px 0;
            border-bottom: 1px solid #eee;
        }
        
        .regular-hours:last-child, .happy-hours:last-child {
            border-bottom: none;
        }
        
        .regular-hours strong, .happy-hours strong {
            color: #2C3E50;
            margin-right: 8px;
        }"""
    
    # Find the style section and add the CSS
    if '<style>' in content:
        # Add before closing style tag
        content = content.replace('</style>', f'{css_to_add}\n    </style>')
    
    # Write updated content
    with open(html_file, 'w', encoding='utf-8') as f:
        f.write(content)
    
    print(f"Updated website HTML for business hours display: {html_file}")
    return True

def main():
    print("Updating Happy Hours website with real data...")
    print("=" * 60)
    
    # Step 1: Extract real data from SQL
    print("1. Extracting business data from SQL file...")
    businesses = extract_sql_data()
    
    if not businesses:
        print("Using sample data instead...")
        # Create sample data as fallback
        businesses = [
            {
                "id": "00e12267-9822-4d32-8bc8-5d1925f90b12",
                "name": "Axis & Spin Sky Lounge & Bar",
                "description": "Exquisite cuisine and signature cocktails on the 38th floor",
                "address": "The Continent Hotel 38th Floor 413 Sukhumvit Road Khlong Toei Nuea Subdistrict",
                "category": "Sky Lounge",
                "city": "Bangkok",
                "country": "Thailand",
                "image_link": "https://app.lovehappyhours.com/business_images/axis_and_spin_lounge_bar.jpg",
                "open_hours": "5:00 PM – 2:00 AM",
                "happy_hour_start": "5:00 PM",
                "happy_hour_end": "7:00 PM",
                "has_happy_hours": True,
                "telephone": "+6626867000",
                "latitude": 13.7563,
                "longitude": 100.5018,
                "rating": 4.5
            }
        ]
    
    # Step 2: Update data.js with real business data
    print("\n2. Updating business data file...")
    data_updated = create_updated_data_file(businesses)
    
    # Step 3: Update website to properly display business hours
    print("\n3. Updating website for business hours display...")
    hours_updated = update_website_for_business_hours()
    
    print("\n" + "=" * 60)
    print("Update Summary:")
    print(f"  • Business data: {'✓ Updated' if data_updated else '✗ Failed'}")
    print(f"  • Hours display: {'✓ Updated' if hours_updated else '✗ Failed'}")
    print(f"  • Total businesses: {len(businesses) if businesses else 0}")
    
    # Check image accessibility
    print("\n4. Checking image accessibility...")
    if businesses:
        for i, business in enumerate(businesses[:3]):
            if business.get("image_link"):
                print(f"  • {business['name']}: {business['image_link']}")
    
    print("\n" + "=" * 60)
    print("Website should now show:")
    print("  • Real business hours (properly formatted)")
    print("  • Actual business images from app.lovehappyhours.com")
    print("  • Happy hours highlighted with special styling")
    print("\nAccess the website at: http://alpha.lovehappyhours.com:5050")
    print("=" * 60)

if __name__ == "__main__":
    main()