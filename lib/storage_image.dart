// lib/storage_image.dart
import 'package:supabase_flutter/supabase_flutter.dart';

/// Match your Supabase Storage bucket name EXACTLY (case-sensitive).
const String kBucket = 'Products';

/// Build a public URL for a storage file with server-side resize.
/// Pass a filename like "banana-chips-200g.webp" (stored in the bucket),
/// or a full http(s) URL (we’ll just append transform params).
String? storageThumbUrl(
  dynamic value, {
  int width = 120,
  int height = 120,
  int quality = 70,
}) {
  if (value == null) return null;
  final s = value.toString().trim();
  if (s.isEmpty) return null;

  // If already a URL, just add transform parameters.
  if (s.startsWith('http://') || s.startsWith('https://')) {
    final sep = s.contains('?') ? '&' : '?';
    return '$s${sep}width=$width&height=$height&resize=cover&quality=$quality';
  }

  // Otherwise treat as a filename in the public bucket.
  final storage = Supabase.instance.client.storage;
  return storage
      .from(kBucket)
      .getPublicUrl(
        s,
        transform: TransformOptions(
          width: width,
          height: height,
          resize: ResizeMode.cover,
          quality: quality,
          // format: 'webp', // uncomment to force webp output
        ),
      );
}

/// Convenience: larger image for detail page.
String? storageLargeUrl(dynamic value) =>
    storageThumbUrl(value, width: 900, height: 900, quality: 80);
