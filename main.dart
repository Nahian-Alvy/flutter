import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:intl/intl.dart'; // For date formatting
import 'dart:math'; // For random ID generation

// --- Main App Entry Point ---
void main() {
  runApp(const SportSphereApp());
}

// --- App Models ---
// (Models are unchanged: Venue, Booking, Event, EventRegistration, Athlete, Review)
class Venue {
  final String id;
  final String name;
  final String address;
  final String imageUrl;
  final LatLng location;
  final String openingHours;
  final String description;
  final String amenities; // Added for AddVenueDrawer
  final String bookableTimeSlots; // Added for AddVenueDrawer
  final String headerImageUrl; // Added specific header image URL

  Venue({
    required this.id,
    required this.name,
    required this.address,
    required this.imageUrl, // Used for lists
    required this.location,
    required this.openingHours,
    required this.description,
    this.amenities = 'Not specified', // Default value
    this.bookableTimeSlots = 'Not specified', // Default value
    required this.headerImageUrl, // Used for details page header
  });
}

class Booking {
  final String id;
  final String title;
  final DateTime startTime;
  final DateTime endTime;
  final String status;
  final String paymentStatus;
  final double amount;
  final String venueId;
  final String eventId;
  final String userId;

  Booking({
    required this.id,
    required this.title,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.paymentStatus,
    required this.amount,
    required this.venueId,
    required this.eventId,
    required this.userId,
  });
}

class Event {
  final String id;
  final String title;
  final String category;
  final String imageUrl;
  final String status;
  final DateTime startTime;
  final DateTime endTime;
  final String registrationInfo;
  final String venueId; // Changed to venueId

  Event({
    required this.id,
    required this.title,
    required this.category,
    required this.imageUrl,
    required this.status,
    required this.startTime,
    required this.endTime,
    required this.registrationInfo,
    required this.venueId,
  });
}

class EventRegistration {
  final String id;
  final String status;
  final String details;

  EventRegistration({
    required this.id,
    required this.status,
    required this.details,
  });
}

class Athlete {
  final String id;
  final String name;
  final String email;
  final String profileImageUrl;
  final List<String> tags;
  final String bio;
  final String stats;
  final String teams;
  final String eventsPlayed;
  final String highlightReelUrl;
  final String achievements;

  Athlete({
    required this.id,
    required this.name,
    required this.email,
    required this.profileImageUrl,
    required this.tags,
    required this.bio,
    required this.stats,
    required this.teams,
    required this.eventsPlayed,
    required this.highlightReelUrl,
    required this.achievements,
  });
}

class Review {
  final String id;
  final String bookingId;
  final double facilityRating;
  final double eventRating;
  final double athleteRating;

  Review({
    required this.id,
    required this.bookingId,
    this.facilityRating = 0.0,
    this.eventRating = 0.0,
    this.athleteRating = 0.0,
  });
}


// --- Mock Data ---
// Made mockVenues mutable for adding new venues
List<Venue> mockVenues = [
  Venue(
    id: 'v1',
    name: 'SportSphere Stadium', // Matched target image
    address: '1234 Sports Avenue, Sports City', // Matched target image
    imageUrl: 'https://picsum.photos/id/101/200/200',
    headerImageUrl: 'https://images.unsplash.com/photo-1579952363873-27f3bade9f55?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8c3RhZGl1bSUyMGZvb3RiYWxsfGVufDB8fDB8fHww&auto=format&fit=crop&w=1200&q=60', // More relevant image
    location: LatLng(23.8151, 90.4255),
    openingHours: 'MONDAY TO SUNDAY, 8:00 AM TO 10:00 PM', // Matched target
    description: 'The SportSphere Stadium is perfect for hosting sports events, training sessions, and social gatherings.', // Matched target
    amenities: 'Seating for 1000 people, Lockers and Showers, Water and Snack Bar.', // Matched target
    bookableTimeSlots: 'Monday to Sunday, 9:00 AM to 10:00 PM', // Matched target (using this field name)
  ),
  Venue(
    id: 'v2',
    name: 'Dhaka University Playground',
    address: 'DU Campus, Shahbag, Dhaka',
    imageUrl: 'https://picsum.photos/id/102/200/200',
     headerImageUrl: 'https://images.unsplash.com/photo-1579952363873-27f3bade9f55?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8c3RhZGl1bSUyMGZvb3RiYWxsfGVufDB8fDB8fHww&auto=format&fit=crop&w=1200&q=60', // Placeholder
    location: LatLng(23.7345, 90.3925),
    openingHours: 'MONDAY TO SUNDAY, 6:00 AM TO 8:00 PM',
    description: 'Iconic open field used for various sports and activities within the university campus.',
     amenities: 'Open field, Running track nearby',
     bookableTimeSlots: 'Generally open, check availability',
  ),
  Venue(
    id: 'v3',
    name: 'Abahani Limited Ground',
    address: 'Dhanmondi, Dhaka',
    imageUrl: 'https://picsum.photos/id/103/200/200',
     headerImageUrl: 'https://images.unsplash.com/photo-1579952363873-27f3bade9f55?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8c3RhZGl1bSUyMGZvb3RiYWxsfGVufDB8fDB8fHww&auto=format&fit=crop&w=1200&q=60', // Placeholder
    location: LatLng(23.7461, 90.3742),
    openingHours: 'MONDAY TO SATURDAY, 8:00 AM TO 6:00 PM',
    description: 'Home ground for the famous Abahani Limited sporting club, primarily for cricket and football.',
    amenities: 'Cricket pitch, Football field, Pavilion',
    bookableTimeSlots: 'Contact club for booking',
  ),
  Venue(
    id: 'v4',
    name: 'Army Stadium Dhaka',
    address: 'Dhaka Cantonment, Dhaka',
    imageUrl: 'https://picsum.photos/id/104/200/200',
     headerImageUrl: 'https://images.unsplash.com/photo-1579952363873-27f3bade9f55?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8c3RhZGl1bSUyMGZvb3RiYWxsfGVufDB8fDB8fHww&auto=format&fit=crop&w=1200&q=60', // Placeholder
    location: LatLng(23.8037, 90.3948),
    openingHours: 'Check for event schedules',
    description: 'Large stadium often used for concerts, national events, and occasionally sports.',
    amenities: 'Large field, Seating gallery',
    bookableTimeSlots: 'Event based booking',
  ),
   Venue(
    id: 'v5',
    name: 'Gulshan Youth Club Field',
    address: 'Gulshan 2, Dhaka',
    imageUrl: 'https://picsum.photos/id/105/200/200',
     headerImageUrl: 'https://images.unsplash.com/photo-1579952363873-27f3bade9f55?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8c3RhZGl1bSUyMGZvb3RiYWxsfGVufDB8fDB8fHww&auto=format&fit=crop&w=1200&q=60', // Placeholder
    location: LatLng(23.7939, 90.4137),
    openingHours: 'MONDAY TO SUNDAY, 6:00 AM TO 9:00 PM',
    description: 'Community field popular for local football and cricket matches.',
    amenities: 'Football field, Cricket practice area',
    bookableTimeSlots: 'Hourly booking available',
  ),
];

// Add specific bookings for today and tomorrow for testing
final today = DateTime.now();
final tomorrow = today.add(const Duration(days: 1));

// Add specific booking matching the target image
final List<Booking> mockBookings = [
   Booking(
    id: 'US-001', // Example existing booking
    title: 'Morning Practice',
    startTime: DateTime(2025, 10, 20, 9, 00),
    endTime: DateTime(2025, 10, 20, 10, 00),
    status: 'Completed',
    paymentStatus: 'Paid',
    amount: 50.00,
    venueId: 'v1',
    eventId: 'e1', // Relate to an event if needed
    userId: 'u1',
  ),
   Booking(
    id: 'US-003', // Target Image Booking
    title: 'Evening Session',
    startTime: DateTime(2025, 10, 21, 18, 00),
    endTime: DateTime(2025, 10, 21, 20, 00),
    status: 'Confirmed',
    paymentStatus: 'Paid',
    amount: 120.00,
    venueId: 'v1', // Belongs to SportSphere Stadium
    eventId: 'e1',
    userId: 'u2',
  ),
   Booking(
    id: 'US-004', // Another example
    title: 'Weekend Game',
    startTime: DateTime(2025, 11, 1, 14, 00),
    endTime: DateTime(2025, 11, 1, 16, 00),
    status: 'Confirmed',
    paymentStatus: 'Paid',
    amount: 200.00,
    venueId: 'v1',
    eventId: 'e1',
    userId: 'u1',
  ),
];


