// Happy Hours Application - Main JavaScript File

class HappyHoursApp {
    constructor() {
        this.businesses = [];
        this.filteredBusinesses = [];
        this.currentCity = 'all';
        this.map = null;
        this.markers = [];
        this.currentPopup = null;
        
        this.init();
    }
    
    async init() {
        // Initialize the application
        await this.loadData();
        this.initMap();
        this.renderBusinessCards();
        this.setupEventListeners();
        this.updateStats();
    }
    
    async loadData() {
        try {
            // In a real app, this would fetch from an API
            // For now, we'll use the sample data
            this.businesses = window.businessData?.businesses || this.getSampleData();
            this.filteredBusinesses = [...this.businesses];
        } catch (error) {
            console.error('Error loading data:', error);
            this.businesses = this.getSampleData();
            this.filteredBusinesses = [...this.businesses];
        }
    }
    
    getSampleData() {
        return [
            {
                "id": "00e12267-9822-4d32-8bc8-5d1925f90b12",
                "name": "Axis & Spin Sky Lounge & Bar",
                "description": "Upscale rooftop lounge with panoramic city views",
                "address": "The Continent Hotel, Sukhumvit, Bangkok",
                "category": "Sky Lounge",
                "city": "Bangkok",
                "country": "Thailand",
                "image_link": "https://customercallsapp.com/prod/customercallsapp/business_images/axis_and_spin_lounge_bar.jpg",
                "open_hours": "5:00 PM–2:00 AM",
                "happy_hour_start": "5:00 PM",
                "happy_hour_end": "7:00 PM",
                "has_happy_hours": true,
                "telephone": "+6626867000",
                "latitude": 13.7563,
                "longitude": 100.5018,
                "rating": 4.5,
                "offers": ["20% off cocktails", "Free appetizers"],
                "payment_methods": ["Cash", "Credit Card", "Digital Wallet"]
            },
            {
                "id": "01f7acdd-0117-4433-b2e1-6a24e7f3d90b",
                "name": "Brewski Rooftop Bar",
                "description": "Craft beer rooftop with live music",
                "address": "Radisson Blu Plaza, Bangkok",
                "category": "Rooftop Bar",
                "city": "Bangkok",
                "country": "Thailand",
                "image_link": "https://app.lovehappyhours.com/business_images/brewski_rooftop_bar.jpg",
                "open_hours": "4:00 PM–1:00 AM",
                "happy_hour_start": "4:00 PM",
                "happy_hour_end": "6:00 PM",
                "has_happy_hours": true,
                "telephone": "+6623023333",
                "latitude": 13.7463,
                "longitude": 100.5118,
                "rating": 4.3,
                "offers": ["Buy 1 Get 1 Free beers", "Happy hour pricing"],
                "payment_methods": ["Cash", "Credit Card"]
            },
            {
                "id": "041f85b3-1ae1-4950-bad8-04fe303bc19a",
                "name": "Dry Wave Cocktail Studio",
                "description": "Artisanal cocktail bar with mixology classes",
                "address": "Sukhumvit Soi 11, Bangkok",
                "category": "Cocktail Bar",
                "city": "Bangkok",
                "country": "Thailand",
                "image_link": "https://www.instagram.com/drywavecocktailstudio",
                "open_hours": "6:00 PM–2:00 AM",
                "happy_hour_start": "6:00 PM",
                "happy_hour_end": "8:00 PM",
                "has_happy_hours": true,
                "telephone": "+6621234567",
                "latitude": 13.7400,
                "longitude": 100.5500,
                "rating": 4.7,
                "offers": ["30% off signature cocktails", "Free bar snacks"],
                "payment_methods": ["Cash", "Credit Card", "QR Payment"]
            },
            {
                "id": "mumbai-001",
                "name": "Bombay Cocktail Bar – Andheri West",
                "description": "Modern cocktail bar with fusion drinks",
                "address": "Deluxe House, Ground Floor, Plot No. 20, Veera Desai Road, Andheri West, Mumbai 400058",
                "category": "Cocktail Bar",
                "city": "Mumbai",
                "country": "India",
                "image_link": "https://images.unsplash.com/photo-1514933651103-005eec06c04b?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80",
                "open_hours": "6:00 PM–1:00 AM",
                "happy_hour_start": "6:00 PM",
                "happy_hour_end": "8:00 PM",
                "has_happy_hours": true,
                "telephone": "+912244567890",
                "latitude": 19.1364,
                "longitude": 72.8296,
                "rating": 4.6,
                "offers": ["50% off on selected cocktails", "Complimentary starters"],
                "payment_methods": ["Cash", "Credit Card", "UPI"]
            },
            {
                "id": "mumbai-002",
                "name": "Aer Rooftop Bar – Four Seasons Hotel, Worli",
                "description": "Luxury rooftop bar with stunning sea views",
                "address": "34th Floor, Four Seasons Hotel, 1 Dr E. Moses Road, Worli, Mumbai 400018",
                "category": "Rooftop Bar",
                "city": "Mumbai",
                "country": "India",
                "image_link": "https://images.unsplash.com/photo-1558618666-fcd25c85cd64?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80",
                "open_hours": "5:00 PM–1:30 AM",
                "happy_hour_start": "5:00 PM",
                "happy_hour_end": "7:00 PM",
                "has_happy_hours": true,
                "telephone": "+912266543210",
                "latitude": 19.0176,
                "longitude": 72.8281,
                "rating": 4.8,
                "offers": ["Specialty cocktail discounts", "Live DJ during happy hours"],
                "payment_methods": ["Credit Card", "Digital Wallet"]
            }
        ];
    }
    
