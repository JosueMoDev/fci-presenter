abstract interface class VideoConverter {
  Future<bool> canConvert(String file);

  Future<bool> convert(String file, {required String into});

  Future<void> cancel();
}
