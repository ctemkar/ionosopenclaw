// Improved geolocation function with better error handling
// This should fix the issue where users get errors when granting location permission

/**
 * Enhanced geolocation function with proper error handling
 * Fixes common issues:
 * 1. HTTPS requirement check
 * 2. Permission denied handling
 * 3. Timeout handling
 * 4. Browser compatibility
 * 5. User feedback
 */

function initEnhancedGeolocation() {
    console.log('Initializing enhanced geolocation...');
    
    // Check if geolocation is available
    if (!("geolocation" in navigator)) {
        console.error('Geolocation is not available in this browser');
        showGeolocationError('Geolocation is not supported by your browser. Please use a modern browser.');
        return false;
    }
    
    // Check if we're on HTTPS (required for geolocation in modern browsers)
    if (window.location.protocol !== 'https:') {
        console.warn('Geolocation may not work properly without HTTPS');
        // Continue anyway, but warn
    }
    
    return true;
}

/**
 * Request user location with enhanced error handling
 * @param {Function} successCallback - Called with position data
 * @param {Function} errorCallback - Called with error object
 * @param {Object} options - Geolocation options
 */
function getUserLocation(successCallback, errorCallback, options = {}) {
    // Default options
    const defaultOptions = {
        enableHighAccuracy: true,
        timeout: 10000, // 10 seconds
        maximumAge: 60000 // 1 minute
    };
    
    const finalOptions = { ...defaultOptions, ...options };
    
    // Check initialization
    if (!initEnhancedGeolocation()) {
        if (errorCallback) {
            errorCallback({
                code: 0,
                message: 'Geolocation not available',
                PERMISSION_DENIED: 1,
                POSITION_UNAVAILABLE: 2,
                TIMEOUT: 3
            });
        }
        return;
    }
    
    console.log('Requesting user location with options:', finalOptions);
    
    // Show loading state if UI element exists
    showGeolocationLoading();
    
    navigator.geolocation.getCurrentPosition(
        function(position) {
            console.log('Location obtained successfully:', position.coords);
            hideGeolocationLoading();
            
            // Success callback
            if (successCallback) {
                successCallback(position);
            }
            
            // Update UI if needed
            updateLocationUI(position.coords);
        },
        function(error) {
            console.error('Geolocation error:', error);
            hideGeolocationLoading();
            
            let userMessage = '';
            let errorCode = error.code;
            
            switch(error.code) {
                case error.PERMISSION_DENIED:
                    userMessage = 'Location permission was denied. Please enable location access in your browser settings.';
                    errorCode = 1;
                    break;
                case error.POSITION_UNAVAILABLE:
                    userMessage = 'Location information is unavailable. Please check your connection and try again.';
                    errorCode = 2;
                    break;
                case error.TIMEOUT:
                    userMessage = 'Location request timed out. Please try again.';
                    errorCode = 3;
                    break;
                default:
                    userMessage = 'An error occurred while getting your location. Please try again.';
                    errorCode = 0;
            }
            
            // Show user-friendly error
            showGeolocationError(userMessage);
            
            // Error callback
            if (errorCallback) {
                errorCallback({
                    code: errorCode,
                    message: error.message,
                    userMessage: userMessage,
                    PERMISSION_DENIED: 1,
                    POSITION_UNAVAILABLE: 2,
                    TIMEOUT: 3
                });
            }
        },
        finalOptions
    );
}

/**
 * Check location permission status
 * @returns {Promise} Promise resolving to permission state
 */
function checkLocationPermission() {
    return new Promise((resolve) => {
        if (!navigator.permissions || !navigator.permissions.query) {
            // Permissions API not supported
            resolve('unknown');
            return;
        }
        
        navigator.permissions.query({name: 'geolocation'})
            .then(function(result) {
                console.log('Location permission state:', result.state);
                resolve(result.state);
            })
            .catch(function(error) {
                console.warn('Error checking permission:', error);
                resolve('unknown');
            });
    });
}

/**
 * Request location permission explicitly
 * @returns {Promise} Promise resolving to permission granted status
 */
