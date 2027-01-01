// Scheduling, repeat and sharing rules in pure Kotlin. The Android app consumes the JVM target.
//
// Purity is enforced by the compiler: the JS target is compiled (never run or published) so that common code
// using java.*, android.* or JVM-only Kotlin APIs such as String.format fails the build.
plugins {
    alias(libs.plugins.kotlin.multiplatform)
}

kotlin {
    jvm {
        compilerOptions {
            jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
            // Compile against the JDK 17 API, not the running JDK 21, so nothing Android 12-14 lacks slips in.
            freeCompilerArgs.add("-Xjdk-release=17")
        }
    }
    // No environment (nodejs/browser), so there are no JS test or Node.js setup tasks.
    js()

    sourceSets {
        commonTest.dependencies {
            implementation(kotlin("test"))
        }
    }
}

// Rules are tested on the JVM; JS is compile-only.
tasks.named("check") { dependsOn("compileKotlinJs", "compileTestKotlinJs") }
