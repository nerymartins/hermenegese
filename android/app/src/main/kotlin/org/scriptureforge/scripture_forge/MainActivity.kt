package org.scriptureforge.scripture_forge

import android.app.Activity
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.IOException

class MainActivity : FlutterActivity() {
    private val exportRequestCode = 4701
    private var pendingExport: Pair<ByteArray, MethodChannel.Result>? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "scripture_forge/export")
            .setMethodCallHandler { call, result ->
                if (call.method != "save") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val name = call.argument<String>("name")
                val bytes = call.argument<ByteArray>("bytes")
                if (name == null || bytes == null || pendingExport != null) {
                    result.error("export", "A exportação não pode ser iniciada.", null)
                    return@setMethodCallHandler
                }
                val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                    addCategory(Intent.CATEGORY_OPENABLE)
                    type = "application/octet-stream"
                    putExtra(Intent.EXTRA_TITLE, name)
                }
                pendingExport = bytes to result
                try {
                    startActivityForResult(intent, exportRequestCode)
                } catch (error: RuntimeException) {
                    pendingExport = null
                    result.error("export", "Não foi possível abrir o seletor de arquivos.", null)
                }
            }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != exportRequestCode) return
        val (bytes, result) = pendingExport ?: return
        pendingExport = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(false)
            return
        }
        try {
            val stream = contentResolver.openOutputStream(uri)
                ?: throw IOException("Destino indisponível.")
            stream.use { it.write(bytes) }
            result.success(true)
        } catch (error: Exception) {
            result.error("export", "Falha ao gravar o arquivo.", null)
        }
    }
}
