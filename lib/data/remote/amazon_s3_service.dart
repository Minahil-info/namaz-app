class AmazonS3Service {
  // Ye details aapko AWS Console se milengi
  static const String bucketName = "your-deen-connect-bucket";
  static const String region = "us-east-1";
  static const String baseUrl = "https://$bucketName.s3.$region.amazonaws.com";

  // Audio file ka link hasil karne ka function
  String getAudioUrl(String fileName) {
    // Example: "surah_fatiha.mp3" -> "https://.../surah_fatiha.mp3"
    return "$baseUrl/audio/$fileName";
  }
}