    initMap() {
        // Initialize Leaflet map
        this.map = L.map('map').setView([13.7563, 100.5018], 12);
        
        // Add tile layer
        L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
            attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors',
            maxZoom: 19
        }).addTo(this.map);
        
        // Add markers for all businesses
        this.addMarkers(this.businesses);
    }
    
    addMarkers(businesses) {
        // Clear existing markers
        this.markers.forEach(marker => this.map.removeLayer(marker));
        this.markers = [];
        
        // Add new markers
        businesses.forEach(business => {
            const marker = L.marker([business.latitude, business.longitude])
                .addTo(this.map)
                .bindPopup(this.createPopupContent(business));
            
            marker.businessId = business.id;
            this.markers.push(marker);
            
            // Add click event to marker
            marker.on('click', () => {
                window.location.href = `venue.html?id=${business.id}`;
            });
        });
    }
    
    createPopupContent(business) {
        return `
            <div class="popup-content">
                <h3>${business.name}</h3>
                <p><strong>Category:</strong> ${business.category}</p>
                <p><strong>Address:</strong> ${business.address}</p>
                <p><strong>Hours:</strong> ${business.open_hours}</p>
                ${business.has_happy_hours ? 
                    `<p><strong>Happy Hour:</strong> ${business.happy_hour_start} - ${business.happy_hour_end}</p>` : 
                    ''}
                <p><strong>Phone:</strong> ${business.telephone}</p>
                ${business.offers && business.offers.length > 0 ? 
                    `<p><strong>Offers:</strong> ${business.offers.join(', ')}</p>` : 
                    ''}
                <button onclick="window.location.href='venue.html?id=${business.id}'" 
                        style="background: #4ECDC4; color: white; border: none; padding: 5px 10px; border-radius: 4px; cursor: pointer;">
                    View Details
                </button>
            </div>
        `;
    }
    
    renderBusinessCards() {
        const container = document.getElementById('businessCards');
        if (!container) return;
        
        container.innerHTML = '';
        
        this.filteredBusinesses.forEach(business => {
            const card = this.createBusinessCard(business);
            container.appendChild(card);
        });
    }
    
    createBusinessCard(business) {
        const card = document.createElement('div');
        card.className = 'business-card';
        card.dataset.id = business.id;
        
        // Generate a placeholder image based on category
        const imageUrl = business.image_link || this.getCategoryImage(business.category);
        
        card.innerHTML = `
            <div class="business-image" style="background: linear-gradient(45deg, #4ECDC4, #FF6B6B); background-image: url('${imageUrl}');">
                <div class="business-category">${business.category}</div>
            </div>
            <div class="business-content">
                <div class="business-header">
                    <div>
                        <div class="business-name">${business.name}</div>
                        <div class="business-rating">
                            <i class="fas fa-star"></i> ${business.rating || '4.0'}
                        </div>
                    </div>
                </div>
                <div class="business-address">
                    <i class="fas fa-map-pin"></i>
                    ${business.address.substring(0, 60)}${business.address.length > 60 ? '...' : ''}
                </div>
                <div class="business-hours">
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
                </div>
                <div class="business-footer">
                    <div class="business-phone">
                        <i class="fas fa-phone"></i> ${business.telephone}
                    </div>
                    <button class="view-details" onclick="window.location.href='venue.html?id=${business.id}'">
                        View Details
                    </button>
                </div>
            </div>
        `;
        
        // Add click event to navigate to venue page
        card.addEventListener('click', (e) => {
            if (!e.target.classList.contains('view-details')) {
                // Navigate to venue page with ID parameter
                window.location.href = `venue.html?id=${business.id}`;
            }
        });
        
        return card;
    }
    
    getCategoryImage(category) {
        // Return Unsplash images based on category
        const images = {
            'Sky Lounge': 'https://images.unsplash.com/photo-1514933651103-005eec06c04b?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
            'Rooftop Bar': 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
            'Cocktail Bar': 'https://images.unsplash.com/photo-1572116469696-31de0f17cc34?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
            'Lounge Bar': 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80'
        };
        
        return images[category] || 'https://images.unsplash.com/photo-1514933651103-005eec06c04b?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80';
    }
    
    extractOpenTime(hoursString) {
        if (!hoursString) return 'N/A';
        // Simple extraction - get first time mentioned
        const match = hoursString.match(/\d{1,2}:\d{2}\s*(?:AM|PM)?/);
        return match ? match[0] : hoursString.split('–')[0] || hoursString;
    }
    
    setupEventListeners() {
        // City filter
        const citySelect = document.getElementById('citySelect');
        if (citySelect) {
            citySelect.addEventListener('change', (e) => {
                this.filterByCity(e.target.value);
            });
        }
        
        // Search
        const searchButton = document.getElementById('searchButton');
        const searchInput = document.getElementById('searchInput');
        
        if (searchButton) {
            searchButton.addEventListener('click', () => this.performSearch());
        }
        
        if (searchInput) {
            searchInput.addEventListener('keypress', (e) => {
                if (e.key === 'Enter') {
                    this.performSearch();
                }
            });
        }
        
        // Geolocation
        this.setupGeolocation();
    }
    
    filterByCity(city) {
        this.currentCity = city;
        
        if (city === 'all') {
            this.filteredBusinesses = [...this.businesses];
        } else {
            this.filteredBusinesses = this.businesses.filter(b => 
                b.city.toLowerCase() === city.toLowerCase()
            );
        }
        
        this.renderBusinessCards();
        this.addMarkers(this.filteredBusinesses);
        
        // Adjust map view based on filtered businesses
        if (this.filteredBusinesses.length > 0) {
            const bounds = L.latLngBounds(this.filteredBusinesses.map(b => [b.latitude, b.longitude]));
            this.map.fitBounds(bounds, { padding: [50, 50] });
        }
    }
    
    performSearch() {
        const searchInput = document.getElementById('searchInput');
        if (!searchInput) return;
        
        const query = searchInput.value.toLowerCase().trim();
        if (!query) {
            this.filterByCity(this.currentCity);
            return;
        }
        
        this.filteredBusinesses = this.businesses.filter(business => {
            return (
                business.name.toLowerCase().includes(query) ||
                business.category.toLowerCase().includes(query) ||
                business.address.toLowerCase().includes(query) ||
                business.description.toLowerCase().includes(query)
            );
        });
        
        this.renderBusinessCards();
        this.addMarkers(this.filteredBusinesses);
        
        // Show search results count
        if (this.filteredBusinesses.length === 0) {
            alert(`No businesses found for "${query}". Try a different search term.`);
        }
    }
    
    selectBusinessCard(businessId) {
        // Remove active class from all cards
        document.querySelectorAll('.business-card').forEach(card => {
            card.classList.remove('active');
        });
        
        // Add active class to selected card
        const selectedCard = document.querySelector(`.business-card[data-id="${businessId}"]`);
        if (selectedCard) {
            selectedCard.classList.add('active');
            selectedCard.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
        }
        
        // Find and open the corresponding marker popup
        const marker = this.markers.find(m => m.businessId === businessId);
        if (marker) {
            if (this.currentPopup) {
                this.currentPopup.close();
            }
            marker.openPopup();
            this.currentPopup = marker.getPopup();
            
            // Center map on marker
            this.map.setView(marker.getLatLng(), 15);
        }
    }
    
    highlightBusinessCard(businessId) {
        this.selectBusinessCard(businessId);
    }
    
    viewBusinessDetails(businessId) {
        const business = this.businesses.find(b => b.id === businessId);
        if (!business) return;
        
        const modalContent = `
            <div style="padding: 20px; max-width: 500px;">
                <h2 style="color: #2C3E50; margin-bottom: 15px;">${business.name}</h2>
                <p><strong>Category:</strong> ${business.category}</p>
                <p><strong>Address:</strong> ${business.address}</p>
                <p><strong>City:</strong> ${business.city}, ${business.country}</p>
                <p><strong>Business Hours:</strong> ${business.open_hours}</p>
                ${business.has_happy_hours ? 
                    `<p><strong>Happy Hours:</strong> ${business.happy_hour_start} - ${business.happy_hour_end}</p>` : 
                    ''}
                <p><strong>Phone:</strong> ${business.telephone}</p>
                ${business.rating ? `<p><strong>Rating:</strong> ${business.rating}/5</p>` : ''}
                
                ${business.offers && business.offers.length > 0 ? `
                    <h3 style="margin-top: 20px; color: #FF6B6B;">Special Offers</h3>
                    <ul style="margin-left: 20px;">
                        ${business.offers.map(offer => `<li>${offer}</li>`).join('')}
                    </ul>
                ` : ''}
                
                ${business.payment_methods && business.payment_methods.length > 0 ? `
                    <h3 style="margin-top: 20px; color: #4ECDC4;">Payment Methods</h3>
                    <p>${business.payment_methods.join(', ')}</p>
                ` : ''}
                
                ${business.description ? `
                    <h3 style="margin-top: 20px; color: #2C3E50;">Description</h3>
                    <p>${business.description}</p>
                ` : ''}
                
                <div style="margin-top: 20px; text-align: center;">
                    <button onclick="app.closeModal()" 
                            style="background: #FF6B6B; color: white; border: none; padding: 10px 20px; border-radius: 6px; cursor: pointer; font-weight: bold;">
                        Close
                    </button>
                </div>
            </div>
        `;
        
        this.showModal(modalContent);
    }
    
    showModal(content) {
        // Remove existing modal if any
        const existingModal = document.getElementById('businessModal');
        if (existingModal) {
            existingModal.remove();
        }
        
        // Create modal
        const modal = document.createElement('div');
        modal.id = 'businessModal';
        modal.style.cssText = `
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.7);
            display: flex;
            justify-content: center;
            align-items: center;
            z-index: 2000;
        `;
        
        const modalInner = document.createElement('div');
        modalInner.style.cssText = `
            background: white;
            border-radius: 12px;
            max-width: 600px;
            max-height: 80vh;
            overflow-y: auto;
            box-shadow: 0 10px 40px rgba(0, 0, 0, 0.3);
        `;
        
        modalInner.innerHTML = content;
        modal.appendChild(modalInner);
        
        // Add click outside to close
        modal.addEventListener('click', (e) => {
            if (e.target === modal) {
                this.closeModal();
            }
        });
        
        document.body.appendChild(modal);
    }
    
    closeModal() {
        const modal = document.getElementById('businessModal');
        if (modal) {
            modal.remove();
        }
    }
    
    setupGeolocation() {
        if (navigator.geolocation) {
            navigator.geolocation.getCurrentPosition(
                (position) => {
                    this.addUserLocation(position.coords.latitude, position.coords.longitude);
                },
                (error) => {
                    console.log('Geolocation error:', error);
                },
                { enableHighAccuracy: true }
            );
        }
    }
    
    addUserLocation(lat, lng) {
        // Add user location marker
        const userMarker = L.marker([lat, lng], {
            icon: L.divIcon({
                className: 'user-location-marker',
                html: '<div style="background-color: #4ECDC4; width: 20px; height: 20px; border-radius: 50%; border: 3px solid white; box-shadow: 0 0 10px rgba(0,0,0,0.3);"></div>',
                iconSize: [20, 20]
            })
        }).addTo(this.map);
        
        userMarker.bindPopup('Your Location').openPopup();
        
        // Determine closest city
        this.determineClosestCity(lat, lng);
    }
    
    determineClosestCity(lat, lng) {
        const cities = {
            bangkok: { lat: 13.7563, lng: 100.5018, name: 'Bangkok' },
            mumbai: { lat: 19.0760, lng: 72.8777, name: 'Mumbai' }
        };
        
        let closestCity = null;
        let minDistance = Infinity;
        
        for (const [cityId, city] of Object.entries(cities)) {
            const distance = Math.sqrt(
                Math.pow(lat - city.lat, 2) + Math.pow(lng - city.lng, 2)
            );
            
            if (distance < minDistance) {
                minDistance = distance;
                closestCity = cityId;
            }
        }
        
        if (closestCity) {
            console.log(`Closest city detected: ${cities[closestCity].name}`);
            // Optional: auto-select the closest city
            // document.getElementById('citySelect').value = closestCity;
            // this.filterByCity(closestCity);
        }
    }
    
    updateStats() {
        const bangkokCount = this.businesses.filter(b => b.city === 'Bangkok').length;
        const mumbaiCount = this.businesses.filter(b => b.city === 'Mumbai').length;
        const happyHourCount = this.businesses.filter(b => b.has_happy_hours).length;
        
        document.getElementById('totalBusinesses').textContent = this.businesses.length;
        document.getElementById('bangkokCount').textContent = bangkokCount;
        document.getElementById('mumbaiCount').textContent = mumbaiCount;
        document.getElementById('happyHourCount').textContent = happyHourCount;
    }
}

// Initialize the application when DOM is loaded
document.addEventListener('DOMContentLoaded', () => {
    window.app = new HappyHoursApp();
});