// Quick test to show which venues have websites for scraping
const fs = require('fs');

// Read data.js
const data = fs.readFileSync('/root/.openclaw/workspace-bot1/deploy_package/website_files/data.js', 'utf8');
const match = data.match(/window\.businessesData\s*=\s*(\[.*?\]);/s);

if (match) {
    const businesses = JSON.parse(match[1]);
    
    console.log('📊 Business Hours Scraping Analysis');
    console.log('=' .repeat(50));
    
    let total = businesses.length;
    let withWebsites = 0;
    let missingHours = 0;
    let scrapeCandidates = 0;
    
    console.log('\nVenues with websites (scraping candidates):');
    console.log('-' .repeat(50));
    
    businesses.slice(0, 10).forEach((biz, i) => {
        const hasWebsite = biz.website && biz.website.startsWith('http');
        const needsHours = !biz.open_hours || biz.open_hours === '' || biz.open_hours === '--:-- - --:--';
        
        if (hasWebsite) withWebsites++;
        if (needsHours) missingHours++;
        if (hasWebsite && needsHours) {
            scrapeCandidates++;
            console.log(`${i+1}. ${biz.name}`);
            console.log(`   Website: ${biz.website}`);
            console.log(`   Current hours: ${biz.open_hours || '(empty)'}`);
            console.log(`   Category: ${biz.category}`);
            console.log();
        }
    });
    
    console.log('=' .repeat(50));
    console.log(`Total venues: ${total}`);
    console.log(`Venues with websites: ${withWebsites} (${Math.round(withWebsites/total*100)}%)`);
    console.log(`Venues missing hours: ${missingHours} (${Math.round(missingHours/total*100)}%)`);
    console.log(`Scraping candidates: ${scrapeCandidates} (${Math.round(scrapeCandidates/total*100)}%)`);
    console.log();
    console.log('🚀 The scraper will automatically:');
    console.log('1. Visit each venue website');
    console.log('2. Extract business hours using pattern matching');
    console.log('3. Update data.js with found hours');
    console.log('4. Deploy updates if new hours are found');
    console.log();
    console.log('⏰ Runs daily at 2:00 AM UTC via cron job');
} else {
    console.log('Error: Could not parse data.js');
}