final List<Event> mockEvents = [
  Event(
    id: 'e1',
    title: 'Grand Slam Finals', // Updated title
    category: 'Basketball',
    imageUrl: 'https://picsum.photos/id/101/1200/600',
    status: 'CONFIRMED',
    startTime: DateTime(2025, 10, 10, 16, 0),
    endTime: DateTime(2025, 10, 11, 16, 0),
    registrationInfo: 'To register please visit our website www.sportssphere.org',
    venueId: 'v1',
  ),
  Event(
    id: 'e2',
    title: 'Local Cricket Match', // Updated title
    category: 'Cricket', // Updated category
    imageUrl: 'https://picsum.photos/id/102/1200/600',
    status: 'CONFIRMED',
    startTime: DateTime(2025, 10, 12, 10, 0),
    endTime: DateTime(2025, 10, 12, 18, 0),
    registrationInfo: 'Register at the front desk.',
    venueId: 'v2',
  ),
];

final List<EventRegistration> mockRegistrations = [
  EventRegistration(
    id: 'US-008',
    status: 'AWAITING PAYMENT',
    details: 'Pending',
  ),
  EventRegistration(
    id: 'US-009',
    status: 'CONFIRMED',
    details: 'Paid',
  ),
];

final List<Athlete> mockAthletes = [
  Athlete(
    id: 'u1',
    name: 'Emily Patel',
    email: 'epatel@sportssphere.com - User',
    profileImageUrl: 'https://picsum.photos/id/1005/200/200',
    tags: ['CERTIFIED SPORTS ATHLETE', 'SPONSORED TEAM PLAYER', 'COMMUNITY AMBASSADOR'],
    bio: 'Growing up in a sports-loving family, Joe discovered his passion for soccer at a young age...',
    stats: 'Goal-scoring champion in the under-21 league...',
    teams: 'Tigers, Strikers, Renegades',
    eventsPlayed: 'Multiple regional and national tournaments',
    highlightReelUrl: 'https.sportssphere.com/highlight-reel/ath-001',
    achievements: 'Certified Sports Athlete, Sponsored Team Player, Community Ambassador',
  ),
  Athlete(
    id: 'u2', // Added another user for review example
    name: 'Charlotte Martin',
    email: 'cmartin@sportssphere.com - Coach', // Example coach role
    profileImageUrl: 'https://picsum.photos/id/1027/200/200',
    tags: ['HEAD COACH', 'COMMUNITY LEADER'],
    bio: "Charlotte is a dedicated coach with years of experience...",
    stats: 'Coached teams to 5 regional championships',
    teams: 'Eagles (Head Coach)',
    eventsPlayed: 'N/A',
    highlightReelUrl: 'https.sportssphere.com/coach-profile/charlotte-m',
    achievements: 'Coach of the Year 2024',
  ),
  Athlete(
    id: 'usr-002',
    name: 'Lisa Shen',
    email: 'lshen@sportssphere.com - User',
    profileImageUrl: 'https://picsum.photos/id/1011/200/200',
    tags: ['CERTIFIED SPORTS ATHLETE', 'SPONSORED TEAM PLAYER', 'COMMUNITY AMBASSADOR'],
    bio: "Lisa Shen is a rising star in the world of track and field...",
    stats: 'Regional 100m sprint record holder (11.5s)',
    teams: 'Velocity, Quantum Leap',
    eventsPlayed: 'National Track & Field Championship',
    highlightReelUrl: 'https.sportssphere.com/highlight-reel/ath-002',
    achievements: 'Certified Sports Athlete, Sponsored Team Player',
  ),
];

final List<Review> mockReviews = [
  Review(id: 'r1', bookingId: 'US-001', facilityRating: 1, eventRating: 3, athleteRating: 0),
  Review(id: 'r2', bookingId: 'US-002', facilityRating: 4, eventRating: 2, athleteRating: 5),
  Review(id: 'r3', bookingId: 'US-003', facilityRating: 2, eventRating: 1, athleteRating: 3), // Added review for US-003
  Review(id: 'r4', bookingId: 'US-004', facilityRating: 0, eventRating: 0, athleteRating: 0),
];


// --- Main Application Widget ---
class SportSphereApp extends StatelessWidget {
  const SportSphereApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SportSphere',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0D0D0D),
        primaryColor: Colors.white,
        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
        colorScheme: const ColorScheme.dark(
          primary: Colors.white,
          secondary: Colors.blueAccent,
          background: Color(0xFF0D0D0D),
          surface: Color(0xFF1A1A1A),
        ),
        dialogBackgroundColor: const Color(0xFF1A1A1A), // Dark background for dialogs
         snackBarTheme: SnackBarThemeData( // Style snackbars
          backgroundColor: Colors.blueAccent,
          contentTextStyle: GoogleFonts.inter(color: Colors.white),
        ),
          // Style for dropdown menu
        popupMenuTheme: PopupMenuThemeData(
          color: const Color(0xFF1A1A1A), // Background color
          textStyle: GoogleFonts.inter(color: Colors.white), // Text style
        ),
      ),
      home: const MainScreen(),
    );
  }
}

// --- Main Screen with Bottom Navigation ---
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  // Store mutable list in state
  late List<Venue> _currentVenues;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>(); // Key for Scaffold

  @override
  void initState() {
    super.initState();
    _currentVenues = List.from(mockVenues); // Initialize with mock data
  }

  // Method to add venue and update state
  void _addVenue(Venue newVenue) {
    setState(() {
      _currentVenues.add(newVenue);
      mockVenues.add(newVenue); // Also update global list (for now)
    });
     ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${newVenue.name} Added!')),
      );
  }

   // Method to navigate home
   void _resetToHome() {
      setState(() {
         _selectedIndex = 0;
      });
      // Close drawer if open
       if (_scaffoldKey.currentState?.isEndDrawerOpen ?? false) {
          Navigator.of(context).pop();
       }
   }

   // Method to handle bottom navigation bar taps
   void _onItemTapped(int index) {
      setState(() {
         _selectedIndex = index;
      });
   }

  @override
  Widget build(BuildContext context) {
    final List<Widget> widgetOptions = <Widget>[
      MapScreen(venues: _currentVenues),
      BookingsListScreen(venues: _currentVenues),
      EventsListScreen(),
      AthleteListScreen(),
      ReviewListScreen(),
    ];


    return Scaffold(
      key: _scaffoldKey,
      appBar: CustomAppBar(
        selectedIndex: _selectedIndex,
        onLogoTap: _resetToHome,
        scaffoldKey: _scaffoldKey,
      ),
      endDrawer: AddVenueDrawer(onAddVenue: _addVenue),
      body: IndexedStack(
        index: _selectedIndex,
        children: widgetOptions,
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.map_outlined),
            label: 'Map & Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.event),
            label: 'Events',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Athletes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.star_outline),
            label: 'Reviews',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey[600],
        backgroundColor: Theme.of(context).colorScheme.surface,
        type: BottomNavigationBarType.fixed,
        onTap: _onItemTapped,
      ),
    );
  }
}

