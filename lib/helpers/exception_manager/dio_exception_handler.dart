import 'package:dio/dio.dart';
import 'package:untitled/helpers/exception_manager/app_exception.dart';

class DioExceptionHandler extends AppExceptions{
  @override
  String handle(exception) {
    // TODO: implement handle
    DioException ex = exception as DioException;
    switch (ex.type){
      case  DioExceptionType.badResponse:{
        if(ex.response != null){
          return ex.response!.data["message"];
    }

      }
      case DioExceptionType.connectionError : return "no internet ";
      default : return "unknown exception";
    }
   return "";
  }

}