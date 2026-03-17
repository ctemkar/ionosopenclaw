#!/bin/bash

# Test script to verify website accessibility
# This simulates the verification part of the deployment script

print_success() {
    echo -e "\033[0;32m✅ $1\033[0m"
}

print_error() {
    echo -e "\033[0;31m❌ $1\033[0m"
}

print_warning() {
    echo -e "\033[0;33m⚠️  $1\033[0m"
}

print_header() {
    echo -e "\n\033[0;34m================================================\033[0m"
    echo -e "\033[0;34m$1\033[0m"
    echo -e "\033[0;34m================================================\033[0m"
}

print_header "Testing Website Accessibility"

SERVER_IP="alpha.lovehappyhours.com"
VERIFICATION_FAILED=0

echo "Testing website accessibility..."

# Test main website (port 80)
HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://${SERVER_IP}/)
if [ "$HTTP_STATUS" = "200" ]; then
    print_success "Main website (port 80): HTTP $HTTP_STATUS"
else
    print_error "Main website (port 80): HTTP $HTTP_STATUS"
    VERIFICATION_FAILED=1
fi

# Test Python server (port 5050)
PYTHON_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://${SERVER_IP}:5050/)
if [ "$PYTHON_STATUS" = "200" ]; then
    print_success "Python server (port 5050): HTTP $PYTHON_STATUS"
else
    print_warning "Python server (port 5050): HTTP $PYTHON_STATUS (might not be needed)"
fi

# Check website title
TITLE=$(curl -s http://${SERVER_IP}/ | grep -o "<title>[^<]*</title>" | sed 's/<title>//;s/<\/title>//')
echo "Website title: '$TITLE'"

# Check key files
KEY_FILES=("data.js" "app.js" "index.html")
for file in "${KEY_FILES[@]}"; do
    FILE_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "http://${SERVER_IP}/${file}")
    if [ "$FILE_STATUS" = "200" ]; then
        print_success "File ${file}: Accessible"
    else
        print_error "File ${file}: Not accessible (HTTP $FILE_STATUS)"
        VERIFICATION_FAILED=1
    fi
done

if [ "$VERIFICATION_FAILED" -eq 0 ]; then
    print_header "✅ ALL TESTS PASSED"
    echo "Website is fully accessible via:"
    echo "  • http://alpha.lovehappyhours.com"
    echo "  • http://alpha.lovehappyhours.com:5050 (Python server)"
    exit 0
else
    print_header "❌ VERIFICATION FAILED"
    echo "Some tests did not pass. Issues detected."
    exit 1
fi