// --- Custom App Bar ---
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final int selectedIndex;
  final VoidCallback onLogoTap;
  final GlobalKey<ScaffoldState> scaffoldKey;

  const CustomAppBar({
    super.key,
    required this.selectedIndex,
    required this.onLogoTap,
    required this.scaffoldKey,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFF1A1A1A),
      elevation: 0,
      title: Row(
        children: [
          GestureDetector(
             onTap: onLogoTap,
            child: Text(
              'SportSphere',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ),
        ],
      ),
      actions: const [
        CircleAvatar(
          backgroundImage:
              NetworkImage('https://picsum.photos/id/1005/100/100'),
          radius: 18,
        ),
        SizedBox(width: 16),
         SizedBox(width: 16),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

// --- Screen: Map Screen (Stateful with Search) ---
// ... (MapScreen code unchanged) ...
class MapScreen extends StatefulWidget {
   final List<Venue> venues; // Receive venues list
  const MapScreen({super.key, required this.venues});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
    LatLng? _currentLocation;
    final MapController _mapController = MapController();

    // --- Search State ---
    final TextEditingController _searchController = TextEditingController();
    late List<Venue> _filteredVenues; // Use late initialization
    // ---------------------

    @override
    void initState() {
        super.initState();
        debugPrint("MapScreen initState called");
        _filteredVenues = widget.venues; // Initialize with passed venues
        _determinePosition();
        _searchController.addListener(_filterMarkers);
    }

    // --- ADDED: Update filtered list when widget's venue list changes ---
    @override
    void didUpdateWidget(covariant MapScreen oldWidget) {
      super.didUpdateWidget(oldWidget);
      if (widget.venues != oldWidget.venues) {
        // If the main venue list changes (e.g., adding a venue), update the filter source
         _filterMarkers(); // Re-apply filter based on new list and current query
      }
    }
    // -----------------------------------------------------------------

    @override
    void dispose() {
      debugPrint("MapScreen dispose called");
      _searchController.removeListener(_filterMarkers);
      _searchController.dispose();
      super.dispose();
    }

    void _filterMarkers() {
      final query = _searchController.text.toLowerCase();
       debugPrint("Filtering markers with query: $query");
      setState(() {
        _filteredVenues = widget.venues.where((venue) { // Filter from widget.venues
          final nameMatches = venue.name.toLowerCase().contains(query);
          final addressMatches = venue.address.toLowerCase().contains(query);
          return nameMatches || addressMatches;
        }).toList();
         debugPrint("Filtered venues count: ${_filteredVenues.length}");
      });
    }

    Future<void> _determinePosition() async {
       // ... (location logic unchanged) ...
       debugPrint("Attempting to determine position...");
        bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          debugPrint('Location services are disabled.');
          return Future.error('Location services are disabled.');
        }

        LocationPermission permission = await Geolocator.checkPermission();
         debugPrint('Location permission status: $permission');

        if (permission == LocationPermission.denied) {
            permission = await Geolocator.requestPermission();
            debugPrint('Requested permission status: $permission');
            if (permission == LocationPermission.denied) {
              debugPrint('Location permissions are denied.');
              return Future.error('Location permissions are denied');
            }
        }

        if (permission == LocationPermission.deniedForever) {
          debugPrint('Location permissions are permanently denied.');
          openAppSettings(); // Requires permission_handler
          return Future.error('Location permissions are permanently denied');
        }

        try {
          Position position = await Geolocator.getCurrentPosition(
              desiredAccuracy: LocationAccuracy.high);
          debugPrint('Current position acquired: ${position.latitude}, ${position.longitude}');

          if (mounted) {
            setState(() {
                _currentLocation = LatLng(position.latitude, position.longitude);
                 debugPrint('Setting state with location: $_currentLocation');
                // Use addPostFrameCallback to ensure mapController is ready
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                     _mapController.move(_currentLocation!, 13.0);
                     debugPrint('Moved map controller to current location.');
                  }
                });
            });
          } else {
             debugPrint('MapScreen not mounted, cannot set state.');
          }
        } catch (e) {
           debugPrint('Error getting location: $e');
        }
    }


    @override
    Widget build(BuildContext context) {
         debugPrint('Building MapScreen. Current location: $_currentLocation, Filtered venues: ${_filteredVenues.length}');
        return Stack(
            children: [
                FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                        initialCenter: _currentLocation ?? LatLng(23.8103, 90.4125), // Default to Dhaka
                        initialZoom: _currentLocation != null ? 13.0 : 10.0,
                         onMapReady: () {
                           debugPrint("Map ready!");
                           if (_currentLocation != null) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted) {
                                  _mapController.move(_currentLocation!, 13.0);
                                  debugPrint("Moved map controller in onMapReady");
                                }
                              });
                           }
                         },
                    ),
                    children: [
                        TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        ),
                        MarkerLayer(markers: [
                            if (_currentLocation != null)
                                Marker(
                                    point: _currentLocation!,
                                    width: 80,
                                    height: 80,
                                    child: const Icon(Icons.my_location, color: Colors.blueAccent, size: 30),
                                ),
                            ..._filteredVenues.map((venue) => Marker( // Use filteredVenues
                                point: venue.location,
                                width: 80,
                                height: 80,
                                child: GestureDetector(
                                    onTap: () {
                                      debugPrint('Tapped marker for ${venue.name}');
                                      Navigator.push(context, MaterialPageRoute(builder: (context) => VenueDetailsScreen(venue: venue)));
                                      },
                                    child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                            Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                                decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(5)),
                                                child: Text(venue.name.split(' ')[0], style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                                            ),
                                            const Icon(Icons.location_on, color: Colors.redAccent, size: 30),
                                        ],
                                    ),
                                ),
                            )),
                        ]),
                    ],
                ),
                Positioned(
                    top: 16,
                    left: 24,
                    right: 24,
                    child: Row(
                        children: [
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                decoration: InputDecoration(
                                  hintText: 'Search venues...',
                                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                                  suffixIcon: _searchController.text.isNotEmpty
                                      ? IconButton(
                                          icon: const Icon(Icons.clear, color: Colors.grey),
                                          onPressed: () {
                                            _searchController.clear();
                                          },
                                        )
                                      : null,
                                  filled: true,
                                  fillColor: Theme.of(context).colorScheme.surface.withOpacity(0.9),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                                  contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                                )
                              )
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton.icon(
                              onPressed: () {
                                debugPrint("Add button pressed, opening drawer");
                                Scaffold.of(context).openEndDrawer();
                                },
                              icon: const Icon(Icons.add),
                              label: const Text('Add'),
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blueAccent,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16)
                              ),
                            ),
                        ],
                    ),
                ),
            ],
        );
    }
}


// --- Screen: Map & Search List Screen (Stateful with Search) ---
// ... (MapAndSearchListScreen code unchanged) ...
class MapAndSearchListScreen extends StatefulWidget {
 const MapAndSearchListScreen({super.key}); // Removed venues parameter

  @override
  State<MapAndSearchListScreen> createState() => _MapAndSearchListScreenState();
}

