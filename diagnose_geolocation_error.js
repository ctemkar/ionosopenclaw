// Diagnostic script to identify the exact geolocation error
// This will help us understand what's really happening when users get the error

console.log('=== GEOLOCATION ERROR DIAGNOSTIC START ===');

// 1. Check browser environment
console.log('1. Browser Environment:');
console.log('   User Agent:', navigator.userAgent);
console.log('   Platform:', navigator.platform);
console.log('   HTTPS:', window.location.protocol === 'https:' ? 'Yes' : 'No');
console.log('   Host:', window.location.host);
console.log('   Path:', window.location.pathname);
console.log('   Hash:', window.location.hash);

// 2. Check geolocation availability
console.log('2. Geolocation Support:');
console.log('   geolocation in navigator:', 'geolocation' in navigator);
if ('geolocation' in navigator) {
    console.log('   ✅ Geolocation API is available');
} else {
    console.log('   ❌ Geolocation API is NOT available');
}

// 3. Check permissions API
console.log('3. Permissions API:');
console.log('   permissions in navigator:', 'permissions' in navigator);
if ('permissions' in navigator) {
    console.log('   ✅ Permissions API is available');
} else {
    console.log('   ❌ Permissions API is NOT available');
}

// 4. Check if we're on the problematic page
console.log('4. Current Page Analysis:');
const isUserHomePage = window.location.hash === '#/userHome' || 
                       window.location.pathname.includes('userHome');
console.log('   Is userHome page:', isUserHomePage);

// 5. Look for error handling in the existing code
console.log('5. Existing Error Handling:');
// Check if there's any existing geolocation error handling
const scripts = document.getElementsByTagName('script');
let hasGeolocationCode = false;
for (let script of scripts) {
    if (script.src) {
        // Check external scripts
        if (script.src.includes('geolocation') || script.src.includes('map') || script.src.includes('location')) {
            console.log('   Found relevant script:', script.src);
            hasGeolocationCode = true;
        }
    } else {
        // Check inline scripts for geolocation code
        if (script.textContent.includes('getCurrentPosition') || 
            script.textContent.includes('geolocation') ||
            script.textContent.includes('navigator.geolocation')) {
            console.log('   Found inline geolocation code');
            hasGeolocationCode = true;
        }
    }
}

// 6. Test geolocation directly to see the actual error
console.log('6. Direct Geolocation Test:');
if ('geolocation' in navigator) {
    console.log('   Testing geolocation...');
    
    // First check permission state if available
    if ('permissions' in navigator) {
        navigator.permissions.query({name: 'geolocation'})
            .then(function(permissionStatus) {
                console.log('   Permission state:', permissionStatus.state);
                
                // Listen for permission changes
                permissionStatus.onchange = function() {
                    console.log('   Permission changed to:', this.state);
                };
            })
            .catch(function(error) {
                console.log('   Error checking permission:', error);
            });
    }
    
    // Now test geolocation
    navigator.geolocation.getCurrentPosition(
        function(position) {
            console.log('   ✅ Geolocation SUCCESS:');
            console.log('      Latitude:', position.coords.latitude);
            console.log('      Longitude:', position.coords.longitude);
            console.log('      Accuracy:', position.coords.accuracy, 'meters');
            console.log('      Timestamp:', new Date(position.timestamp));
        },
        function(error) {
            console.log('   ❌ Geolocation ERROR:');
            console.log('      Error code:', error.code);
            console.log('      Error message:', error.message);
            
            // Detailed error information
            switch(error.code) {
                case error.PERMISSION_DENIED:
                    console.log('      Type: PERMISSION_DENIED (1)');
                    console.log('      Meaning: User denied the request for Geolocation');
                    console.log('      Possible causes:');
                    console.log('        - User clicked "Block" or "Don\'t allow"');
                    console.log('        - Browser settings block location');
                    console.log('        - Site is not trusted');
                    break;
                case error.POSITION_UNAVAILABLE:
                    console.log('      Type: POSITION_UNAVAILABLE (2)');
                    console.log('      Meaning: Location information is unavailable');
                    console.log('      Possible causes:');
                    console.log('        - No GPS/WiFi/cell tower data');
                    console.log('        - Location services disabled at OS level');
                    console.log('        - Hardware issue');
                    break;
                case error.TIMEOUT:
                    console.log('      Type: TIMEOUT (3)');
                    console.log('      Meaning: The request to get user location timed out');
                    console.log('      Possible causes:');
                    console.log('        - Network issues');
                    console.log('        - Location services slow to respond');
                    console.log('        - Timeout value too short');
                    break;
                default:
                    console.log('      Type: UNKNOWN_ERROR (', error.code, ')');
                    console.log('      Meaning: An unknown error occurred');
            }
        },
        {
            enableHighAccuracy: true,
            timeout: 10000,
            maximumAge: 0
        }
    );
} else {
    console.log('   ❌ Cannot test: geolocation not available');
}

