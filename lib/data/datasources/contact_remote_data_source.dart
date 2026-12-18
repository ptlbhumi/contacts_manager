
import 'package:dio/dio.dart';

import '../models/contact_model.dart';

class ContactRemoteDataSource {
  final Dio dio;

  ContactRemoteDataSource(this.dio);

  Future<List<ContactModel>> getContacts({
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      final response = await dio.get(
        'https://dummyjson.com/users',
        queryParameters: {
          'skip': skip,
          'limit': limit,
        },
      );

      final users = response.data['users'] as List;

      return users
          .map(
            (user) => ContactModel.fromJson(
              user as Map<String, dynamic>,
            ),
          )
          .toList();
    } on DioException {
      rethrow;
    }
  }
}
