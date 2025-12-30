# Performance Optimization Guide

## Image Optimization

### 1. Cached Network Images
All network images already use `cached_network_image` package with automatic caching:
```dart
CachedNetworkImage(
  imageUrl: imageUrl,
  placeholder: (context, url) => CircularProgressIndicator(),
  errorWidget: (context, url, error) => Icon(Icons.error),
  memCacheWidth: 600, // Limit memory cache size
  maxWidthDiskCache: 1000, // Limit disk cache size
)
```

### 2. Image Compression
Before uploading to Firebase Storage, compress images:
```bash
flutter pub add flutter_image_compress
```

Then in code:
```dart
Future<File> compressImage(File file) async {
  final result = await FlutterImageCompress.compressAndGetFile(
    file.absolute.path,
    '${file.path}_compressed.jpg',
    quality: 85,
    minWidth: 1024,
    minHeight: 1024,
  );
  return File(result!.path);
}
```

## Database Query Optimization

### 1. Use Indexes
Already configured in `database.rules.json`:
- requests: indexed on `customerId`, `assignedAgentId`, `status`
- payments: indexed on `customerId`, `agentId`, `status`
- ratings: indexed on `customerId`, `agentId`

### 2. Limit Query Results
```dart
// Instead of fetching all
await database.ref('requests').get();

// Limit to recent items
await database.ref('requests')
  .orderByChild('createdAt')
  .limitToLast(50)
  .get();
```

### 3. Use Pagination
```dart
Future<List<Request>> getRequestsPaginated(int page, int pageSize) async {
  final snapshot = await database
    .ref('requests')
    .orderByChild('createdAt')
    .limitToLast(pageSize * page)
    .get();
  // Process and return
}
```

## App Size Reduction

### 1. Remove Unused Resources
```bash
flutter pub add flutter_clean_architecture
flutter clean
```

### 2. Enable Code Shrinking (Already configured in build.gradle)
```gradle
buildTypes {
  release {
    shrinkResources true
    minifyEnabled true
  }
}
```

### 3. Split APKs by ABI
In `android/build.gradle`:
```gradle
android {
  splits {
    abi {
      enable true
      reset()
      include 'armeabi-v7a', 'arm64-v8a', 'x86', 'x86_64'
      universalApk false
    }
  }
}
```

## Memory Management

### 1. Dispose Controllers
Always dispose controllers in StatefulWidgets:
```dart
@override
void dispose() {
  _textController.dispose();
  _scrollController.dispose();
  super.dispose();
}
```

### 2. Stream Subscriptions
Cancel stream subscriptions:
```dart
StreamSubscription? _subscription;

@override
void initState() {
  _subscription = stream.listen((data) {});
}

@override
void dispose() {
  _subscription?.cancel();
  super.dispose();
}
```

### 3. BLoC Cleanup
All BLoCs already implement `close()` method properly.

## Network Optimization

### 1. Batch Requests
Instead of multiple separate calls:
```dart
// Bad
final user = await getUserData();
final requests = await getRequests();
final payments = await getPayments();

// Good
final results = await Future.wait([
  getUserData(),
  getRequests(),
  getPayments(),
]);
```

### 2. Use Connection Pooling
Dio already configured with connection pooling.

### 3. Implement Offline Mode
```dart
// Cache data locally with Hive
await Hive.box('cache').put('requests', requestsJson);

// Retrieve when offline
final cachedRequests = Hive.box('cache').get('requests');
```

## Build Optimization

### 1. Release Mode
Always test performance in release mode:
```bash
flutter run --release
flutter build apk --release
```

### 2. Profile Mode
For performance profiling:
```bash
flutter run --profile
```

### 3. Analyze Performance
```bash
flutter analyze
dart fix --apply
```

## Rendering Optimization

### 1. Use const Constructors
```dart
// Good
const Text('Hello')
const Icon(Icons.home)

// Automatically done by linter
```

### 2. Avoid Rebuilds
Use `const`, `RepaintBoundary`, and proper `keys`:
```dart
RepaintBoundary(
  child: ExpensiveWidget(),
)
```

### 3. ListView Optimization
Use `ListView.builder` instead of `ListView`:
```dart
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) => ItemWidget(items[index]),
)
```

## Firebase Optimization

### 1. Use Realtime Database for Simple Data
- Realtime Database: Simple key-value, real-time sync
- Firestore: Complex queries, offline support

### 2. Minimize Reads/Writes
```dart
// Bad - Multiple writes
await database.ref('user/$userId/name').set(name);
await database.ref('user/$userId/email').set(email);

// Good - Single write
await database.ref('user/$userId').update({
  'name': name,
  'email': email,
});
```

### 3. Use Firebase Performance Monitoring
```bash
flutter pub add firebase_performance
```

## Testing Performance

### 1. Performance Tests
```dart
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders quickly', (tester) async {
    final stopwatch = Stopwatch()..start();
    
    await tester.pumpWidget(MyApp());
    
    stopwatch.stop();
    expect(stopwatch.elapsedMilliseconds, lessThan(1000));
  });
}
```

### 2. Memory Leak Detection
```bash
flutter drive --profile \
  --trace-skia \
  --dump-skp-on-shader-compilation \
  --cache-sksl \
  --purge-persistent-cache
```

## Monitoring

### 1. Add Crashlytics
```bash
flutter pub add firebase_crashlytics
```

### 2. Add Analytics
Already using Firebase Analytics.

### 3. Performance Monitoring
Track slow operations:
```dart
final trace = FirebasePerformance.instance.newTrace('create_request');
await trace.start();

// Operation
await createRequest();

await trace.stop();
```

## Current Performance Status

✅ **Optimized:**
- Image caching with cached_network_image
- Database indexes configured
- Code shrinking enabled in release builds
- BLoC proper disposal
- ListView.builder used throughout
- Const constructors where possible

⚠️ **To Implement:**
- Image compression before upload
- Database query pagination
- APK splitting by ABI
- Firebase Performance Monitoring
- Offline caching with Hive

## Performance Checklist

- [ ] Test app in release mode regularly
- [ ] Monitor app size (target: < 30MB)
- [ ] Check memory usage (target: < 200MB)
- [ ] Test on low-end devices
- [ ] Monitor cold start time (target: < 3s)
- [ ] Check frame rate (target: 60fps)
- [ ] Test with poor network conditions
- [ ] Monitor Firebase quotas
- [ ] Review analytics for slow screens
- [ ] Implement lazy loading for large lists
