import 'package:dio/dio.dart';
import 'package:todo/model/todo_model.dart';

class TodoService {
  String url = 'http://localhost:3000/todos';

  Future<dynamic> getTodos() async {
    try {
      Response res = await Dio().get(url);
      print(res.data);
      if (res.statusCode == 200) {
        return (res.data as List).map((e) => TodoModel.fromJson(e)).toList();
      } else {
        return res.statusMessage.toString();
      }
    } on DioException catch (e) {
      return e.message.toString();
    }
  }

  Future<dynamic> addTodos(TodoModel todoModel) async {
    try {
      Response res = await Dio().post(url, data: {"title": todoModel.title});
      print(res.data);
      print(res.requestOptions.data);
      if (res.statusCode == 201) {
        return TodoModel.fromJson(res.data);
      } else {
        return res.statusMessage.toString();
      }
    } on DioException catch (e) {
      return e.message.toString();
    }
  }

  Future<dynamic> updateTodos(TodoModel todoModel) async {
    try {
      Response res = await Dio().put(
        "$url/${todoModel.id}",
        data: {"title": todoModel.title, "completed": todoModel.completed},
      );
      print(res.data);
      print(res.requestOptions.data);
      if (res.statusCode == 201) {
        return TodoModel.fromJson(res.data);
      } else {
        return res.statusMessage.toString();
      }
    } on DioException catch (e) {
      print(e.message);
      return e.message.toString();
    }
  }

  Future<dynamic> deleteTodos(int id) async {
    try {
      Response res = await Dio().delete("$url/$id");
      print(res.data);
      print(res.requestOptions.data);
      if (res.statusCode == 200) {
        return res.data;
      } else {
        return res.statusMessage.toString();
      }
    } on DioException catch (e) {
      print(e.message);
      print(e.response?.data);
      print(e.response?.realUri);
      return e.message.toString();
    }
  }
}
