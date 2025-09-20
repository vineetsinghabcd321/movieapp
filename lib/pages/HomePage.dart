import 'dart:async';
import 'package:flutter/material.dart';
import 'package:movieapp/models/models.dart';
import 'package:movieapp/pages/account_page.dart';
import 'package:movieapp/pages/explore_page.dart';
import 'package:movieapp/service/data_fetch.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  List<MovieModel> _searchResults = [];
  List<MovieModel> _allMovies = []; // all movies are stores here
  List<MovieModel> movies = []; // and filtered movies are shown here

  bool _loading = true;
  String? _errorMessage;

  String cleanTitle(String? title) {
    if (title == null || title.isEmpty) return 'No Title';
    String cleaned = title.replaceAll(
      RegExp(r'[#@!$%^&*()_+=\[\]{};:"\\|,.<>\/?~-]'),
      '',
    );
    cleaned = cleaned.replaceAll('"', '');
    cleaned = cleaned.trim();
    return cleaned.isEmpty ? 'No Title' : cleaned;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  // 🟢 API: Search movies by title
  void fetchMoviesByQuery(String query) async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final results = await MovieService().getMovies(query);
      setState(() {
        _searchResults = results;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _errorMessage = 'Error: $e';
        _searchResults = [];
      });
    }
  }

  void _fetchAllMovies() async {
    setState(() => _loading = true);
    try {
      final results = await MovieService().getMovies("");
      setState(() {
        _allMovies = results; // Sabhi movies store karo
        movies = results; // Shuruat me sabhi dikhayein
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  void initState() {
    super.initState();
    _fetchAllMovies();
  }

  void _searchMovies(String query) {
    final filtered = _allMovies
        .where(
          (movie) =>
              (movie.title?.toLowerCase().contains(query.toLowerCase()) ??
              false),
        )
        .toList();
    setState(() {
      movies = filtered;
    });
  }

  @override
  Widget build(BuildContext context) {
    final movieList = _searchController.text.isEmpty ? movies : _searchResults;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Center(
          child: Text(
            'Latest Movie',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 35,
            ),
          ),
        ),
        backgroundColor: const Color.fromARGB(90, 0, 0, 0),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(
              child: Text(
                _errorMessage!,
                style: TextStyle(color: Colors.red, fontSize: 18),
              ),
            )
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    children: [
                      // 🟢 Search bar
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: Colors.grey,
                        ),
                        height: 60,
                        width: 380,
                        margin: EdgeInsets.all(20),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 20.0),
                          child: Row(
                            children: [
                              Icon(Icons.search, size: 30),
                              SizedBox(width: 20),
                              Expanded(
                                child: TextField(
                                  onChanged: (value) {
                                    _searchMovies(value);
                                  },
                                  decoration: InputDecoration(
                                    hintText: 'Search Movie',
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // 🟢 Section Title
                      Padding(
                        padding: const EdgeInsets.only(left: 19.0, bottom: 19),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _searchController.text.isEmpty
                                  ? 'Trending Movies'
                                  : 'Search Results',
                              style: TextStyle(
                                fontFamily: 'Pacifico',
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // 🟢 Empty list message
                if (movieList.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Text(
                        'No movies found',
                        style: TextStyle(color: Colors.white, fontSize: 18),
                      ),
                    ),
                  )
                else
                  SliverGrid(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final movie = movieList[index];
                      return Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.grey.shade200,
                        ),
                        margin: EdgeInsets.all(4),
                        child: Column(
                          children: [
                            Expanded(
                              child:
                                  movie.verticalPoster != null &&
                                      movie.verticalPoster!.isNotEmpty
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.network(
                                        movie.verticalPoster!,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                              return Icon(
                                                Icons.broken_image,
                                                size: 50,
                                              );
                                            },
                                      ),
                                    )
                                  : Icon(Icons.broken_image, size: 50),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: Text(
                                cleanTitle(movie.title),
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: Colors.black),
                              ),
                            ),
                          ],
                        ),
                      );
                    }, childCount: movieList.length),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.7,
                        ),
                  ),
              ],
            ),
      // 🟢 Bottom NavBar
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: TextStyle(color: Colors.white, fontSize: 23),
        unselectedLabelStyle: TextStyle(color: Colors.grey, fontSize: 20),
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_filled, color: Colors.white, size: 30),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ExploreScreen()),
                );
              },
              child: Icon(
                Icons.explore_off_outlined,
                size: 30,
                color: Colors.white,
              ),
            ),
            label: 'Explore',
          ),
          BottomNavigationBarItem(
            icon: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => Profilepage()),
                );
              },
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => Profilepage()),
                  );
                },
                child: Icon(
                  Icons.account_box_outlined,
                  size: 30,
                  color: Colors.white,
                ),
              ),
            ),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}