class _MapAndSearchListScreenState extends State<MapAndSearchListScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Venue> _filteredVenues = mockVenues; // Use global mockVenues directly for now

  @override
  void initState() {
    super.initState();
     _filteredVenues = List.from(mockVenues); // Initialize with current global list
    _searchController.addListener(_filterVenues);
    // TODO: Add listener if using state management to update _filteredVenues when mockVenues changes globally
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterVenues);
    _searchController.dispose();
    super.dispose();
  }

  void _filterVenues() {
    final query = _searchController.text.toLowerCase();
    setState(() {
       // Filter from the global list, assumes it gets updated elsewhere
      _filteredVenues = mockVenues.where((venue) {
        final nameMatches = venue.name.toLowerCase().contains(query);
        final addressMatches = venue.address.toLowerCase().contains(query);
        return nameMatches || addressMatches;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        title: Text('Map & Search List', style: GoogleFonts.inter()), // Clarified title
        // Removed map toggle button as this screen is now secondary
      ),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search...',
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: Colors.grey),
                              onPressed: () {
                                _searchController.clear();
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () => Scaffold.of(context).openEndDrawer(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                  ),
                )
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: _filteredVenues.length,
                itemBuilder: (context, index) {
                  final venue = _filteredVenues[index];
                  return MapAndSearchListItem(venue: venue);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Custom Widget for the Map & Search List Item ---
// ... (MapAndSearchListItem code unchanged) ...
class MapAndSearchListItem extends StatelessWidget {
  final Venue venue;
  const MapAndSearchListItem({super.key, required this.venue});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => VenueDetailsScreen(venue: venue))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(venue.imageUrl, width: 70, height: 70, fit: BoxFit.cover,
                 errorBuilder: (context, error, stackTrace) => Container(width: 70, height: 70, color: Colors.grey[800], child: const Icon(Icons.error)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(venue.name, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(venue.address, style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[400])),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

// --- Screen: Bookings List Screen (Stateful with Search) ---
// ... (BookingsListScreen code unchanged) ...
class BookingsListScreen extends StatefulWidget {
   final List<Venue> venues; // Receive venues
  const BookingsListScreen({super.key, required this.venues});

  @override
  State<BookingsListScreen> createState() => _BookingsListScreenState();
}

class _BookingsListScreenState extends State<BookingsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  late List<Venue> _filteredVenues;

  @override
  void initState() {
    super.initState();
    _filteredVenues = widget.venues; // Initialize with passed venues
    _searchController.addListener(_filterVenues);
  }

   @override
  void didUpdateWidget(covariant BookingsListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.venues != oldWidget.venues) {
       _filterVenues(); // Re-filter if the source list changes
    }
  }


  @override
  void dispose() {
    _searchController.removeListener(_filterVenues);
    _searchController.dispose();
    super.dispose();
  }

  void _filterVenues() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredVenues = widget.venues.where((venue) { // Filter from widget.venues
        final nameMatches = venue.name.toLowerCase().contains(query);
        final addressMatches = venue.address.toLowerCase().contains(query);
        return nameMatches || addressMatches;
      }).toList();
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Turfs & Venues',
              style: GoogleFonts.inter(
                  fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search...',
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: Colors.grey),
                              onPressed: () {
                                _searchController.clear();
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () => Scaffold.of(context).openEndDrawer(), // Open drawer
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                  ),
                )
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: _filteredVenues.length,
                itemBuilder: (context, index) {
                  final venue = _filteredVenues[index];
                  return BookingVenueListItem(venue: venue);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Custom Widget for a Booking Venue List Item ---
// ... (BookingVenueListItem code unchanged) ...
class BookingVenueListItem extends StatelessWidget {
  final Venue venue;
  const BookingVenueListItem({super.key, required this.venue});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => VenueDetailsScreen(venue: venue))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(venue.imageUrl, width: 70, height: 70, fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(width: 70, height: 70, color: Colors.grey[800], child: const Icon(Icons.error)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(venue.openingHours, style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[400])),
                  const SizedBox(height: 4),
                  Text(venue.name, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(venue.address, style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[400])),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

// --- Screen: Venue Details ---
// --- UPDATED to match target UI ---
class VenueDetailsScreen extends StatelessWidget {
  final Venue venue;
  const VenueDetailsScreen({super.key, required this.venue});

  @override
  Widget build(BuildContext context) {
    // Filter bookings relevant to this venue
    final venueBookings = mockBookings.where((b) => b.venueId == venue.id).toList();
    // Find related events
    final venueEvents = mockEvents.where((e) => e.venueId == venue.id).toList();


    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: CustomAppBar(
            selectedIndex: 0, // Assume came from Map & Search or direct link
            onLogoTap: () {
                Navigator.pushAndRemoveUntil(
                   context,
                   MaterialPageRoute(builder: (context) => const MainScreen()),
                   (Route<dynamic> route) => false,
                );
             },
             scaffoldKey: GlobalKey<ScaffoldState>(), // Dummy key
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Row(
                  children: [
                    const Icon(Icons.arrow_back_ios, size: 16),
                    const SizedBox(width: 8),
                    Text('Map & Search', style: GoogleFonts.inter(color: Colors.grey[400])), // Match breadcrumb
                    const Text(' / '),
                    Text(venue.name, style: GoogleFonts.inter(fontWeight: FontWeight.bold))
                  ],
                ),
              ),
              const SizedBox(height: 24),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                 // Use the venue's specific header image
                child: Image.network(
                  venue.headerImageUrl,
                  height: 250,
                  width: double.infinity,
                  fit: BoxFit.cover,
                   errorBuilder: (context, error, stackTrace) => Container(
                     height: 250, width: double.infinity, color: Colors.grey[800],
                     child: const Center(child: Icon(Icons.stadium, color: Colors.grey, size: 60))),
                ),
              ),
              const SizedBox(height: 24),
              Text(venue.name, style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(venue.address, style: GoogleFonts.inter(fontSize: 16, color: Colors.grey[400])),
              const SizedBox(height: 24),

              // --- UPDATED Action Buttons ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildActionButton(context, Icons.calendar_today, 'Book Time Slot'),
                  _buildActionButton(context, Icons.image_outlined, 'View Gallery'), // Changed icon and text
                  _buildActionButton(context, Icons.directions, 'Get Directions'),
                ],
              ),
              // --------------------------
              const SizedBox(height: 32),

              Text('Venue Details', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              const Divider(color: Colors.grey),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Expanded(child: _buildDetailColumn('Description', venue.description)),
                   Expanded(child: _buildDetailColumn('Amenities', venue.amenities)),
                   // Renamed field used here
                   Expanded(child: _buildDetailColumn('Available Time Slots', venue.bookableTimeSlots)),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(color: Colors.grey),

              const SizedBox(height: 32),

              // --- UPDATED Available Bookings Header ---
               _buildAvailableBookingsHeader(context),
               // ------------------------------------
              const SizedBox(height: 16),

              // --- UPDATED Booking List ---
              // Display only bookings for THIS venue
              if (venueBookings.isEmpty)
                 Padding(
                   padding: const EdgeInsets.only(left: 8.0, bottom: 16.0),
                   child: Text("No available bookings found.", style: TextStyle(color: Colors.grey[500])),
                 )
               else
                 ListView.builder(
                   shrinkWrap: true,
                   physics: const NeverScrollableScrollPhysics(),
                   itemCount: venueBookings.length,
                   // TODO: Implement date filtering based on selected month/agenda view
                   itemBuilder: (context, index) => _buildBookingCard(context, venueBookings[index]),
                 ),
              // ----------------------------
              const SizedBox(height: 32),


              _buildSectionHeader(context, 'Upcoming Events', showAddButton: true),
              const SizedBox(height: 16),
              // Display only events for THIS venue
               if (venueEvents.isEmpty)
                  Padding(
                     padding: const EdgeInsets.only(left: 8.0, bottom: 16.0),
                     child: Text("No upcoming events at this venue.", style: TextStyle(color: Colors.grey[500])),
                  )
               else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: venueEvents.length,
                    itemBuilder: (context, index) => _buildEventCard(context, venueEvents[index]),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  // --- UPDATED Booking Card to match target UI ---
  Widget _buildBookingCard(BuildContext context, Booking booking) {
    final dayFormat = DateFormat('d MMM, EEE'); // e.g., 1 Nov, Sat
    final timeFormat = DateFormat('h:mm a'); // e.g., 6:00 AM
    final yearMonthFormat = DateFormat('MMMM yyyy'); // e.g., October 2025
    final fullDateTimeFormat = DateFormat('yyyy-MM-dd HH:mm'); // e.g., 2025-10-21 18:00

    // Find the corresponding review
    final review = mockReviews.firstWhere(
      (r) => r.bookingId == booking.id,
      orElse: () => Review(id: 'temp_${booking.id}', bookingId: booking.id),
    );

     // Check if this booking matches the one in the target image for highlighting
    final isTargetBooking = booking.id == 'US-003';


    return GestureDetector(
      onTap: () {
        debugPrint("Booking card tapped: ${booking.id}");
        showDialog(
          context: context,
          builder: (BuildContext dialogContext) {
            return BookingReviewDialog(booking: booking, review: review);
          },
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Only show month header maybe once, controlled outside this widget
            // Text(yearMonthFormat.format(booking.startTime), style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
            // const SizedBox(height: 12),
            // const Divider(color: Colors.grey),
            // const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween, // Align elements
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dayFormat.format(booking.startTime), // "1 Nov, Sat"
                      style: GoogleFonts.inter(color: Colors.grey[400]),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      // "2025-10-21 18:00 - 20:00"
                      '${fullDateTimeFormat.format(booking.startTime)} - ${DateFormat('HH:mm').format(booking.endTime)}',
                      style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
                // --- Highlighted Time Chip ---
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    // Conditional highlighting
                    color: isTargetBooking ? const Color(0xFF003D7A) : Colors.transparent, // Blue accent or none
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                     // "6:00 - 6:30 AM" (using actual times here)
                    '${timeFormat.format(booking.startTime)} - ${timeFormat.format(booking.endTime)}',
                    style: GoogleFonts.inter(
                       // Conditional text color
                      color: isTargetBooking ? Colors.lightBlueAccent : Colors.grey[400],
                      fontWeight: isTargetBooking ? FontWeight.bold : FontWeight.normal
                    ),
                  ),
                ),
                // ---------------------------
              ],
            )
          ],
        ),
      ),
    );
  }
 // --------------------------------------------

 // --- NEW: Header for Available Bookings ---
 Widget _buildAvailableBookingsHeader(BuildContext context) {
   String selectedAgenda = 'Agenda'; // Default value for dropdown

   return Row(
     mainAxisAlignment: MainAxisAlignment.spaceBetween,
     children: [
       Text('Available Bookings', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold)),
       Row(
         children: [
           // Search Button (using TextField for consistency)
           SizedBox(
             width: 150, // Constrain width
             height: 40, // Match button height
             child: TextField(
               decoration: InputDecoration(
                 hintText: 'Search',
                 prefixIcon: const Icon(Icons.search, size: 18, color: Colors.grey),
                 filled: true,
                 fillColor: Theme.of(context).colorScheme.surface.withOpacity(0.5),
                 contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                   focusedBorder: OutlineInputBorder( // Add focused border
                    borderRadius: BorderRadius.circular(8),
                     borderSide: const BorderSide(color: Colors.blueAccent),
                  ),
                  hintStyle: TextStyle(fontSize: 14, color: Colors.grey[500]),
               ),
                style: const TextStyle(fontSize: 14), // Adjust text size
                onChanged: (value) {
                  // TODO: Implement search logic for bookings
                },
             ),
           ),
           const SizedBox(width: 8),
           // Filter Button
           SizedBox(
             height: 40, // Match TextField height
             child: TextButton.icon(
               onPressed: () {},
               icon: const Icon(Icons.filter_list, size: 18, color: Colors.white),
               label: const Text('Filter', style: TextStyle(color: Colors.white)),
               style: TextButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.surface.withOpacity(0.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
               ),
             ),
           ),
            const SizedBox(width: 8),
           // Agenda Dropdown
            Container(
              height: 40, // Match button height
               padding: const EdgeInsets.symmetric(horizontal: 8),
               decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
               ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedAgenda,
                  icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                   dropdownColor: Theme.of(context).colorScheme.surface, // Match background
                   style: GoogleFonts.inter(color: Colors.white),
                  onChanged: (String? newValue) {
                     // TODO: Update state and filter logic based on selection
                     // setState(() { selectedAgenda = newValue!; });
                  },
                  items: <String>['Agenda', 'Month', 'Week'] // Example items
                      .map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value, style: const TextStyle(fontSize: 14)),
                    );
                  }).toList(),
                ),
              ),
            ),
           const SizedBox(width: 8),
           // Navigation Arrows
           Container(
             height: 40,
              decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
              ),
             child: Row(
               mainAxisSize: MainAxisSize.min,
               children: [
                 IconButton(
                    icon: const Icon(Icons.chevron_left, size: 20, color: Colors.white),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () { /* TODO: Implement previous date range */ },
                 ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, size: 20, color: Colors.white),
                    padding: EdgeInsets.zero,
                     constraints: const BoxConstraints(),
                    onPressed: () { /* TODO: Implement next date range */ },
                  ),
               ],
             ),
           ),
         ],
       ),
     ],
   );
 }
 // ------------------------------------


  // Action Button Helper (Updated to match target icons/text)
   Widget _buildActionButton(BuildContext context, IconData icon, String label) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: ElevatedButton.icon(
          onPressed: () {},
          icon: Icon(icon, size: 18),
          label: Text(label),
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.surface,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
             textStyle: GoogleFonts.inter(fontSize: 13), // Ensure text fits
          ),
        ),
      ),
    );
  }

  // Detail Column Helper (remains the same)
  Widget _buildDetailColumn(String title, String content) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.grey[400])),
          const SizedBox(height: 8),
          Text(content, style: GoogleFonts.inter(height: 1.5)),
        ],
      ),
    );
  }

  // Section Header Helper (remains the same)
  Widget _buildSectionHeader(BuildContext context, String title, {bool showAddButton = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold)),
        if (showAddButton)
          ElevatedButton.icon(onPressed: () {}, icon: const Icon(Icons.add), label: const Text('Add'), style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))))
        else
          Container() // Empty container if no add button
      ],
    );
  }

 // Event Card Helper (remains the same)
  Widget _buildEventCard(BuildContext context, Event event) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
                event.imageUrl.replaceAll('1200/600', '200/200'),
                width: 70,
                height: 70,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                  Container(width: 70, height: 70, color: Colors.grey[800], child: const Icon(Icons.error)),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(event.status, style: GoogleFonts.inter(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 12)),
              const SizedBox(height: 4),
              Text(event.title, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 4),
              Text(event.category, style: GoogleFonts.inter(color: Colors.grey[400])),
            ],
          ),
        ],
      ),
    );
  }
}

