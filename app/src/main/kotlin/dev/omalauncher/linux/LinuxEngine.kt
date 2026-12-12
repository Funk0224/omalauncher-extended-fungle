package dev.omalauncher.linux

import java.io.File

enum class LinuxEngine(
    val id: String,
    val label: String,
    val library: String,
) {
    PROOT("proot", "PRoot", "libproot.so"),
    UPROOT("uproot", "uProot", "libuproot.so"),
    ;

    companion object {
        fun of(id: String?): LinuxEngine = entries.firstOrNull { it.id == id } ?: PROOT
    }
}

/** proot and uProot each leave hard links as symlinks to host paths inside the rootfs, which the other follows only through these binds. */
internal fun rootfsSelfBinds(rootfs: File): List<String> =
    listOf(rootfs.absolutePath, runCatching { rootfs.canonicalPath }.getOrDefault(rootfs.absolutePath))
        .distinct()
        .flatMap { listOf("-b", "$it:$it") }
