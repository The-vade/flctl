package com.flctl

import android.content.Context
import java.io.File

object Shell {
    data class Result(val code: Int, val output: String)

    fun isRootAvailable(): Boolean = try {
        val pb = ProcessBuilder("su", "-c", "id -u")
        pb.redirectErrorStream(true)
        val proc = pb.start()
        val out = proc.inputStream.bufferedReader().readText().trim()
        proc.waitFor() == 0 && out == "0"
    } catch (e: Exception) {
        false
    }

    fun runScript(context: Context, script: String): Result = try {
        val tmp = File.createTempFile("flctl_", ".sh", context.cacheDir)
        tmp.writeText(script)
        tmp.setExecutable(true, false)

        val pb = ProcessBuilder("su", "-c", "sh ${tmp.absolutePath}")
        pb.redirectErrorStream(true)
        val proc = pb.start()
        val output = proc.inputStream.bufferedReader().readText()
        val code = proc.waitFor()
        tmp.delete()

        Result(code, output)
    } catch (e: Exception) {
        Result(-1, "ERROR: ${e.message}")
    }
}