// --- Screen: Events List Screen (Stateful with Search) ---
// ... (EventsListScreen code remains the same as previous version) ...
class EventsListScreen extends StatefulWidget {
  const EventsListScreen({super.key});

  @override
  State<EventsListScreen> createState() => _EventsListScreenState();
}

class _EventsListScreenState extends State<EventsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Event> _filteredEvents = mockEvents;

   @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterEvents);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterEvents);
    _searchController.dispose();
    super.dispose();
  }

  void _filterEvents() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredEvents = mockEvents.where((event) {
        final titleMatches = event.title.toLowerCase().contains(query);
        final categoryMatches = event.category.toLowerCase().contains(query);
        return titleMatches || categoryMatches;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Events',
              style: GoogleFonts.inter(
                  fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search...',
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      suffixIcon: _searchController.text.isNotEmpty // Show clear icon if text is not empty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: Colors.grey),
                              onPressed: () {
                                _searchController.clear(); // Clear text
                                // _filterEvents(); // Listener automatically calls this
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () => Scaffold.of(context).openEndDrawer(), // Open drawer
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                  ),
                )
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: _filteredEvents.length,
                itemBuilder: (context, index) {
                  final event = _filteredEvents[index];
                  return EventListItem(event: event);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}


// --- Custom Widget for Event List Item ---
// ... (EventListItem code remains the same) ...
class EventListItem extends StatelessWidget {
  final Event event;
  const EventListItem({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => EventDetailsScreen(event: event))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(event.imageUrl.replaceAll('1200/600', '200/200'), width: 70, height: 70, fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(width: 70, height: 70, color: Colors.grey[800], child: const Icon(Icons.error)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.status,
                    style: GoogleFonts.inter(fontSize: 12, color: Colors.greenAccent, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(event.title, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(event.category, style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[400])),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}


// --- Screen: Event Details ---
// ... (EventDetailsScreen code remains the same) ...
class EventDetailsScreen extends StatelessWidget {
  final Event event;
  const EventDetailsScreen({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('d MMM yyyy, h:mm a');

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D0D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Text('Events', style: GoogleFonts.inter(color: Colors.grey[400])),
            const Text(' / '),
            Text(event.title, style: GoogleFonts.inter(fontWeight: FontWeight.bold))
          ],
        ),
        actions: const [
          CircleAvatar(backgroundImage: NetworkImage('https://picsum.photos/id/1005/100/100'), radius: 18),
          SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(event.imageUrl, height: 250, width: double.infinity, fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => 
                  Container(height: 250, width: double.infinity, color: Colors.grey[800], child: const Icon(Icons.error, size: 50)),
                ),
              ),
              const SizedBox(height: 24),
              
              Text(event.title, style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(
                mockVenues.firstWhere((v) => v.id == event.venueId, orElse: () => mockVenues.first).name,
                style: GoogleFonts.inter(fontSize: 16, color: Colors.grey[400]),
              ),
              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildActionButton(context, Icons.person_add_alt_1, 'Register'),
                  _buildActionButton(context, Icons.edit, 'Edit Event'),
                  _buildActionButton(context, Icons.share, 'Share Event'),
                ],
              ),
              const SizedBox(height: 32),
              
              const Divider(color: Colors.grey),
              const SizedBox(height: 16),

              Text('Event Details', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Expanded(child: _buildDetailColumn('Event Type', event.category)),
                   Expanded(child: _buildDetailColumn('Status', event.status)),
                   Expanded(child: _buildDetailColumn('Start Date & Time', dateFormat.format(event.startTime))),
                   Expanded(child: _buildDetailColumn('End Date & Time', dateFormat.format(event.endTime))),
                ],
              ),
              const SizedBox(height: 32),
              
              Text('Registration Information', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildDetailColumn('', event.registrationInfo),
              const SizedBox(height: 32),
              
              Text('Venue Details', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () {
                  final selectedVenue = mockVenues.firstWhere((v) => v.id == event.venueId, orElse: () => mockVenues.first);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => VenueDetailsScreen(venue: selectedVenue)));
                },
                child: Text(
                  mockVenues.firstWhere((v) => v.id == event.venueId, orElse: () => mockVenues.first).name,
                  style: GoogleFonts.inter(fontSize: 16, color: Colors.blueAccent, decoration: TextDecoration.underline),
                ),
              ),
              const SizedBox(height: 32),

              _buildSectionHeader(context, 'Event Registrations', showAddButton: true),
              const SizedBox(height: 16),
              
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: mockRegistrations.length,
                itemBuilder: (context, index) {
                  return RegistrationListItem(registration: mockRegistrations[index]);
                }
              ),
            ],
          ),
        ),
      ),
    );
  }
  // (All helper widgets for EventDetailsScreen are unchanged)
  Widget _buildActionButton(BuildContext context, IconData icon, String label) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: ElevatedButton.icon(
          onPressed: () {},
          icon: Icon(icon, size: 18),
          label: Text(label),
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.surface,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ),
    );
  }
  Widget _buildDetailColumn(String title, String content) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty)
            Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.grey[400])),
          if (title.isNotEmpty)
            const SizedBox(height: 8),
          Text(content, style: GoogleFonts.inter(height: 1.5)),
        ],
      ),
    );
  }
  Widget _buildSectionHeader(BuildContext context, String title, {bool showAddButton = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold)),
        if (showAddButton)
          ElevatedButton.icon(onPressed: () {}, icon: const Icon(Icons.add), label: const Text('Add'), style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))))
        else
          Row(
            children: [
              IconButton(onPressed: (){}, icon: const Icon(Icons.search)),
              TextButton(onPressed: (){}, child: const Text('Filter')),
            ],
          )
      ],
    );
  }
}

// --- Custom Widget for Registration List Item ---
// ... (RegistrationListItem code remains the same) ...
class RegistrationListItem extends StatelessWidget {
  final EventRegistration registration;
  const RegistrationListItem({super.key, required this.registration});
  @override
  Widget build(BuildContext context) {
    Color statusColor;
    switch (registration.status) {
      case 'CONFIRMED': statusColor = Colors.greenAccent; break;
      case 'AWAITING PAYMENT': statusColor = Colors.orangeAccent; break;
      default: statusColor = Colors.grey[400]!;
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(registration.status, style: GoogleFonts.inter(fontSize: 12, color: statusColor, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(registration.id, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          Text(registration.details, style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[400])),
        ],
      ),
    );
  }
}

