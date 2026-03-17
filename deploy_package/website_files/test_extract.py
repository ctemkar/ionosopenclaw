#!/usr/bin/env python3
import re

# Read the SQL file
with open('/root/openclaw/custcalls_exp.sql', 'r', encoding='utf-8', errors='ignore') as f:
    content = f.read()

# Find the INSERT statement
pattern = r'INSERT INTO `happy_hours_global_test`[^)]+\)\s+VALUES\s+(.*?);'
match = re.search(pattern, content, re.DOTALL | re.IGNORECASE)

if match:
    print("Found INSERT statement")
    values_text = match.group(1)
    
    # Count records
    # Each record starts with '('
    record_count = values_text.count('(')
    print(f"Found approximately {record_count} records")
    
    # Show first 500 chars of values
    print("\nFirst 500 chars of values:")
    print(values_text[:500])
    
    # Try to find a complete record
    record_pattern = r"\([^)]+\)"
    records = re.findall(record_pattern, values_text)
    print(f"\nFound {len(records)} complete records")
    
    if records:
        print("\nFirst record:")
        print(records[0][:200])
        
        print("\nSecond record:")
        print(records[1][:200])
else:
    print("Could not find INSERT statement")