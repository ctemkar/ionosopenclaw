// Happy Hours Application - API Version
// This version uses the Flask API backend

class HappyHoursApp {
    constructor() {
        this.businesses = [];
        this.filteredBusinesses = [];
        this.currentCity = 'all';
        this.map = null;
        this.markers = [];
        this.currentPopup = null;
        this.apiBaseUrl = 'http://localhost:5000/api'; // Flask API URL
        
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
            // Fetch data from Flask API
            const response = await fetch(`${this.apiBaseUrl}/businesses`);
            
            if (!response.ok) {
                throw new Error(`API error: ${response.status}`);
            }
            
            const data = await response.json();
            
            if (data.success) {
                this.businesses = data.businesses;
                this.filteredBusinesses = [...this.businesses];
                console.log(`Loaded ${this.businesses.length} businesses from API`);
            } else {
                throw new Error('API returned unsuccessful response');
            }
        } catch (error) {
            console.error('Error loading data from API:', error);
            // Fallback to sample data if API is not available
            this.businesses = this.getSampleData();
            this.filteredBusinesses = [...this.businesses];
            console.log('Using sample data as fallback');
        }
    }
    
    async filterByCity(city) {
        this.currentCity = city;
        
        try {
            if (city === 'all') {
                // Fetch all businesses
                const response = await fetch(`${this.apiBaseUrl}/businesses`);
                const data = await response.json();
                
                if (data.success) {
                    this.filteredBusinesses = data.businesses;
                } else {
                    // Fallback to local filtering
                    this.filteredBusinesses = [...this.businesses];
                }
            } else {
                // Fetch businesses for specific city
                const response = await fetch(`${this.apiBaseUrl}/businesses?city=${encodeURIComponent(city)}`);
                const data = await response.json();
                
                if (data.success) {
                    this.filteredBusinesses = data.businesses;
                } else {
                    // Fallback to local filtering
                    this.filteredBusinesses = this.businesses.filter(b => b.city === city);
                }
            }
            
            this.renderBusinessCards();
            this.updateMapMarkers();
            this.updateStats();
        } catch (error) {
            console.error('Error filtering by city:', error);
            // Fallback to local filtering
            if (city === 'all') {
                this.filteredBusinesses = [...this.businesses];
            } else {
                this.filteredBusinesses = this.businesses.filter(b => b.city === city);
            }
            this.renderBusinessCards();
            this.updateMapMarkers();
            this.updateStats();
        }
    }
    
    async searchBusinesses(query) {
        if (!query.trim()) {
            // If search is empty, show all businesses for current city
            await this.filterByCity(this.currentCity);
            return;
        }
        
        try {
            const response = await fetch(`${this.apiBaseUrl}/search?q=${encodeURIComponent(query)}`);
            const data = await response.json();
            
            if (data.success) {
                // Filter results by current city if not "all"
                if (this.currentCity !== 'all') {
                    this.filteredBusinesses = data.results.filter(b => b.city === this.currentCity);
                } else {
                    this.filteredBusinesses = data.results;
                }
                
                this.renderBusinessCards();
                this.updateMapMarkers();
                this.updateStats();
            }
        } catch (error) {
            console.error('Error searching businesses:', error);
            // Fallback to local search
            const queryLower = query.toLowerCase();
            this.filteredBusinesses = this.businesses.filter(b => 
                (b.name && b.name.toLowerCase().includes(queryLower)) ||
                (b.description && b.description.toLowerCase().includes(queryLower)) ||
                (b.address && b.address.toLowerCase().includes(queryLower)) ||
                (b.category && b.category.toLowerCase().includes(queryLower))
            );
            
            // Filter by current city if not "all"
            if (this.currentCity !== 'all') {
                this.filteredBusinesses = this.filteredBusinesses.filter(b => b.city === this.currentCity);
            }
            
            this.renderBusinessCards();
            this.updateMapMarkers();
            this.updateStats();
        }
    }
    
    async updateStats() {
        try {
            const response = await fetch(`${this.apiBaseUrl}/stats`);
            const data = await response.json();
            
            if (data.success) {
                const stats = data.stats;
                
                // Update stats display
                document.getElementById('total-businesses').textContent = this.filteredBusinesses.length;
                document.getElementById('total-cities').textContent = stats.cities_count || 2; // Fallback
                document.getElementById('happy-hour-percentage').textContent = 
                    Math.round((this.filteredBusinesses.filter(b => b.has_happy_hours).length / this.filteredBusinesses.length) * 100) || 0;
                
                // Calculate average rating for filtered businesses
                const avgRating = this.filteredBusinesses.length > 0 
                    ? this.filteredBusinesses.reduce((sum, b) => sum + (b.rating || 0), 0) / this.filteredBusinesses.length
                    : 0;
                document.getElementById('average-rating').textContent = avgRating.toFixed(1);
            }
        } catch (error) {
            console.error('Error updating stats:', error);
            // Fallback to local calculation
            document.getElementById('total-businesses').textContent = this.filteredBusinesses.length;
            
            // Count unique cities
            const cities = new Set(this.filteredBusinesses.map(b => b.city));
            document.getElementById('total-cities').textContent = cities.size;
            
            // Calculate happy hour percentage
            const happyHourCount = this.filteredBusinesses.filter(b => b.has_happy_hours).length;
            document.getElementById('happy-hour-percentage').textContent = 
                this.filteredBusinesses.length > 0 ? Math.round((happyHourCount / this.filteredBusinesses.length) * 100) : 0;
            
            // Calculate average rating
            const avgRating = this.filteredBusinesses.length > 0 
                ? this.filteredBusinesses.reduce((sum, b) => sum + (b.rating || 0), 0) / this.filteredBusinesses.length
                : 0;
            document.getElementById('average-rating').textContent = avgRating.toFixed(1);
        }
    }
    
    // The rest of the methods remain the same as the original app.js
    // Only the data loading and API calls are changed
    
    initMap() {
        // Initialize Leaflet map
        this.map = L.map('map').setView([13.7563, 100.5018], 12);
        
        L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
            attribution: '© OpenStreetMap contributors',
            maxZoom: 18
        }).addTo(this.map);
        
        this.updateMapMarkers();
    }
    
    updateMapMarkers() {
        // Clear existing markers
        this.markers.forEach(marker => marker.remove());
        this.markers = [];
        
        // Add markers for filtered businesses
        this.filteredBusinesses.forEach(business => {
            if (business.latitude && business.longitude) {
                const marker = L.marker([business.latitude, business.longitude])
                    .addTo(this.map)
                    .bindPopup(`
                        <div class="map-popup">
                            <h3>${business.name}</h3>
                            <p><strong>${business.city}</strong></p>
                            <p>${business.category}</p>
                            ${business.has_happy_hours ? 
                                `<p class="happy-hour-badge">Happy Hour: ${business.happy_hour_start} - ${business.happy_hour_end}</p>` : 
                                ''}
                            <button onclick="app.showBusinessDetail('${business.id}')" class="view-details-btn">
                                View Details
                            </button>
                        </div>
                    `);
                
                this.markers.push(marker);
            }
        });
        
        // Fit map to show all markers if there are any
        if (this.markers.length > 0) {
            const group = new L.featureGroup(this.markers);
            this.map.fitBounds(group.getBounds().pad(0.1));
        }
    }
    
    renderBusinessCards() {
        const container = document.getElementById('business-cards');
        if (!container) return;
        
        container.innerHTML = '';
        
        if (this.filteredBusinesses.length === 0) {
            container.innerHTML = `
                <div class="no-results">
                    <i class="fas fa-search"></i>
                    <h3>No businesses found</h3>
                    <p>Try changing your filters or search term</p>
                </div>
            `;
            return;
        }
        
        this.filteredBusinesses.forEach(business => {
            const card = this.createBusinessCard(business);
            container.appendChild(card);
        });
    }
    
    createBusinessCard(business) {
        const card = document.createElement('div');
        card.className = 'business-card';
        card.innerHTML = `
            <div class="card-image">
                <img src="${business.image_link || 'https://images.unsplash.com/photo-1514933651103-005eec06c04b?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80'}" 
                     alt="${business.name}" 
                     onerror="this.src='https://images.unsplash.com/photo-1514933651103-005eec06c04b?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80'">
                ${business.has_happy_hours ? '<div class="happy-hour-label">Happy Hour</div>' : ''}
            </div>
            <div class="card-content">
                <div class="card-header">
                    <h3 class="business-name">${business.name}</h3>
                    <div class="rating">
                        <i class="fas fa-star"></i>
                        <span>${business.rating?.toFixed(1) || '4.0'}</span>
                    </div>
                </div>
                <p class="business-description">${business.description}</p>
                <div class="business-details">
                    <div class="detail-item">
                        <i class="fas fa-map-marker-alt"></i>
                        <span>${business.address}</span>
                    </div>
                    <div class="detail-item">
                        <i class="fas fa-city"></i>
                        <span>${business.city}</span>
                    </div>
                    <div class="detail-item">
                        <i class="fas fa-tag"></i>
                        <span>${business.category}</span>
                    </div>
                    ${business.has_happy_hours ? `
                        <div class="detail-item happy-hour-time">
                            <i class="fas fa-clock"></i>
                            <span>Happy Hour: ${business.happy_hour_start} - ${business.happy_hour_end}</span>
                        </div>
                    ` : ''}
                </div>
                <div class="card-actions">
                    <button class="btn-view-details" onclick="app.showBusinessDetail('${business.id}')">
                        <i class="fas fa-info-circle"></i> View Details
                    </button>
                    <button class="btn-directions" onclick="app.showDirections(${business.latitude}, ${business.longitude})">
                        <i class="fas fa-directions"></i> Directions
                    </button>
                </div>
            </div>
        `;
        
        return card;
    }
    
    setupEventListeners() {
        // City filter buttons
        document.querySelectorAll('.city-filter').forEach(button => {
            button.addEventListener('click', (e) => {
                const city = e.target.dataset.city;
                this.filterByCity(city);
                
                // Update active button
                document.querySelectorAll('.city-filter').forEach(btn => {
                    btn.classList.remove('active');
                });
                e.target.classList.add('active');
            });
        });
        
        // Search input
        const searchInput = document.getElementById('search-input');
        if (searchInput) {
            searchInput.addEventListener('input', (e) => {
                const query = e.target.value;
                this.searchBusinesses(query);
            });
        }
        
        // Search button
        const searchButton = document.getElementById('search-button');
        if (searchButton) {
            searchButton.addEventListener('click', () => {
                const query = searchInput.value;
                this.searchBusinesses(query);
            });
        }
        
        // Enter key in search
        if (searchInput) {
            searchInput.addEventListener('keypress', (e) => {
                if (e.key === 'Enter') {
                    const query = e.target.value;
                    this.searchBusinesses(query);
                }
            });
        }
    }
    
    showBusinessDetail(businessId) {
        // Find the business
        const business = this.businesses.find(b => b.id === businessId);
        if (!business) return;
        
        // Create modal content
        const modalContent = `
            <div class="business-detail-modal">
                <div class="modal-header">
                    <h2>${business.name}</h2>
                    <button class="close-modal" onclick="this.closest('.modal-overlay').remove()">
                        <i class="fas fa-times"></i>
                    </button>
                </div>
                <div class="modal-body">
                    <div class="detail-image">
                        <img src="${business.image_link || 'https://images.unsplash.com/photo-1514933651103-005eec06c04b?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80'}" 
                             alt="${business.name}">
                    </div>
                    <div class="detail-info">
                        <div class="info-section">
                            <h3><i class="fas fa-info-circle"></i> Information</h3>
                            <p><strong>Description:</strong> ${business.description}</p>
                            <p><strong>Address:</strong> ${business.address}</p>
                            <p><strong>City:</strong> ${business.city}, ${business.country}</p>
                            <p><strong>Category:</strong> ${business.category}</p>
                            <p><strong>Phone:</strong> ${business.telephone}</p>
                            <p><strong>Rating:</strong> ${business.rating?.toFixed(1) || '4.0'} <i class="fas fa-star"></i></p>
                        </div>
                        
                        <div class="info-section">
                            <h3><i class="fas fa-clock"></i> Hours</h3>
                            <p><strong>Open Hours:</strong> ${business.open_hours}</p>
                            ${business.has_happy_hours ? `
                                <p class="happy-hour-detail">
                                    <strong>Happy Hour:</strong> ${business.happy_hour_start} - ${business.happy_hour_end}
                                </p>
                            ` : ''}
                        </div>
                        
                        ${business.offers && business.offers.length > 0 ? `
                            <div class="info-section">
                                <h3><i class="fas fa-gift"></i> Special Offers</h3>
                                <ul>
                                    ${business.offers.map(offer => `<li>${offer}</li>`).join('')}
                                </ul>
                            </div>
                        ` : ''}
                        
                        ${business.payment_methods && business.payment_methods.length > 0 ? `
                            <div class="info-section">
                                <h3><i class="fas fa-credit-card"></i> Payment Methods</h3>
                                <div class="payment-methods">
                                    ${business.payment_methods.map(method => `<span class="payment-method">${method}</span>`).join('')}
                                </div>
                            </div>
                        ` : ''}
                    </div>
                </div>
                <div class="modal-footer">
                    <button class="btn-directions" onclick="app.showDirections(${business.latitude}, ${business.longitude})">
                        <i class="fas fa-directions"></i> Get Directions
                    </button>
                    <button class="btn-close" onclick="this.closest('.modal-overlay').remove()">
                        Close
                    </button>
                </div>
            </div>
        `;
        
        // Create modal overlay
        const modalOverlay = document.createElement('div');
        modalOverlay.className = 'modal-overlay';
        modalOverlay.innerHTML = modalContent;
        document.body.appendChild(modalOverlay);
    }
    
    showDirections(lat, lng) {
        const url = `https://www.google.com/maps/dir/?api=1&destination=${lat},${lng}`;
        window.open(url, '_blank');
    }
    
    getSampleData() {
        // Fallback sample data if API is not available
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
                "