// --- Screen: Athlete List Screen (Stateful with Search) ---
// ... (AthleteListScreen code remains the same) ...
class AthleteListScreen extends StatefulWidget {
  const AthleteListScreen({super.key});

  @override
  State<AthleteListScreen> createState() => _AthleteListScreenState();
}

class _AthleteListScreenState extends State<AthleteListScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Athlete> _filteredAthletes = mockAthletes;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterAthletes);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterAthletes);
    _searchController.dispose();
    super.dispose();
  }

  void _filterAthletes() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredAthletes = mockAthletes.where((athlete) {
        final nameMatches = athlete.name.toLowerCase().contains(query);
        final bioMatches = athlete.bio.toLowerCase().contains(query);
        final tagsMatches = athlete.tags.any((tag) => tag.toLowerCase().contains(query));
        return nameMatches || bioMatches || tagsMatches;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Athlete Profiles',
              style: GoogleFonts.inter(
                  fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search...',
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      suffixIcon: _searchController.text.isNotEmpty // Show clear icon if text is not empty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: Colors.grey),
                              onPressed: () {
                                _searchController.clear(); // Clear text
                                // _filterAthletes(); // Listener automatically calls this
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.filter_list, color: Colors.white),
                  label: const Text('Filter', style: TextStyle(color: Colors.white)),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () => Scaffold.of(context).openEndDrawer(), // Open drawer
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                  ),
                )
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: _filteredAthletes.length,
                itemBuilder: (context, index) {
                  final athlete = _filteredAthletes[index];
                  return AthleteListItem(athlete: athlete);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Custom Widget for Athlete List Item ---
// ... (AthleteListItem code remains the same) ...
class AthleteListItem extends StatelessWidget {
  final Athlete athlete;
  const AthleteListItem({super.key, required this.athlete});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => AthleteProfileScreen(athlete: athlete))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundImage: NetworkImage(athlete.profileImageUrl),
              onBackgroundImageError: (exception, stackTrace) => const Icon(Icons.error),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    athlete.tags.join(', ').toUpperCase(),
                    style: GoogleFonts.inter(fontSize: 10, color: Colors.blueAccent, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    athlete.bio,
                    style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[400]),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

// --- Screen: Athlete Profile Screen ---
// ... (AthleteProfileScreen code remains the same) ...
class AthleteProfileScreen extends StatelessWidget {
  final Athlete athlete;
  const AthleteProfileScreen({super.key, required this.athlete});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D0D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Text('Athletes', style: GoogleFonts.inter(color: Colors.grey[400])),
            const Text(' / '),
            Text(athlete.id, style: GoogleFonts.inter(fontWeight: FontWeight.bold))
          ],
        ),
        actions: const [
          CircleAvatar(backgroundImage: NetworkImage('https://picsum.photos/id/1005/100/100'), radius: 18),
          SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    CircleAvatar(radius: 60, backgroundImage: NetworkImage(athlete.profileImageUrl)),
                    const SizedBox(height: 16),
                    Text(athlete.name, style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildActionButton(context, Icons.edit, 'Edit Profile'),
                  _buildActionButton(context, Icons.upload, 'Upload Content'),
                  _buildActionButton(context, Icons.bar_chart, 'View Stats'),
                ],
              ),
              const SizedBox(height: 24),
              Text(athlete.bio, style: GoogleFonts.inter(fontSize: 16, height: 1.5, color: Colors.grey[300])),
              const SizedBox(height: 32),
              _buildProfileSection("Contact Information"),
               _buildDetailColumn('Email', athlete.email), 
              const SizedBox(height: 32),
              _buildProfileSection("Performance"),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildDetailColumn('Stats', athlete.stats)),
                  Expanded(child: _buildDetailColumn('Teams', athlete.teams)),
                  Expanded(child: _buildDetailColumn('Events Played', athlete.eventsPlayed)),
                ],
              ),
              const SizedBox(height: 32),
              _buildProfileSection("Highlight Reels"),
              Text(athlete.highlightReelUrl, style: GoogleFonts.inter(color: Colors.blueAccent, decoration: TextDecoration.underline)),
              const SizedBox(height: 32),
              _buildProfileSection("Achievements & Badges"),
              Text(athlete.achievements, style: GoogleFonts.inter(height: 1.5)),
            ],
          ),
        ),
      ),
    );
  }
  // (All helper widgets for AthleteProfileScreen are unchanged)
  Widget _buildProfileSection(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
         Text(title, style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
      ],
    );
  }
  Widget _buildActionButton(BuildContext context, IconData icon, String label) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: ElevatedButton.icon(
          onPressed: () {},
          icon: Icon(icon, size: 18),
          label: Text(label),
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.surface,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ),
    );
  }
  Widget _buildDetailColumn(String title, String content) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty)
            Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.grey[400])),
          if (title.isNotEmpty)
            const SizedBox(height: 8),
          Text(content, style: GoogleFonts.inter(height: 1.5)),
        ],
      ),
    );
  }
}

// --- Screen: Review List Screen (Stateful with Search) ---
// ... (ReviewListScreen code remains the same) ...
class ReviewListScreen extends StatefulWidget {
  const ReviewListScreen({super.key});

  @override
  State<ReviewListScreen> createState() => _ReviewListScreenState();
}

class _ReviewListScreenState extends State<ReviewListScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Review> _filteredReviews = mockReviews;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterReviews);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterReviews);
    _searchController.dispose();
    super.dispose();
  }

  void _filterReviews() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredReviews = mockReviews.where((review) {
        // Find the booking ID and check if it matches
        final booking = mockBookings.firstWhere(
          (b) => b.id == review.bookingId,
          orElse: () => mockBookings.first // Fallback, though ideally this wouldn't be needed
        );
        return booking.id.toLowerCase().contains(query);
      }).toList();
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reviews',
              style: GoogleFonts.inter(
                  fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by booking ID...',
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      suffixIcon: _searchController.text.isNotEmpty // Show clear icon if text is not empty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: Colors.grey),
                              onPressed: () {
                                _searchController.clear(); // Clear text
                                // _filterReviews(); // Listener automatically calls this
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () => Scaffold.of(context).openEndDrawer(), // Open drawer
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                  ),
                )
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: _filteredReviews.length,
                itemBuilder: (context, index) {
                  final review = _filteredReviews[index];
                  final booking = mockBookings.firstWhere(
                    (b) => b.id == review.bookingId, 
                    orElse: () => mockBookings.first
                  );
                  return ReviewListItem(review: review, booking: booking);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Custom Widget for Review List Item ---
// ... (ReviewListItem code remains the same) ...
class ReviewListItem extends StatelessWidget {
  final Review review;
  final Booking booking;
  const ReviewListItem({super.key, required this.review, required this.booking});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ReviewDetailsScreen(review: review, booking: booking))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(12)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(booking.id, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(booking.id, style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[400])),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.more_horiz, color: Colors.grey),
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}

// --- Screen: Review Details Screen ---
// ... (ReviewDetailsScreen code remains the same) ...
class ReviewDetailsScreen extends StatefulWidget {
  final Review review;
  final Booking booking;
  const ReviewDetailsScreen({super.key, required this.review, required this.booking});

  @override
  State<ReviewDetailsScreen> createState() => _ReviewDetailsScreenState();
}

class _ReviewDetailsScreenState extends State<ReviewDetailsScreen> {
  late double _facilityRating;
  late double _eventRating;
  late double _athleteRating;

  @override
  void initState() {
    super.initState();
    _facilityRating = widget.review.facilityRating;
    _eventRating = widget.review.eventRating;
    _athleteRating = widget.review.athleteRating;
  }

