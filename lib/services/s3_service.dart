import 'dart:io';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

class S3Service {
  final String accessKeyId;
  final String secretAccessKey;
  final String bucketName;
  final String region;

  S3Service({
    required this.accessKeyId,
    required this.secretAccessKey,
    required this.bucketName,
    required this.region,
  });

  Future<bool> uploadFile({
    required File file,
    required String key,
    Map<String, String>? metadata,
  }) async {
    try {
      final now = DateTime.now().toUtc();
      final dateStamp = _formatDate(now);
      final dateTimeStr = _formatDateTime(now);

      print('Starting upload for key: $key');
      print('Bucket: $bucketName, Region: $region');

      // Read file
      final fileBytes = await file.readAsBytes();
      print('File size: ${fileBytes.length} bytes');
      
      // Calculate payload hash
      final payloadHash = _sha256Hash(fileBytes);

      // Build headers (must be lowercase for signature)
      final allHeaders = <String, String>{
        'host': '$bucketName.s3.$region.amazonaws.com',
        'x-amz-content-sha256': payloadHash,
        'x-amz-date': dateTimeStr,
      };

      // Add metadata
      if (metadata != null) {
        for (var entry in metadata.entries) {
          allHeaders['x-amz-meta-${entry.key}'] = entry.value;
        }
      }

      // Build canonical request
      final canonicalHeaders = _buildCanonicalHeaders(allHeaders);
      final signedHeaders = _buildSignedHeaders(allHeaders);
      
      final canonicalRequest = [
        'PUT',
        '/$key',
        '',
        canonicalHeaders,
        signedHeaders,
        payloadHash,
      ].join('\n');

      print('Canonical request:\n$canonicalRequest\n');

      // Build string to sign
      const algorithm = 'AWS4-HMAC-SHA256';
      final credentialScope = '$dateStamp/$region/s3/aws4_request';
      final hashedCanonicalRequest = _sha256Hash(utf8.encode(canonicalRequest));
      final stringToSign = [
        algorithm,
        dateTimeStr,
        credentialScope,
        hashedCanonicalRequest,
      ].join('\n');

      print('String to sign:\n$stringToSign\n');

      // Calculate signature
      final signingKey = _getSignatureKey(secretAccessKey, dateStamp, region, 's3');
      final signature = _hmacSha256(signingKey, utf8.encode(stringToSign));

      // Build authorization header
      final credential = '$accessKeyId/$credentialScope';
      final authHeader = '$algorithm Credential=$credential, SignedHeaders=$signedHeaders, Signature=$signature';

      print('Signature: $signature');
      print('Authorization: $authHeader\n');

      // Prepare request headers
      final requestHeaders = <String, String>{};
      
      if (metadata != null) {
        for (var entry in metadata.entries) {
          requestHeaders['x-amz-meta-${entry.key}'] = entry.value;
        }
      }
      
      requestHeaders['x-amz-content-sha256'] = payloadHash;
      requestHeaders['x-amz-date'] = dateTimeStr;
      requestHeaders['Authorization'] = authHeader;
      requestHeaders['Content-Length'] = fileBytes.length.toString();

      // Make the request
      final url = 'https://$bucketName.s3.$region.amazonaws.com/$key';
      print('Uploading to: $url');
      print('Headers: $requestHeaders');
      
      final response = await http.put(
        Uri.parse(url),
        headers: requestHeaders,
        body: fileBytes,
      );

      print('\n=== RESPONSE ===');
      print('Status: ${response.statusCode}');
      print('Headers: ${response.headers}');
      print('Body: ${response.body}');
      print('================\n');

      if (response.statusCode != 200) {
        print('Upload failed with status: ${response.statusCode}');
        print('Response: ${response.body}');
        return false;
      }

      print('Upload successful!');
      return true;
    } catch (e, stackTrace) {
      print('\n❌ ERROR ❌');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      print('============\n');
      return false;
    }
  }

  String _formatDate(DateTime dateTime) {
    return dateTime.year.toString().padLeft(4, '0') +
        dateTime.month.toString().padLeft(2, '0') +
        dateTime.day.toString().padLeft(2, '0');
  }

  String _formatDateTime(DateTime dateTime) {
    return _formatDate(dateTime) + 'T' +
        dateTime.hour.toString().padLeft(2, '0') +
        dateTime.minute.toString().padLeft(2, '0') +
        dateTime.second.toString().padLeft(2, '0') + 'Z';
  }

  String _buildCanonicalHeaders(Map<String, String> headers) {
    final sorted = headers.entries.toList();
    sorted.sort((a, b) => a.key.compareTo(b.key));
    
    final buffer = StringBuffer();
    for (var entry in sorted) {
      buffer.writeln('${entry.key}:${entry.value}');
    }
    return buffer.toString();
  }

  String _buildSignedHeaders(Map<String, String> headers) {
    final sorted = headers.keys.toList();
    sorted.sort();
    return sorted.join(';');
  }

  String _sha256Hash(List<int> bytes) {
    return sha256.convert(bytes).toString();
  }

  List<int> _getSignatureKey(String key, String dateStamp, String regionName, String serviceName) {
    final kSecret = 'AWS4$key';
    final kDate = _hmacSha256Bytes(kSecret.codeUnits, dateStamp);
    final kRegion = _hmacSha256Bytes(kDate, regionName);
    final kService = _hmacSha256Bytes(kRegion, serviceName);
    final kSigning = _hmacSha256Bytes(kService, 'aws4_request');
    return kSigning;
  }

  String _hmacSha256(List<int> key, List<int> data) {
    final hmac = Hmac(sha256, key);
    return hmac.convert(data).toString();
  }

  List<int> _hmacSha256Bytes(List<int> key, String data) {
    final hmac = Hmac(sha256, key);
    return hmac.convert(utf8.encode(data)).bytes;
  }
}
