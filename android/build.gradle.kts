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
subprojects {
    val subproject = this
    plugins.withId("com.android.library") {
        if (subproject.name == "isar_flutter_libs") {
            val androidExtension =
                subproject.extensions.findByName("android")
                    ?: error("Android extension missing from isar_flutter_libs")
            val namespaceGetter = androidExtension.javaClass.methods.firstOrNull {
                it.name == "getNamespace" && it.parameterCount == 0
            } ?: error("Namespace API missing from isar_flutter_libs Android extension")

            if (namespaceGetter.invoke(androidExtension) == null) {
                val namespaceSetter = androidExtension.javaClass.methods.firstOrNull {
                    it.name == "setNamespace" &&
                        it.parameterTypes.contentEquals(arrayOf(String::class.java))
                } ?: error("Namespace setter missing from isar_flutter_libs Android extension")
                namespaceSetter.invoke(androidExtension, "dev.isar.isar_flutter_libs")
            }
        }
    }

    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