  @override
  Widget build(BuildContext context) {
    final venue = mockVenues.firstWhere((v) => v.id == widget.booking.venueId, orElse: () => mockVenues.first);
    final event = mockEvents.firstWhere((e) => e.id == widget.booking.eventId, orElse: () => mockEvents.first);
    final user = mockAthletes.firstWhere((u) => u.id == widget.booking.userId, orElse: () => mockAthletes.first);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D0D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Text('Reviews', style: GoogleFonts.inter(color: Colors.grey[400])),
            const Text(' / '),
            Text(widget.booking.id, style: GoogleFonts.inter(fontWeight: FontWeight.bold))
          ],
        ),
        actions: const [
          CircleAvatar(backgroundImage: NetworkImage('https://picsum.photos/id/1005/100/100'), radius: 18),
          SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
         child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.booking.title, style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(
                '${DateFormat('d MMMM yyyy').format(widget.booking.startTime)} - ${widget.booking.status}',
                style: GoogleFonts.inter(fontSize: 16, color: Colors.grey[400]),
              ),
              const SizedBox(height: 32),
              _buildProfileSection("Booking Details"),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildDetailColumn('Booking Date', DateFormat('d MMMM yyyy').format(widget.booking.startTime))),
                  Expanded(child: _buildDetailColumn('Status', widget.booking.status)),
                  Expanded(child: _buildDetailColumn('Payment Status', widget.booking.paymentStatus)),
                  Expanded(child: _buildDetailColumn('Amount', '\$${widget.booking.amount.toStringAsFixed(2)}')),
                ],
              ),
              const SizedBox(height: 32),
              _buildProfileSection("Rate Your Experience"),
              _buildRatingRow("How would you rate the facility?", "Turf/Venue rating", _facilityRating, (rating) {
                setState(() => _facilityRating = rating);
              }),
              _buildRatingRow("How would you rate the event organization?", "Event Rating", _eventRating, (rating) {
                setState(() => _eventRating = rating);
              }),
              _buildRatingRow("Rate your own or team performance", "Athlete Performance", _athleteRating, (rating) {
                setState(() => _athleteRating = rating);
              }),
              const SizedBox(height: 32),
              _buildProfileSection("Related Information"),
              _buildRelatedInfoCard(
                context: context,
                title: "User Details",
                child: RelatedUserTile(user: user),
              ),
              _buildRelatedInfoCard(
                context: context,
                title: "Venue Details",
                child: RelatedVenueTile(venue: venue),
              ),
              _buildRelatedInfoCard(
                context: context,
                title: "Event Details",
                child: RelatedEventTile(event: event),
              ),
            ],
          ),
        ),
      )
    );
  }
  // (All helper widgets for ReviewDetailsScreen are unchanged)
  Widget _buildProfileSection(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
         Text(title, style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
      ],
    );
  }
  Widget _buildDetailColumn(String title, String content) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty)
            Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.grey[400])),
          if (title.isNotEmpty)
            const SizedBox(height: 8),
          Text(content, style: GoogleFonts.inter(height: 1.5)),
        ],
      ),
    );
  }
  Widget _buildRatingRow(String question, String subtitle, double currentRating, Function(double) onRatingUpdate) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question, style: GoogleFonts.inter(fontSize: 16)),
          Text(subtitle, style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[400])),
          const SizedBox(height: 8),
          Row(
            children: List.generate(5, (index) {
              return IconButton(
                icon: Icon(
                  index < currentRating ? Icons.star : Icons.star_border,
                  color: index < currentRating ? Colors.amber : Colors.grey,
                ),
                onPressed: () {
                  onRatingUpdate(index + 1.0);
                },
              );
            }),
          ),
        ],
      ),
    );
  }
  Widget _buildRelatedInfoCard({required BuildContext context, required String title, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold)),
            Row(
              children: [
                IconButton(onPressed: () {}, icon: const Icon(Icons.search, size: 20)),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    textStyle: const TextStyle(fontSize: 12)
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        child,
        const SizedBox(height: 24),
      ],
    );
  }
}

// --- Custom Widget for Related User Tile ---
// ... (RelatedUserTile code remains the same) ...
class RelatedUserTile extends StatelessWidget {
  final Athlete user;
  const RelatedUserTile({super.key, required this.user});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundImage: NetworkImage(user.profileImageUrl),
            onBackgroundImageError: (exception, stackTrace) => const Icon(Icons.error),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(user.email, style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[400])),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }
}

// --- Custom Widget for Related Venue Tile ---
// ... (RelatedVenueTile code remains the same) ...
class RelatedVenueTile extends StatelessWidget {
  final Venue venue;
  const RelatedVenueTile({super.key, required this.venue});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(venue.imageUrl, width: 50, height: 50, fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => 
                Container(width: 50, height: 50, color: Colors.grey[800], child: const Icon(Icons.error)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(venue.name, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(venue.description, style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[400]), maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }
}

// --- Custom Widget for Related Event Tile ---
// ... (RelatedEventTile code remains the same) ...
class RelatedEventTile extends StatelessWidget {
  final Event event;
  const RelatedEventTile({super.key, required this.event});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(event.imageUrl.replaceAll('1200/600', '200/200'), width: 50, height: 50, fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => 
                Container(width: 50, height: 50, color: Colors.grey[800], child: const Icon(Icons.error)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(event.category, style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[400])),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }
}

// --- Widget: Add Venue Drawer ---
// --- UPDATED with Controllers and Submit Logic ---
class AddVenueDrawer extends StatefulWidget {
  final Function(Venue) onAddVenue; // Callback function
  const AddVenueDrawer({super.key, required this.onAddVenue});

  @override
  State<AddVenueDrawer> createState() => _AddVenueDrawerState();
}

class _AddVenueDrawerState extends State<AddVenueDrawer> {
  final _formKey = GlobalKey<FormState>(); // For form validation (optional but good practice)
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _geoLocationController = TextEditingController(); // For lat,lng input
  final _amenitiesController = TextEditingController();
  final _timeSlotsController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime? _createdAt; // For date picker

 @override
 void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _geoLocationController.dispose();
    _amenitiesController.dispose();
    _timeSlotsController.dispose();
    _descriptionController.dispose();
    super.dispose();
 }

  void _submitForm() {
    // Basic validation example - check if form is valid if using validators
    // if (!(_formKey.currentState?.validate() ?? false)) {
    //   return;
    // }

    if (_nameController.text.isEmpty || _addressController.text.isEmpty) {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name and Address are required!'), backgroundColor: Colors.redAccent),
      );
      return;
    }

    // --- Simulate creating a new venue ---
    LatLng location = const LatLng(23.8, 90.4); // Default location placeholder
    try {
      final parts = _geoLocationController.text.split(',');
      if (parts.length == 2) {
        final lat = double.tryParse(parts[0].trim());
        final lng = double.tryParse(parts[1].trim());
        if (lat != null && lng != null) {
          location = LatLng(lat, lng);
        }
      }
    } catch (e) {
      debugPrint("Error parsing GeoLocation: $e");
    }

    final newVenue = Venue(
      id: 'v${Random().nextInt(1000) + mockVenues.length}',
      name: _nameController.text,
      address: _addressController.text,
      imageUrl: 'https://picsum.photos/id/${Random().nextInt(100) + 300}/200/200',
       // Make header image same as list image for simplicity when adding
      headerImageUrl: 'https://picsum.photos/id/${Random().nextInt(100) + 300}/1200/600',
      location: location,
      openingHours: 'Not Specified Yet', // Add field or use default
      description: _descriptionController.text,
      amenities: _amenitiesController.text,
      bookableTimeSlots: _timeSlotsController.text,
    );

    widget.onAddVenue(newVenue); // Call the callback function

    Navigator.pop(context); // Close drawer
  }


  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form( // Wrap with Form widget
          key: _formKey,
          child: ListView(
            children: [
              Text(
                'Add Venue', // Changed title slightly
                style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              _buildTextField('Name', controller: _nameController),
              _buildTextField('Address', controller: _addressController),
              _buildTextField('GeoLocation (lat,lng)', controller: _geoLocationController),
              _buildTextField('Amenities', controller: _amenitiesController, maxLines: 3),
              _buildImagePicker('Main Photo'), // Image picking UI only for now
              _buildImagePicker('Gallery'),   // Image picking UI only for now
              _buildTextField('Bookable Time Slots', controller: _timeSlotsController, maxLines: 3),
              _buildTextField('Description', controller: _descriptionController, maxLines: 5),
              _buildDatePicker('Created At', context),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Cancel', style: TextStyle(color: Colors.grey[400])),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _submitForm, // Call submit function
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Submit'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Updated to accept controller
  Widget _buildTextField(String label, {required TextEditingController controller, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.inter(color: Colors.grey[400])),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller, // Use the passed controller
            maxLines: maxLines,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFF1A1A1A),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              hintText: 'Enter $label',
              hintStyle: TextStyle(color: Colors.grey[600]),
            ),
             // Basic validation example
             validator: (value) {
                if (label == 'Name' || label == 'Address') { // Required fields
                   if (value == null || value.isEmpty) {
                      return 'Please enter a $label';
                   }
                }
                return null; // Return null if valid
              },
          ),
        ],
      ),
    );
  }

   // Image Picker - UI only for now
  Widget _buildImagePicker(String label) {
     return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.inter(color: Colors.grey[400])),
          const SizedBox(height: 8),
          InkWell(
             onTap: () {
               debugPrint("Image picker tapped for $label");
               // TODO: Implement image picking logic (e.g., using image_picker package)
             },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.image_outlined, color: Colors.grey),
                  const SizedBox(width: 12),
                  Text('Choose an image...', style: TextStyle(color: Colors.grey[500])),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

   // Date Picker - Updates _createdAt state variable
   Widget _buildDatePicker(String label, BuildContext context) {
     final DateFormat displayFormat = DateFormat('d MMMM yyyy'); // Format to display date

     return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.inter(color: Colors.grey[400])),
          const SizedBox(height: 8),
           InkWell(
              onTap: () async {
                 debugPrint("Date picker tapped for $label");
                 DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: _createdAt ?? DateTime.now(), // Use selected date or now
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2101),
                    builder: (context, child) {
                      return Theme(
                        data: ThemeData.dark().copyWith(
                           colorScheme: const ColorScheme.dark(
                              primary: Colors.blueAccent,
                              onPrimary: Colors.white,
                              surface: Color(0xFF1A1A1A),
                              onSurface: Colors.white,
                           ),
                           dialogBackgroundColor:const Color(0xFF0D0D0D),
                        ),
                        child: child!,
                      );
                    }
                 );
                 if (pickedDate != null && pickedDate != _createdAt) {
                    debugPrint("Date selected: $pickedDate");
                    setState(() { // Update the state variable to store the date
                       _createdAt = pickedDate;
                    });
                 }
              },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, color: Colors.grey),
                  const SizedBox(width: 12),
                  // Display selected date or placeholder
                  Text(
                     _createdAt != null ? displayFormat.format(_createdAt!) : 'Select date...',
                     style: TextStyle(color: _createdAt != null ? Colors.white : Colors.grey[500])
                  ),
                ],
              ),
            ),
           ),
        ],
      ),
    );
  }
}


