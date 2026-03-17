#!/bin/bash

# Happy Hours Website Startup Script
# This script starts the Flask API and serves the frontend

echo "================================================"
echo "Happy Hours Website - Flask API Backend"
echo "================================================"

# Check if Python is available
if ! command -v python3 &> /dev/null; then
    echo "ERROR: Python3 is not installed or not in PATH"
    exit 1
fi

# Check if pip is available
if ! command -v pip3 &> /dev/null; then
    echo "ERROR: pip3 is not installed or not in PATH"
    exit 1
fi

# Install dependencies if needed
echo "Checking dependencies..."
if [ ! -f "requirements.txt" ]; then
    echo "ERROR: requirements.txt not found"
    exit 1
fi

echo "Installing Python dependencies..."
pip3 install -r requirements.txt

# Check if data files exist
echo "Checking data files..."
if [ ! -f "businesses_final.json" ]; then
    echo "WARNING: businesses_final.json not found"
    echo "The API will work but will have no business data"
fi

if [ ! -f "cities_summary.json" ]; then
    echo "WARNING: cities_summary.json not found"
    echo "The API will generate city data from businesses"
fi

# Start the Flask app
echo ""
echo "Starting Flask API server..."
echo "API will be available at: http://localhost:5000"
echo "Frontend will be available at: http://localhost:5000"
echo ""
echo "Press Ctrl+C to stop the server"
echo "================================================"

# Run the Flask app
python3 app.py