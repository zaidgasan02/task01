// تعريف Plugins على مستوى المشروع (بدون تطبيقها)
plugins {
    id("com.google.gms.google-services") version "4.4.4" apply false
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// نقل مجلد build لمجلد واحد رئيسي (إعداد Flutter)
val newBuildDir: Directory =
    rootProject.layout.buildDirectory.dir("../../build").get()

rootProject.layout.buildDirectory.value(newBuildDir)

// إعداد build لكل subproject
subprojects {
    val newSubprojectBuildDir: Directory =
        newBuildDir.dir(project.name)

    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

// التأكد من تقييم app module أولاً
subprojects {
    project.evaluationDependsOn(":app")
}

// مهمة التنظيف
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