// 7. Check for any global error handlers
console.log('7. Global Error Handlers:');
window.addEventListener('error', function(event) {
    console.log('   Global error caught:', event.message);
    console.log('   Error at:', event.filename, 'line', event.lineno, 'col', event.colno);
    console.log('   Error object:', event.error);
});

// 8. Check for unhandled promise rejections
console.log('8. Promise Rejection Handling:');
window.addEventListener('unhandledrejection', function(event) {
    console.log('   Unhandled promise rejection:', event.reason);
});

// 9. Look for the "Explore Listing" button and its handler
console.log('9. UI Elements Analysis:');
const exploreButtons = document.querySelectorAll('button, a, [role="button"]');
let exploreButtonFound = false;
exploreButtons.forEach((btn, index) => {
    const btnText = btn.textContent || btn.innerText || btn.value || '';
    if (btnText.toLowerCase().includes('explore') || 
        btnText.toLowerCase().includes('listing') ||
        btn.getAttribute('href') === '#/userHome') {
        console.log('   Found potential "Explore Listing" button:', btnText);
        console.log('   Button HTML:', btn.outerHTML);
        exploreButtonFound = true;
        
        // Check onclick handler
        if (btn.onclick) {
            console.log('   Has onclick handler');
        }
        
        // Check event listeners (this is limited but can help)
        console.log('   Class list:', btn.className);
        console.log('   ID:', btn.id);
    }
});

if (!exploreButtonFound) {
    console.log('   No "Explore Listing" button found on current page');
}

// 10. Check for any existing error messages on the page
console.log('10. Existing Error Messages:');
const errorElements = document.querySelectorAll('[class*="error"], [class*="Error"], [id*="error"], [id*="Error"]');
errorElements.forEach((el, index) => {
    if (el.textContent && el.textContent.trim().length > 0) {
        console.log('   Error element found:', el.textContent.trim().substring(0, 100));
    }
});

// 11. Monitor hash changes (for SPA navigation)
console.log('11. SPA Navigation Monitoring:');
window.addEventListener('hashchange', function() {
    console.log('   Hash changed to:', window.location.hash);
    console.log('   Full URL:', window.location.href);
    
    // If we navigated to userHome, test geolocation again
    if (window.location.hash === '#/userHome') {
        console.log('   ⚠️ Navigated to userHome - this is where the error occurs');
        console.log('   Testing geolocation on userHome page...');
        
        // Small delay to let page initialize
        setTimeout(() => {
            if ('geolocation' in navigator) {
                navigator.geolocation.getCurrentPosition(
                    function(pos) {
                        console.log('   ✅ Geolocation works on userHome!');
                    },
                    function(err) {
                        console.log('   ❌ Geolocation error on userHome:', err.message);
                    },
                    { timeout: 5000 }
                );
            }
        }, 1000);
    }
});

console.log('=== GEOLOCATION ERROR DIAGNOSTIC END ===');
console.log('');
console.log('=== RECOMMENDED ACTIONS ===');
console.log('Based on the diagnostic output above:');
console.log('1. Look for the exact error code and message');
console.log('2. Check if it\'s a permission issue (code 1)');
console.log('3. Check if the page is properly handling the geolocation promise');
console.log('4. Look for JavaScript errors in the console');
console.log('5. Test on different browsers to see if it\'s browser-specific');
console.log('');
console.log('To get the actual error, open browser Developer Tools (F12)');
console.log('and check the Console tab for error messages.');