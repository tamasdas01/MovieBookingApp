import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:movieapp/pages/detail_page.dart';
import 'package:movieapp/services/shared_pref.dart';
import 'package:shimmer/shimmer.dart';

// 1. MOVIE MODEL: To structure our data cleanly.
class Movie {
  final String title;
  final String genres;
  final String posterUrl;
  final String description;
  final String price;

  Movie({
    required this.title,
    required this.genres,
    required this.posterUrl,
    required this.description,
    required this.price,
  });
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  // 2. STATE VARIABLES: For loading state and user/movie data.
  String? profile, name;
  bool _isLoading = true;

  final List<String> carouselImageUrls = [
    "images/infinity.webp",
    'images/srk.jpg',
    "images/open.jpg",
  ];

  List<Movie> trendingMovies = [];

  // 3. FAKE API CALL: Simulates fetching data from the internet.
  Future<void> _fetchData() async {
    // Fetch user data first
    name = await SharedPreferenceHelper().getUserName();
    profile = await SharedPreferenceHelper().getUserProfile();

    // Wait for 2 seconds to simulate a network call for movies
    await Future.delayed(const Duration(seconds: 2));

    // This is where you would normally make an HTTP request (e.g., to TMDB)
    // For now, we use mock data.
    trendingMovies = [
      Movie(
        title: "Infinity War",
        genres: "Action, Thriller",
        posterUrl: "images/infinity.webp",
        description:
        "As the Avengers and their allies have continued to protect the world from threats too large for any one hero to handle, a new danger has emerged from the cosmic shadows: Thanos...",
        price: '50',
      ),
      Movie(
        title: "Shutter Island",
        genres: "Thriller, Mystery",
        posterUrl: "images/shut.jpg",
        description:
        "In 1954, a U.S. Marshal investigates the disappearance of a murderer who escaped from a hospital for the criminally insane.",
        price: '45',
      ),
      Movie(
        title: "Oppenheimer",
        genres: "Drama, History",
        posterUrl: "images/open.jpg",
        description:
        "The story of American scientist J. Robert Oppenheimer and his role in the development of the atomic bomb.",
        price: '60',
      )
    ];

    // Update the state to rebuild the UI with the fetched data
    setState(() {
      _isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea( // Use SafeArea to avoid UI overlapping with status bar
        child: SingleChildScrollView( // Makes the column scrollable if content overflows
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- HEADER ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Row(
                    children: [
                      // 4. IMPROVED GREETING: Handles loading and null names gracefully
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isLoading ? "Hello..." : "Hello, ${name ?? 'Guest'}",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22.0,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            "Welcome To SnapMovies",
                            style: TextStyle(
                              color: Color(0xffedb41d),
                              fontSize: 16.0,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(60),
                        child: Image.asset(
                          "images/boy.jpg",
                          height: 50,
                          width: 50,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30.0),

                // --- CAROUSEL ---
                CarouselSlider.builder(
                  itemCount: carouselImageUrls.length,
                  itemBuilder: (context, index, realIndex) {
                    final url = carouselImageUrls[index];
                    return Container(
                      width: MediaQuery.of(context).size.width,
                      margin: EdgeInsets.symmetric(horizontal: 5.0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset(url, fit: BoxFit.cover),
                      ),
                    );
                  },
                  options: CarouselOptions(
                    height: 220, // Adjusted height
                    autoPlay: true,
                    enlargeCenterPage: true,
                    aspectRatio: 16 / 9,
                    viewportFraction: 0.85, // Shows a peek of the next/prev items
                  ),
                ),
                const SizedBox(height: 30.0),

                // --- TRENDING SECTION ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Text(
                    "Trending Today", // Simpler title
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 20.0),

                // 5. CONDITIONAL UI: Show Shimmer while loading, or Movie list when done.
                _isLoading
                    ? _buildTrendingShimmer()
                    : Container(
                  height: 260,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: trendingMovies.length,
                    padding: EdgeInsets.only(left: 20.0),
                    itemBuilder: (context, index) {
                      final movie = trendingMovies[index];
                      return MovieCard(movie: movie); // Using our reusable widget
                    },
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 6. SHIMMER WIDGET: The loading animation for the trending list.
  Widget _buildTrendingShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[900]!,
      highlightColor: Colors.grey[800]!,
      child: Container(
        height: 260,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 3, // Number of shimmer placeholders
          padding: EdgeInsets.only(left: 20.0),
          itemBuilder: (context, index) {
            return Container(
              width: 200,
              margin: EdgeInsets.only(right: 20.0),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(20),
              ),
            );
          },
        ),
      ),
    );
  }
}

// 7. REUSABLE WIDGET: Cleaner, more maintainable code.
class MovieCard extends StatelessWidget {
  final Movie movie;
  const MovieCard({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailPage(
              image: movie.posterUrl,
              name: movie.title,
              shortdetail: movie.genres,
              moviedetail: movie.description,
              price: movie.price,
            ),
          ),
        );
      },
      child: Container(
        width: 200,
        margin: EdgeInsets.only(right: 20.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                movie.posterUrl,
                height: 260,
                width: 200,
                fit: BoxFit.cover,
              ),
            ),
            Container(
              height: 260,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.9)],
                  stops: [0.6, 1.0],
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      movie.genres,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14.0,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}