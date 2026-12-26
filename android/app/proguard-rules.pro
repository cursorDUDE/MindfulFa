-keep class androidx.lifecycle.DefaultLifecycleObserver
-keepattributes LineNumberTable,SourceFile
-renamesourcefileattribute SourceFile

# Classes below are instantiated by reflection. Their constructors must survive R8,
# AGP 9 strict mode does not preserve constructors for class-only keep rules.

# Room databases (WorkManager's WorkDatabase_Impl is created at app start)
-keep class * extends androidx.room.RoomDatabase { <init>(); }

# AndroidX Startup initializers (InitializationProvider)
-keep class * implements androidx.startup.Initializer { <init>(); }

# WorkManager workers and input mergers
-keep class * extends androidx.work.InputMerger { <init>(); }
-keep class * extends androidx.work.ListenableWorker {
    public <init>(android.content.Context, androidx.work.WorkerParameters);
}
