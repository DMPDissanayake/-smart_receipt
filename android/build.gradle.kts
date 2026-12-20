allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
// isar_flutter_libs 3.1.0+1 (no longer maintained) hard-codes compileSdkVersion 30.
// Current AndroidX resources use android:attr/lStar (API 31+), so its release
// resource verification fails ("resource android:attr/lStar not found").
// Compile that one plugin against a current SDK. Must be registered before
// evaluationDependsOn(":app") below, which triggers project evaluation.
subprojects {
    if (name == "isar_flutter_libs") {
        afterEvaluate {
            extensions.getByType(com.android.build.gradle.LibraryExtension::class.java).compileSdk = 36
        }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

subprojects {
    val subproject = this
    subproject.plugins.whenPluginAdded {
        if (this is com.android.build.gradle.AppPlugin || this is com.android.build.gradle.LibraryPlugin) {
            val android = subproject.extensions.getByType(com.android.build.gradle.BaseExtension::class.java)
            if (android.namespace == null) {
                android.namespace = subproject.group.toString().ifEmpty { "com.example.${subproject.name}" }
            }
        }
    }
}
