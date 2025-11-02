import 'package:get_storage/get_storage.dart';

class LocalStorageHelper{
  LocalStorageHelper._();
  static LocalStorageHelper? _instance;
  static LocalStorageHelper? get getInstance{
    if(_instance == null){
      _instance = LocalStorageHelper._();
      return _instance!;
    }

  }
  GetStorage box = GetStorage();
  readKey({required String key}){

    return box.read(key);
  }
  writeKey({required String key,required String value}){

    box.write(key, value);
  }
  removeKey({required String key}){

    box.remove(key);
    print("🗑️ Key '$key' removed successfully");
  }

}