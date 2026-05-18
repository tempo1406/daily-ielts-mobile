1. Lệnh chạy gen code và dependencie injection vào server
dart run build_runner build --delete-conflicting-outputs

2. Chạy lệnh nếu dùng biến môi trường 
flutter run --dart-define=BASE_URL=https://learn-vox-be.onrender.com/api/v1 --dart-define=API_KEY=dev_key

flutter run --dart-define=BASE_URL=http://localhost:3333/api/v1 --dart-define=API_KEY=dev_key

3. Lệnh run ra icon trước:
  dart run flutter_launcher_icons

4. lệnh build apk
flutter build apk --release
