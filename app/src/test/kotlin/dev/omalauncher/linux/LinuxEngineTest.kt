package dev.omalauncher.linux

import org.junit.Assert.assertEquals
import org.junit.Test
import java.io.File

class LinuxEngineTest {
    @Test
    fun anUnsetOrUnknownEngineIsProot() {
        assertEquals(LinuxEngine.PROOT, LinuxEngine.of(null))
        assertEquals(LinuxEngine.PROOT, LinuxEngine.of("something"))
        assertEquals(LinuxEngine.UPROOT, LinuxEngine.of("uproot"))
    }

    @Test
    fun theRootfsIsBoundAtItsOwnPath() {
        val root = File("/nonexistent/arch")
        assertEquals(listOf("-b", "/nonexistent/arch:/nonexistent/arch"), rootfsSelfBinds(root))
    }
}
