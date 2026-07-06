import com.android.build.gradle.BaseExtension
import org.gradle.api.JavaVersion
import org.gradle.api.tasks.Delete
import org.jetbrains.kotlin.gradle.dsl.KotlinAndroidProjectExtension
import org.jetbrains.kotlin.gradle.tasks.KotlinCompile

// ==================== Buildscript ====================
buildscript {
    extra.set("kotlin_version", "2.1.0")

    repositories {
        google()
        mavenCentral()
    }

    dependencies {
        classpath("com.android.tools.build:gradle:8.4.0")
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:2.1.0")
        classpath("com.google.gms:google-services:4.4.2")
    }
}

// ==================== Repositories ====================
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// ==================== FIX: Force JVM 17 everywhere ====================
subprojects {

    afterEvaluate {

        // ✅ Android projects (apps + plugins)
        if (project.hasProperty("android")) {

            project.extensions.findByName("android")?.let { ext ->

                if (ext is com.android.build.gradle.BaseExtension) {
                    ext.compileOptions {
                        sourceCompatibility = JavaVersion.VERSION_17
                        targetCompatibility = JavaVersion.VERSION_17
                    }
                }
            }
        }
    }

    // ✅ Force Kotlin JVM
    tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
        kotlinOptions {
            jvmTarget = "17"
        }
    }

    // ✅ Force Java JVM
    tasks.withType<JavaCompile>().configureEach {
        sourceCompatibility = "17"
        targetCompatibility = "17"
    }
}
// ==================== Clean Task ====================
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}