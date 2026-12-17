package com.flctl

import android.os.Bundle
import android.view.View
import android.widget.Button
import android.widget.ScrollView
import android.widget.TextView
import androidx.appcompat.app.AppCompatActivity
import androidx.lifecycle.lifecycleScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

class MainActivity : AppCompatActivity() {
    private lateinit var outputView: TextView
    private lateinit var scrollView: ScrollView
    private lateinit var progressBar: View

    private val actionButtons: List<Button> by lazy {
        listOf(
            findViewById<Button>(R.id.statusButton),
            findViewById<Button>(R.id.disableFlButton),
            findViewById<Button>(R.id.unknownCommonButton),
            findViewById<Button>(R.id.unknownAllButton),
            findViewById<Button>(R.id.restoreButton),
            findViewById<Button>(R.id.rebootButton),
        )
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)

        outputView = findViewById(R.id.outputView)
        scrollView = findViewById(R.id.scrollView)
        progressBar = findViewById(R.id.progressBar)

        findViewById<Button>(R.id.statusButton).setOnClickListener { runAsset("status.sh") }
        findViewById<Button>(R.id.disableFlButton).setOnClickListener { runAsset("disable_fl.sh") }
        findViewById<Button>(R.id.unknownCommonButton).setOnClickListener { runAsset("enable_unknown.sh") }
        findViewById<Button>(R.id.unknownAllButton).setOnClickListener { runAsset("enable_unknown_all.sh") }
        findViewById<Button>(R.id.restoreButton).setOnClickListener { runAsset("restore.sh") }
        findViewById<Button>(R.id.rebootButton).setOnClickListener {
            setBusy(true)
            outputView.text = "Перезагрузка...\n"
            lifecycleScope.launch {
                withContext(Dispatchers.IO) {
                    Shell.runScript(this@MainActivity, "reboot")
                }
                setBusy(false)
            }
        }

        if (!Shell.isRootAvailable()) {
            outputView.text = "Root недоступен. Приложение не может работать."
            actionButtons.forEach { it.isEnabled = false }
        }
    }

    private fun setBusy(busy: Boolean) {
        progressBar.visibility = if (busy) View.VISIBLE else View.GONE
        actionButtons.forEach { it.isEnabled = !busy }
    }

    private fun runAsset(name: String) {
        setBusy(true)
        outputView.text = "Выполняется $name...\n\n"
        scrollBottom()

        lifecycleScope.launch {
            val script = assets.open(name).bufferedReader().use { it.readText() }
            val result = withContext(Dispatchers.IO) {
                Shell.runScript(this@MainActivity, script)
            }

            outputView.append(result.output)
            outputView.append("\n\n[код выхода: ${result.code}]")
            if (name != "status.sh") outputView.append("\n\nГотово.")

            scrollBottom()
            setBusy(false)
        }
    }

    private fun scrollBottom() {
        scrollView.post { scrollView.fullScroll(View.FOCUS_DOWN) }
    }
}
