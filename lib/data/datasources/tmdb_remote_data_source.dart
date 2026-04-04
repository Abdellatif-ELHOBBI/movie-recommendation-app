import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/config/api_constants.dart';
import '../models/movie_model.dart';
import 'package:flutter/foundation.dart'; // Just for debugPrint if needed

abstract class TMDBRemoteDataSource {
  Future<List<MovieModel>> getPopularMovies();
  Future<List<MovieModel>> getTrendingMovies();
  Future<List<MovieModel>> getTrendingTvSeries();
  Future<List<MovieModel>> searchMovies(String query);
  Future<dynamic> getMovieDetails(int id);
  Future<List<MovieModel>> getMovieRecommendations(int movieId);
  Future<List<MovieModel>> searchByGenre(int genreId);
  Future<List<Map<String, dynamic>>> getMovieReviews(int movieId);
}

class TMDBRemoteDataSourceImpl implements TMDBRemoteDataSource {
  final http.Client client;

  TMDBRemoteDataSourceImpl({required this.client});

  @override
  Future<List<MovieModel>> getPopularMovies() async {
    final response = await client.get(
      Uri.parse('${ApiConstants.tmdbBaseUrl}/movie/popular?api_key=${ApiConstants.tmdbApiKey}&language=fr-FR&page=1'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['results'] as List).map((m) => MovieModel.fromJson(m)).toList();
    } else {
      throw Exception('Failed to load popular movies');
    }
  }

  @override
  Future<List<MovieModel>> getTrendingMovies() async {
    final response = await client.get(
      Uri.parse('${ApiConstants.tmdbBaseUrl}/trending/movie/week?api_key=${ApiConstants.tmdbApiKey}&language=fr-FR'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['results'] as List).map((m) => MovieModel.fromJson(m)).toList();
    } else {
      throw Exception('Failed to load trending movies');
    }
  }

  @override
  Future<List<MovieModel>> getTrendingTvSeries() async {
    final response = await client.get(
      Uri.parse('${ApiConstants.tmdbBaseUrl}/trending/tv/week?api_key=${ApiConstants.tmdbApiKey}&language=fr-FR'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['results'] as List).map((m) => MovieModel.fromJson(m)).toList();
    } else {
      throw Exception('Failed to load trending tv series');
    }
  }

  @override
  Future<List<MovieModel>> searchMovies(String query) async {
    final response = await client.get(
      Uri.parse('${ApiConstants.tmdbBaseUrl}/search/movie?api_key=${ApiConstants.tmdbApiKey}&language=fr-FR&query=$query&page=1'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['results'] as List).map((m) => MovieModel.fromJson(m)).toList();
    } else {
      throw Exception('Failed to search movies');
    }
  }

  @override
  Future<dynamic> getMovieDetails(int id) async {
    final response = await client.get(
      Uri.parse('${ApiConstants.tmdbBaseUrl}/movie/$id?api_key=${ApiConstants.tmdbApiKey}&language=fr-FR&append_to_response=credits,videos'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      // We will let the repository handle the parsing if MovieDetailsModel is missing, otherwise we use MovieDetailsModel.fromJson
      // Assuming MovieDetailsModel exists per previous state. Let's try MovieDetailsModel.fromJson(data)
      // Actually if we just import it: it's in models/movie_details_model.dart. If not, dynamic helps bypass temporarily.
      return data;
    } else {
      throw Exception('Failed to load movie details');
    }
  }

  @override
  Future<List<MovieModel>> getMovieRecommendations(int movieId) async {
    final response = await client.get(
      Uri.parse('${ApiConstants.tmdbBaseUrl}/movie/$movieId/recommendations?api_key=${ApiConstants.tmdbApiKey}&language=fr-FR&page=1'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['results'] as List).map((m) => MovieModel.fromJson(m)).toList();
    } else {
      throw Exception('Failed to load recommendations');
    }
  }

  @override
  Future<List<MovieModel>> searchByGenre(int genreId) async {
    final response = await client.get(
      Uri.parse('${ApiConstants.tmdbBaseUrl}/discover/movie?api_key=${ApiConstants.tmdbApiKey}&language=fr-FR&sort_by=popularity.desc&with_genres=$genreId'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['results'] as List).map((m) => MovieModel.fromJson(m)).toList();
    } else {
      throw Exception('Failed to load movies by genre');
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getMovieReviews(int movieId) async {
    // Les avis n'ont souvent pas de VF, on ne force pas le langage ici, ou on laisse fallback auto par TMDb.
    final response = await client.get(
      Uri.parse('${ApiConstants.tmdbBaseUrl}/movie/$movieId/reviews?api_key=${ApiConstants.tmdbApiKey}'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return List<Map<String, dynamic>>.from(data['results']);
    } else {
      throw Exception('Failed to load reviews');
    }
  }
}
