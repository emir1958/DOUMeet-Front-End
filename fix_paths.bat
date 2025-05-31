@echo off
echo Bu script Flutter build sırasında oluşan dizin yolu sorununu çözmeye çalışacak

REM Flutter temizliği
flutter clean

REM Windows'ta Türkçe yolların düzgün çalışması için
set GRADLE_OPTS=-Dfile.encoding=UTF-8 
set JAVA_TOOL_OPTIONS=-Dfile.encoding=UTF-8

REM Gradle önbelleği temizlenir
cd android
call .\gradlew clean
cd ..

REM Flutter yeniden bağımlılıkları yükler
flutter pub get

echo "Düzeltme işlemi tamamlandı. Projenizi şimdi çalıştırabilirsiniz."
echo "Yine de sorun yaşarsanız projeyi 'C:\Projects\DOUMeet' gibi sadece ASCII karakterler içeren bir dizine taşımanız önerilir." 