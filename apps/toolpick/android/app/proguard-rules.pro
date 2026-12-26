# Google's ads library opens its WorkManager database by reflection. Without
# this rule the release build drops the constructor and the app closes at start.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
