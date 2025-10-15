allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir = rootProject.layout.buildDirectory
    .dir("../../build")
    .get()
rootProject.layout.buildDirectory.set(newBuildDir)

subprojects {
    val newSubprojectBuildDir = newBuildDir.dir(project.name)
    project.layout.buildDirectory.set(newSubprojectBuildDir)
}

// REQUIRED: Use the 'plugins' block in Kotlin DSL to add the dependencies
// The repositories block must also be here for plugins to be found.
buildscript {
    // FIX: Define kotlinVersion directly here as a hardcoded String or use a standard property access.
    // Assuming a standard recent Flutter project uses Kotlin 1.9.22 (common default).
    // If your app-level build.gradle has a specific version, use that one.
    val kotlinVersion = "1.9.22"

    repositories {
        google()
        mavenCentral()
    }

    dependencies {
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlinVersion")
        // REQUIRED: Add the Google Services plugin dependency here
        classpath("com.google.gms:google-services:4.4.1") // Check Firebase docs for latest version
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