// --- Helper Dialog for Booking Review ---
class BookingReviewDialog extends StatefulWidget {
  final Booking booking;
  final Review review;

  const BookingReviewDialog({super.key, required this.booking, required this.review});

  @override
  State<BookingReviewDialog> createState() => _BookingReviewDialogState();
}

class _BookingReviewDialogState extends State<BookingReviewDialog> {
   late double _facilityRating;
   late double _eventRating;
   late double _athleteRating;

   @override
   void initState() {
     super.initState();
     _facilityRating = widget.review.facilityRating;
     _eventRating = widget.review.eventRating;
     _athleteRating = widget.review.athleteRating;
   }


  @override
  Widget build(BuildContext context) {
     // Find related data (needed for the dialog content)
     final venue = mockVenues.firstWhere((v) => v.id == widget.booking.venueId, orElse: () => mockVenues.first);
     final event = mockEvents.firstWhere((e) => e.id == widget.booking.eventId, orElse: () => mockEvents.first);
     final user = mockAthletes.firstWhere((u) => u.id == widget.booking.userId, orElse: () => mockAthletes.first);

    return AlertDialog(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor, // Dark background
      contentPadding: const EdgeInsets.all(16),
      titlePadding: const EdgeInsets.fromLTRB(16, 16, 8, 0), // Adjust title padding
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24), // Control dialog margins
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(widget.booking.id, style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
          IconButton(
            padding: EdgeInsets.zero, // Remove default padding
            constraints: const BoxConstraints(), // Remove default constraints
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          )
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
             Text(widget.booking.title, style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold)),
             const SizedBox(height: 4),
             Text(
               '${DateFormat('d MMMM yyyy').format(widget.booking.startTime)} - ${widget.booking.status}',
               style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[400]),
             ),
             const SizedBox(height: 16),
             const Divider(color: Colors.grey),
             _buildProfileSection("Booking Details"), // Using helper
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildDetailColumn('Booking Date', DateFormat('d MMMM yyyy').format(widget.booking.startTime))),
                  Expanded(child: _buildDetailColumn('Status', widget.booking.status)),
                  Expanded(child: _buildDetailColumn('Payment Status', widget.booking.paymentStatus)),
                  Expanded(child: _buildDetailColumn('Amount', '\$${widget.booking.amount.toStringAsFixed(2)}')),
                ],
              ),

             const SizedBox(height: 16),
             const Divider(color: Colors.grey),
             _buildProfileSection("Rate Your Experience"), // Using helper
              _buildRatingRow("How would you rate the facility?", "Turf/Venue rating", _facilityRating, (rating) {
                setState(() => _facilityRating = rating); // Update dialog state
              }),
              _buildRatingRow("How would you rate the event organization?", "Event Rating", _eventRating, (rating) {
                setState(() => _eventRating = rating); // Update dialog state
              }),
              _buildRatingRow("Rate your own or team performance", "Athlete Performance", _athleteRating, (rating) {
                setState(() => _athleteRating = rating); // Update dialog state
              }),

             const SizedBox(height: 16),
             const Divider(color: Colors.grey),
             _buildProfileSection("Related Information"), // Using helper

             // Use simplified tiles for dialog brevity
             _buildRelatedInfoTile(
                icon: Icons.person_outline,
                title: user.name,
                subtitle: user.email),
             _buildRelatedInfoTile(
                icon: Icons.location_on_outlined,
                title: venue.name,
                subtitle: venue.address),
             _buildRelatedInfoTile(
                icon: Icons.event_outlined,
                title: event.title,
                subtitle: event.category),

             const SizedBox(height: 20),

             // Add a submit button for the review
             Center(
               child: ElevatedButton(
                 onPressed: () {
                    // TODO: Implement actual review submission logic
                    // Update the global mockReviews list (simple simulation)
                     int reviewIndex = mockReviews.indexWhere((r) => r.bookingId == widget.booking.id);
                     if (reviewIndex != -1) {
                        mockReviews[reviewIndex] = Review(
                           id: widget.review.id,
                           bookingId: widget.booking.id,
                           facilityRating: _facilityRating,
                           eventRating: _eventRating,
                           athleteRating: _athleteRating,
                        );
                     } else {
                        // Optionally add a new review if one didn't exist
                        // mockReviews.add(Review(...));
                     }


                    debugPrint("Review Submitted/Updated: F:$_facilityRating, E:$_eventRating, A:$_athleteRating for ${widget.booking.id}");
                    ScaffoldMessenger.of(context).showSnackBar(
                       const SnackBar(content: Text('Review Submitted/Updated (Simulated)')),
                    );
                   Navigator.of(context).pop(); // Close dialog
                 },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                  ),
                 child: const Text("Submit Review"),
               ),
             )
          ],
        ),
      ),
      actions: [ // Optional: Add actions if needed, though submit is in content
        // TextButton(
        //   child: const Text('Close'),
        //   onPressed: () {
        //     Navigator.of(context).pop();
        //   },
        // ),
      ],
    );
  }

  // --- Helper methods copied/adapted for Dialog State ---
   Widget _buildProfileSection(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
         Text(title, style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
      ],
    );
  }
   Widget _buildDetailColumn(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, right: 8.0), // Add padding between columns
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty)
            Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey[400])),
          if (title.isNotEmpty)
            const SizedBox(height: 4),
          Text(content, style: GoogleFonts.inter(height: 1.4, fontSize: 13)),
        ],
      ),
    );
  }
   Widget _buildRatingRow(String question, String subtitle, double currentRating, Function(double) onRatingUpdate) {
     return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question, style: GoogleFonts.inter(fontSize: 14)),
          Text(subtitle, style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[400])),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: List.generate(5, (index) {
              return InkWell(
                 onTap: () => onRatingUpdate(index + 1.0),
                 child: Padding( // Add padding around icon for easier tap
                   padding: const EdgeInsets.all(4.0),
                   child: Icon(
                      index < currentRating ? Icons.star : Icons.star_border,
                      color: index < currentRating ? Colors.amber : Colors.grey,
                      size: 24,
                    ),
                 ),
              );
            }),
          ),
        ],
      ),
    );
  }

   // Simplified tile for dialog related info
   Widget _buildRelatedInfoTile({required IconData icon, required String title, required String subtitle}) {
      return Container(
         margin: const EdgeInsets.only(bottom: 8),
         padding: const EdgeInsets.all(12),
         decoration: BoxDecoration(
           color: Theme.of(context).colorScheme.surface.withOpacity(0.5), // Slightly lighter
           borderRadius: BorderRadius.circular(8),
         ),
         child: Row(
           children: [
             Icon(icon, color: Colors.grey[400], size: 20),
             const SizedBox(width: 12),
             Expanded(
               child: Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   Text(title, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold)),
                   const SizedBox(height: 2),
                   Text(subtitle, style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[400]), maxLines: 1, overflow: TextOverflow.ellipsis),
                 ],
               ),
             ),
             Icon(Icons.chevron_right, color: Colors.grey[600], size: 18),
           ],
         ),
      );
   }
  // --- End of helper methods ---
}