function requestLocationPermission() {
    return new Promise((resolve) => {
        checkLocationPermission().then(state => {
            if (state === 'granted') {
                resolve(true);
                return;
            }
            
            if (state === 'denied') {
                showGeolocationError('Location permission was previously denied. Please enable it in your browser settings.');
                resolve(false);
                return;
            }
            
            // Try to get location (this will trigger permission prompt)
            getUserLocation(
                function() {
                    resolve(true);
                },
                function(error) {
                    resolve(error.code !== 1); // Not resolved if permission denied
                },
                { timeout: 5000 }
            );
        });
    });
}

// UI Helper functions
function showGeolocationLoading() {
    const loadingEl = document.getElementById('geolocation-loading');
    if (loadingEl) {
        loadingEl.style.display = 'block';
    }
    // You can also show a toast or notification
    console.log('Getting your location...');
}

function hideGeolocationLoading() {
    const loadingEl = document.getElementById('geolocation-loading');
    if (loadingEl) {
        loadingEl.style.display = 'none';
    }
}

function showGeolocationError(message) {
    console.error('Geolocation error:', message);
    
    // Try to find error container
    let errorContainer = document.getElementById('geolocation-error');
    if (!errorContainer) {
        // Create error container if it doesn't exist
        errorContainer = document.createElement('div');
        errorContainer.id = 'geolocation-error';
        errorContainer.style.cssText = `
            position: fixed;
            top: 20px;
            right: 20px;
            background: #f8d7da;
            color: #721c24;
            padding: 15px;
            border-radius: 5px;
            border: 1px solid #f5c6cb;
            z-index: 10000;
            max-width: 300px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        `;
        document.body.appendChild(errorContainer);
    }
    
    errorContainer.innerHTML = `
        <strong>Location Error</strong>
        <p>${message}</p>
        <button onclick="this.parentElement.style.display='none'" style="
            background: #721c24;
            color: white;
            border: none;
            padding: 5px 10px;
            border-radius: 3px;
            cursor: pointer;
            margin-top: 10px;
        ">Dismiss</button>
    `;
    errorContainer.style.display = 'block';
    
    // Auto-hide after 10 seconds
    setTimeout(() => {
        errorContainer.style.display = 'none';
    }, 10000);
}

function updateLocationUI(coords) {
    console.log('Updating UI with location:', coords);
    
    // Update any UI elements that show location
    const locationElements = document.querySelectorAll('[data-location]');
    locationElements.forEach(el => {
        if (el.dataset.location === 'latitude') {
            el.textContent = coords.latitude.toFixed(6);
        } else if (el.dataset.location === 'longitude') {
            el.textContent = coords.longitude.toFixed(6);
        }
    });
    
    // You can also update maps or other location-based UI here
}

/**
 * Initialize enhanced geolocation when page loads
 */
document.addEventListener('DOMContentLoaded', function() {
    console.log('DOM loaded, initializing geolocation...');
    
    // Check if we're on a page that needs geolocation
    if (window.location.hash === '#/userHome' || 
        window.location.pathname.includes('userHome') ||
        document.querySelector('[data-needs-geolocation]')) {
        
        // Initialize
        initEnhancedGeolocation();
        
        // Check permission status
        checkLocationPermission().then(state => {
            console.log('Initial permission state:', state);
            
            // If permission is already granted, get location automatically
            if (state === 'granted') {
                console.log('Permission already granted, getting location...');
                getUserLocation(
                    function(position) {
                        console.log('Auto-obtained location:', position.coords);
                        // You can dispatch an event or update state here
                        const event = new CustomEvent('locationObtained', { detail: position });
                        document.dispatchEvent(event);
                    },
                    function(error) {
                        console.warn('Auto-location failed:', error);
                    }
                );
            }
        });
    }
});

// Make functions available globally
window.enhancedGeolocation = {
    init: initEnhancedGeolocation,
    getLocation: getUserLocation,
    checkPermission: checkLocationPermission,
    requestPermission: requestLocationPermission
};

console.log('Enhanced geolocation module loaded');