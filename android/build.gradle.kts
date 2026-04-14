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

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
// أمر مرن لتحديث المكتبات القديمة بدون ما يعطل الـ Gradle
subprojects {
    pluginManager.withPlugin("com.android.library") {
        configure<com.android.build.gradle.LibraryExtension> {
            compileSdk = 36
        }
    }
}

// هذا الكود يجبر كل المكتبات الخارجية على استخدام أرقام محددة 
// بدلاً من البحث عن متغيرات فلاتر التي تسبب الخطأ
subprojects {
    afterEvaluate {
        if (project.hasProperty("android")) {
            val android = project.extensions.getByName("android") as com.android.build.gradle.BaseExtension
            android.compileSdkVersion(35)
            
            // حل مشكلة السطر 29 نهائياً لكل المكتبات
            if (project.name == "device_info_plus") {
                 android.namespace = "dev.fluttercommunity.plus.device_info"
            }
        }
    }
}