// Scheduling, repeat and sharing rules in pure Kotlin, so the module can gain more Kotlin Multiplatform
// targets later. The JVM target is what the Android app consumes.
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

    sourceSets {
        commonTest.dependencies {
            implementation(kotlin("test"))
        }
    }
}

// With a single target, the compiler lets common code use JVM APIs, so enforce "pure Kotlin" here.
val checkPureKotlin by tasks.registering {
    description = "Fails if common code uses java.*, javax.* or android.* APIs."
    val sources = fileTree("src") { include("common*/**/*.kt") }
    inputs.files(sources)
    doLast {
        val banned = Regex("""\b(java|javax|android)\.[a-z]""")
        val hits = sources.files.flatMap { file ->
            file.readLines().mapIndexedNotNull { i, line ->
                if (banned.containsMatchIn(line.substringBefore("//"))) "${file.path}:${i + 1}: $line" else null
            }
        }
        check(hits.isEmpty()) { "Platform APIs in shared common code:\n" + hits.joinToString("\n") }
    }
}
tasks.named("check") { dependsOn(checkPureKotlin) }
