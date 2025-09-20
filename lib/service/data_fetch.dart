import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:movieapp/models/models.dart';

class MovieService {
  Future<List<MovieModel>> getMovies(String query) async {
    final String url =
        "https://streaming-availability.p.rapidapi.com/shows/search/filters"
        "?country=in&show_type=movie&title=$query";

    final response = await http.get(
      Uri.parse(url),
      headers: {
        "X-RapidAPI-Key": "dbf2e1c993msh9d336f93c3e9246p1bdf45jsnde7a80806655",
        "X-RapidAPI-Host": "streaming-availability.p.rapidapi.com",
      },
    );

    print('Status code: ${response.statusCode}');
    print('Response body: ${response.body}');

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      print('Decoded JSON: $jsonData');

      List<MovieModel> movies = [];
      if (jsonData['shows'] != null && jsonData['shows'] is List) {
        // Agar array hai
        movies = (jsonData['shows'] as List)
            .map((e) => MovieModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (jsonData is Map<String, dynamic> &&
          jsonData.containsKey('itemType')) {
        // Agar single object hai
        movies = [MovieModel.fromJson(jsonData)];
      } else {
        print("No movies found in the response");
      }
      return movies;
    } else {
      throw Exception("Failed to load movies: ${response.statusCode}");
    }
  }
}
