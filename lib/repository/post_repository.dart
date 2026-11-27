import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:hive/hive.dart';

import '../models/post_model.dart';

class PostRepository {
  final box = Hive.box('posts');

  Future<List<Post>> getPosts() async {
    try {
      final response = await http.get(
        Uri.parse('https://jsonplaceholder.typicode.com/posts'),
      );

      if (response.statusCode == 200) {
        List data = jsonDecode(response.body);

        List<Post> posts = data.map((e) => Post.fromJson(e)).toList();

        // Save posts in Hive
        await box.put('posts', posts.map((e) => e.toJson()).toList());

        return posts;
      } else {
        throw Exception('Failed to load posts');
      }
    } catch (e) {
      // Get cached posts from Hive
      final cachedData = box.get('posts');

      if (cachedData != null) {
        return (cachedData as List)
            .map((e) => Post.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }

      rethrow;
    }
  }
}
