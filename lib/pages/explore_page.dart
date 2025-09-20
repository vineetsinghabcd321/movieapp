import 'package:flutter/material.dart';
import 'package:movieapp/models/models.dart';
import 'package:movieapp/service/data_fetch.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final MovieService _movieService = MovieService();
  List<MovieModel> movies = [];
  List<MovieModel> _allMovies = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchAllMovies();
  }

  /// Fetch initial movies
  void _fetchAllMovies() async {
    setState(() => _loading = true);
    try {
      // ✅ page "1" default pass kiya hai ("" ki jagah)
      final results = await _movieService.getMovies("1");
      setState(() {
        _allMovies = results;
        movies = results;
        _loading = false;
      });
    } catch (e) {
      print("Error: $e");
      setState(() => _loading = false);
    }
  }

  /// Clean titles (remove symbols)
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

  /// Local search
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

  /// Fetch more movies (pagination ya load more ke liye)
  Future<void> fetchMovies() async {
    try {
      // ✅ Agar empty hai to 1 bhejna, warna length
      final page = movies.isEmpty ? "1" : movies.length.toString();
      final result = await MovieService().getMovies(page);
      print("fetch movies: ${result.length}");
      setState(() {
        movies = result;
        _loading = false;
      });
    } catch (e) {
      print("Error fetching movies: $e");
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Colors.black,
        title: const Center(
          child: Padding(
            padding: EdgeInsets.only(right: 30.0),
            child: Text('Explore ', style: TextStyle(color: Colors.white)),
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : movies.isEmpty
          ? const Center(
              child: Text(
                "No Movies Found",
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            )
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 🔎 Search bar
                      Padding(
                        padding: const EdgeInsets.only(left: 10.0),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.black, width: 2),
                            borderRadius: BorderRadius.circular(20),
                            color: Colors.grey,
                          ),
                          height: 55,
                          width: double.infinity,
                          margin: const EdgeInsets.all(10),
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.search,
                                color: Colors.black,
                                size: 30,
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: TextField(
                                  onChanged: (value) {
                                    _searchMovies(value);
                                  },
                                  decoration: const InputDecoration(
                                    hintText: 'Search Movie',
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),
                      const Padding(
                        padding: EdgeInsets.only(left: 10.0),
                        child: Text(
                          'Explore Movies',
                          style: TextStyle(
                            color: Colors.white,
                            fontFamily: 'Pacifico',
                            fontSize: 30,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),

                // 🎬 Movies Grid
                SliverGrid(
                  delegate: SliverChildBuilderDelegate((
                    BuildContext context,
                    int index,
                  ) {
                    final movie = movies[index];
                    return Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: Colors.white,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Expanded(
                            child:
                                movie.verticalPoster != null &&
                                    movie.verticalPoster!.isNotEmpty
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.network(
                                      movie.verticalPoster ?? '',
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                            return const Center(
                                              child: Icon(
                                                Icons.broken_image,
                                                color: Colors.white,
                                                size: 50,
                                              ),
                                            );
                                          },
                                    ),
                                  )
                                : const Center(
                                    child: Icon(
                                      Icons.broken_image,
                                      color: Colors.white,
                                      size: 50,
                                    ),
                                  ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4),
                            child: Text(
                              cleanTitle(movie.title ?? 'No Title'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }, childCount: movies.length),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: .7,
                  ),
                ),
              ],
            ),
    );
  }
}
