import 'package:dio/dio.dart';

import '../models/contact_model.dart';

class ContactRemoteDataSource {
  final Dio dio;

  ContactRemoteDataSource(this.dio);

  Future<List<ContactModel>> getContacts({int skip = 0, int limit = 20}) async {
    final response = await dio.get(
      'https://dummyjson.com/users',
      queryParameters: {'skip': skip, 'limit': limit},
    );

    final users = response.data['users'] as List;

    return users
        .map((user) => ContactModel.fromJson(user as Map<String, dynamic>))
        .toList();
  }

  Future<int> createContact(ContactModel contact) async {
    final response = await dio.post(
      'https://dummyjson.com/users/add',
      data: contact.toJson(),
    );

    return response.data['id'] as int;
  }

  Future<void> updateContact(ContactModel contact) async {
    await dio.put(
      'https://dummyjson.com/users/${contact.id}',
      data: contact.toJson(),
    );
  }

  Future<void> deleteContact(int id) async {
    await dio.delete('https://dummyjson.com/users/$id');
  }
}
