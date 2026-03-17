// Force refresh script - copy and paste into browser console
// This will clear cache and reload the page

(function() {
    console.log('🔄 Force refreshing alpha.lovehappyhours.com...');
    
    // Method 1: Clear cache and reload
    if (window.location.reload) {
        window.location.reload(true); // Force reload from server
    }
    
    // Method 2: Add cache busting parameter
    const url = new URL(window.location.href);
    url.searchParams.set('_', Date.now());
    
    console.log('✅ Page should refresh with cache busting');
    console.log('New URL:', url.toString());
    
    // Wait a moment then redirect
    setTimeout(() => {
        window.location.href = url.toString();
    }, 100);
})();

// Alternative: Direct test commands for browser console
console.log(`
📋 Quick Test Commands (paste in console):

1. Check if cards have click handlers:
   document.querySelectorAll('.business-card')[0].addEventListener

2. Test navigation manually:
   window.location.href = 'https://alpha.lovehappyhours.com/venue.html?id=00e12267-9822-4d32-8bc8-5d1925f90b12'

3. Check business hours display:
   document.querySelector('.business-hours').innerText

4. Clear ALL cache (nuclear option):
   // Chrome: Ctrl+Shift+Delete → Clear "Cached images and files"
   // Firefox: Ctrl+Shift+Delete → Check "Cache"
`);