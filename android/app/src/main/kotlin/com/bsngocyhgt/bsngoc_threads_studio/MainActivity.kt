package com.bsngocyhgt.bsngoc_threads_studio

import android.content.ContentValues
import android.content.Intent
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class MainActivity : FlutterActivity() {
    private val galleryChannelName = "com.bsngocyhgt/gallery"
    private val updaterChannelName = "com.bsngocyhgt/updater"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, galleryChannelName)
            .setMethodCallHandler { call, result ->
                if (call.method == "savePngToGallery") {
                    val bytes = call.argument<ByteArray>("bytes")
                    val fileName = call.argument<String>("fileName") ?: "bsngocyhgt_card.png"
                    if (bytes == null || bytes.isEmpty()) {
                        result.error("EMPTY_BYTES", "Dữ liệu ảnh bị rỗng.", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val savedLocation = savePngToMediaStore(bytes, fileName)
                        result.success(savedLocation)
                    } catch (e: Exception) {
                        result.error("SAVE_FAILED", e.localizedMessage ?: "Không thể lưu ảnh vào thư viện.", null)
                    }
                } else {
                    result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, updaterChannelName)
            .setMethodCallHandler { call, result ->
                if (call.method == "installApk") {
                    val filePath = call.argument<String>("filePath")
                    if (filePath.isNullOrBlank()) {
                        result.error("INVALID_PATH", "Đường dẫn file APK không hợp lệ.", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val status = launchApkInstaller(filePath)
                        result.success(status)
                    } catch (e: Exception) {
                        result.error("INSTALL_FAILED", e.localizedMessage ?: "Không thể mở trình cài đặt cập nhật.", null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun launchApkInstaller(filePath: String): String {
        val apkFile = File(filePath)
        if (!apkFile.exists()) {
            throw IllegalStateException("Không tìm thấy file cập nhật đã tải.")
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && !packageManager.canRequestPackageInstalls()) {
            val settingsIntent = Intent(
                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                Uri.parse("package:$packageName")
            ).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(settingsIntent)
            return "PERMISSION_NEEDED"
        }

        val apkUri: Uri = FileProvider.getUriForFile(
            this,
            "$packageName.update_provider",
            apkFile
        )

        val installIntent = Intent(Intent.ACTION_VIEW).apply {
            setDataAndType(apkUri, "application/vnd.android.package-archive")
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        startActivity(installIntent)
        return "LAUNCHED"
    }

    private fun savePngToMediaStore(bytes: ByteArray, fileName: String): String {
        val safeName = if (fileName.endsWith(".png", ignoreCase = true)) fileName else "$fileName.png"

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val values = ContentValues().apply {
                put(MediaStore.Images.Media.DISPLAY_NAME, safeName)
                put(MediaStore.Images.Media.MIME_TYPE, "image/png")
                put(
                    MediaStore.Images.Media.RELATIVE_PATH,
                    "${Environment.DIRECTORY_PICTURES}/BSNgoc_Threads"
                )
                put(MediaStore.Images.Media.IS_PENDING, 1)
            }

            val resolver = applicationContext.contentResolver
            val uri = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values)
                ?: throw IllegalStateException("Không tạo được mục ảnh trong Thư viện.")

            resolver.openOutputStream(uri)?.use { stream ->
                stream.write(bytes)
                stream.flush()
            } ?: throw IllegalStateException("Không mở được luồng ghi ảnh.")

            values.clear()
            values.put(MediaStore.Images.Media.IS_PENDING, 0)
            resolver.update(uri, values, null, null)
            return "Pictures/BSNgoc_Threads/$safeName"
        } else {
            @Suppress("DEPRECATION")
            val picturesDir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_PICTURES)
            val appDir = File(picturesDir, "BSNgoc_Threads")
            if (!appDir.exists()) appDir.mkdirs()
            val outFile = File(appDir, safeName)
            FileOutputStream(outFile).use { stream ->
                stream.write(bytes)
                stream.flush()
            }
            MediaScannerConnection.scanFile(
                applicationContext,
                arrayOf(outFile.absolutePath),
                arrayOf("image/png"),
                null
            )
            return outFile.absolutePath
        }
    }
}
