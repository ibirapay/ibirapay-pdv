package com.ibirapay.ibirapay_pdv

import android.app.Activity
import android.app.admin.DevicePolicyManager
import android.content.ActivityNotFoundException
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.ServiceConnection
import android.content.pm.PackageManager
import android.net.Uri
import android.os.BatteryManager
import android.os.Bundle
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.view.WindowManager
import com.iposprinter.iposprinterservice.IPosPrinterCallback
import com.iposprinter.iposprinterservice.IPosPrinterService
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.atomic.AtomicBoolean

// Spark seed backup (lib/seed_backup.dart): the shared Documents dir (outlives an uninstall), the system file picker
// for a backup this install cannot list (after a reinstall), and FLAG_SECURE while the words are on screen.
// The built-in thermal printer (MHT-M3, Q2I) through the vendor's IPosPrinterService (lib/printer.dart): same call
// sequence as tpos-print-bridge 1.1, which printed on both models.
class MainActivity : FlutterActivity() {
    private var picking: MethodChannel.Result? = null
    private var tap: MethodChannel? = null
    private var pendingPerm: MethodChannel.Result? = null
    @Volatile private var printer: IPosPrinterService? = null
    private val main = Handler(Looper.getMainLooper())

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        liveTask = taskId
    }

    // back from the InfinitePay app (TapResultActivity moved this task to the front): tell Dart there is a result to read
    override fun onResume() {
        super.onResume()
        if (TapResults.peek(this).isNotEmpty()) tap?.invokeMethod("changed", null)
    }

    private val printerConn = object : ServiceConnection {
        override fun onServiceConnected(name: ComponentName?, binder: IBinder?) {
            printer = IPosPrinterService.Stub.asInterface(binder)
        }

        override fun onServiceDisconnected(name: ComponentName?) {
            printer = null
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ibirapay/seed_backup").setMethodCallHandler { call, result ->
            when (call.method) {
                "documentsDir" ->
                    result.success(Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOCUMENTS).path)
                "secure" -> {
                    if (call.arguments == true) window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    else window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    result.success(null)
                }
                "pick" -> {
                    if (picking != null) {
                        result.error("busy", "o seletor de arquivos já está aberto", null)
                    } else {
                        picking = result
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType("*/*")
                        startActivityForResult(intent, PICK)
                    }
                }
                else -> result.notImplemented()
            }
        }
        bindService(
            Intent("com.iposprinter.iposprinterservice.IPosPrintService").setPackage("com.iposprinter.iposprinterservice"),
            printerConn,
            Context.BIND_AUTO_CREATE,
        )
        // lib/provision.dart: the one-shot import only runs where the app's external dir is private (Android 11+)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ibirapay/device").setMethodCallHandler { call, result ->
            when (call.method) {
                "sdkInt" -> result.success(Build.VERSION.SDK_INT)
                // the privacy policy link (lib/signup.dart), our own site only. In lock task mode the browser is
                // blocked without an exception, so answer false and Dart shows the address and a QR
                "openUrl" -> {
                    val url = call.arguments as? String
                    val am = getSystemService(Context.ACTIVITY_SERVICE) as android.app.ActivityManager
                    val locked = am.lockTaskModeState != android.app.ActivityManager.LOCK_TASK_MODE_NONE
                    result.success(
                        url != null && url.startsWith("https://ibirapay.com/") && !locked &&
                            runCatching { startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url))) }.isSuccess,
                    )
                }
                // the till warns at 20 %; the sticky ACTION_BATTERY_CHANGED needs no receiver. Charging counts as fine.
                "battery" -> {
                    val b = registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
                    val level = b?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
                    val scale = b?.getIntExtra(BatteryManager.EXTRA_SCALE, -1) ?: -1
                    val status = b?.getIntExtra(BatteryManager.EXTRA_STATUS, -1) ?: -1
                    val charging = status == BatteryManager.BATTERY_STATUS_CHARGING || status == BatteryManager.BATTERY_STATUS_FULL
                    result.success(if (level < 0 || scale <= 0) null else mapOf("percent" to level * 100 / scale, "charging" to charging))
                }
                else -> result.notImplemented()
            }
        }
        // lib/update_lease.dart: the payment-safe handshake with FreeKiosk's installer (content://com.freekiosk.updatelease)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ibirapay/updates").setMethodCallHandler { call, result ->
            when (call.method) {
                "pending", "grant", "alive" -> Thread {
                    // FreeKiosk absent or not the updater build: null, never an error to the till. The authority must
                    // belong to com.freekiosk (another app that claimed it first must not steer the update screen) and
                    // only the four expected keys, with their expected types, are passed on.
                    val out = try {
                        val owner = packageManager.resolveContentProvider("com.freekiosk.updatelease", 0)?.packageName
                        if (owner != "com.freekiosk") null
                        else contentResolver.call(Uri.parse("content://com.freekiosk.updatelease"), call.method, null, null)?.let { b ->
                            val m = HashMap<String, Any>()
                            (b.get("pending") as? Boolean)?.let { m["pending"] = it }
                            (b.get("granted") as? Boolean)?.let { m["granted"] = it }
                            (b.get("package") as? String)?.let { m["package"] = it.take(200) }
                            (b.get("versionCode") as? Number)?.let { m["versionCode"] = it.toLong() }
                            m
                        }
                    } catch (e: Exception) {
                        null
                    }
                    main.post { try { result.success(out) } catch (e: Exception) { result.success(null) } }
                }.start()
                else -> result.notImplemented()
            }
        }
        // lib/screen_sleep.dart: Android sleeps the screen. FreeKiosk (Device Owner) writes the system screen-off timeout
        // through its content provider; the PDV only holds FLAG_KEEP_SCREEN_ON while a payment or a page is open.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ibirapay/screen").setMethodCallHandler { call, result ->
            when (call.method) {
                "keepOn" -> {
                    if (call.arguments == true) window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    else window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    result.success(null)
                }
                "timeout" -> Thread {
                    // false when FreeKiosk is absent, is not the build with `screenTimeout`, or is not Device Owner; the
                    // authority must belong to com.freekiosk, like the update lease above
                    val ok = try {
                        val owner = packageManager.resolveContentProvider("com.freekiosk.updatelease", 0)?.packageName
                        val seconds = call.arguments as? Int
                        if (owner != "com.freekiosk" || seconds == null) false
                        else contentResolver.call(Uri.parse("content://com.freekiosk.updatelease"), "screenTimeout", seconds.toString(), null)
                            ?.containsKey("timeoutMs") == true
                    } catch (e: Exception) {
                        false
                    }
                    main.post { try { result.success(ok) } catch (e: Exception) { result.success(false) } }
                }.start()
                else -> result.notImplemented()
            }
        }
        // lib/wifi.dart: the till's Wi-Fi, done by FreeKiosk (Device Owner) because Settings cannot open in lock-task. Null =
        // FreeKiosk absent; {error} = it refused. Only the expected keys with their expected types are passed on, and the
        // password is never logged.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ibirapay/wifi").setMethodCallHandler { call, result ->
            val method = when (call.method) {
                "status" -> "wifiStatus"
                "scan" -> "wifiScan"
                "connect" -> "wifiConnect"
                "forget" -> "wifiForget"
                else -> return@setMethodCallHandler result.notImplemented()
            }
            Thread {
                val out: Map<String, Any>? = try {
                    val owner = packageManager.resolveContentProvider("com.freekiosk.updatelease", 0)?.packageName
                    // the password only goes to the app that IS this device's Device Owner: a package name alone could be
                    // squatted by another app while FreeKiosk is absent, but nobody else can hold the Device Owner role
                    val dpm = getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager
                    if (owner != "com.freekiosk" || !dpm.isDeviceOwnerApp("com.freekiosk")) null
                    else {
                        val extras = Bundle()
                        call.argument<String>("password")?.let { extras.putString("password", it) }
                        call.argument<String>("security")?.let { extras.putString("security", it) }
                        call.argument<Boolean>("hidden")?.let { extras.putBoolean("hidden", it) }
                        call.argument<Boolean>("confirm")?.let { extras.putBoolean("confirm", it) }
                        val b = contentResolver.call(Uri.parse("content://com.freekiosk.updatelease"), method, call.argument<String>("ssid"), extras)
                        if (b == null) null
                        else {
                            val m = HashMap<String, Any>()
                            for (k in listOf("enabled", "connected", "validated", "started", "forgotten")) (b.get(k) as? Boolean)?.let { m[k] = it }
                            (b.get("ssid") as? String)?.let { m["ssid"] = it.take(64) }
                            (b.get("level") as? Number)?.let { m["level"] = it.toInt() }
                            b.getParcelableArrayList<Bundle>("networks")?.let { list ->
                                m["networks"] = list.take(100).map { n ->
                                    mapOf(
                                        "ssid" to (n.getString("ssid") ?: "").take(64),
                                        "level" to n.getInt("level"),
                                        "security" to (n.getString("security") ?: "unsupported"),
                                        "saved" to n.getBoolean("saved"),
                                        "connected" to n.getBoolean("connected"),
                                    )
                                }
                            }
                            m
                        }
                    }
                } catch (e: Exception) {
                    mapOf("error" to (e.message ?: e.javaClass.simpleName).take(160))
                }
                main.post { try { result.success(out) } catch (e: Exception) { result.success(null) } }
            }.start()
        }
        // Device gallery for product photos (lib/photo_page.dart): an in-app grid, because under
        // FreeKiosk's lock any external app that comes to the foreground is thrown out and the
        // till restarts, losing the product form. Hence a channel instead of image_picker here.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ibirapay/gallery").setMethodCallHandler { call, result ->
            when (call.method) {
                "listImages" ->
                    Thread {
                        val imgs = listImages()
                        main.post { result.success(imgs) }
                    }.start()
                "hasMediaPermission" -> result.success(hasMediaPermission())
                "requestMediaPermission" -> requestMediaPermission(result)
                "shouldShowRationale" ->
                    result.success(shouldShowRequestPermissionRationale(mediaPerm()))
                else -> result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ibirapay/printer").setMethodCallHandler { call, result ->
            if (call.method == "print") print(call.argument<String>("text") ?: "", result) else result.notImplemented()
        }
        // InfiniteTap (lib/infinitetap.dart): opens ONLY the InfinitePay app, in its own task, with the Tap deeplink; the
        // results TapResultActivity saved are read with peek and removed with ack once the till stored them.
        tap = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ibirapay/infinitetap").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "launch" -> {
                        val url = call.arguments as? String
                        if (url == null || !url.startsWith(INFINITETAP)) {
                            result.error("url", "não é um deeplink do InfiniteTap", null)
                        } else {
                            try {
                                startActivity(
                                    Intent(Intent.ACTION_VIEW, Uri.parse(url))
                                        .setPackage(INFINITEPAY)
                                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                                )
                                result.success(null)
                            } catch (_: ActivityNotFoundException) {
                                result.error("missing", "o app InfinitePay não está instalado neste celular", null)
                            }
                        }
                    }
                    "installed" -> result.success(
                        try {
                            @Suppress("DEPRECATION") packageManager.getPackageInfo(INFINITEPAY, 0)
                            true
                        } catch (_: PackageManager.NameNotFoundException) {
                            false
                        },
                    )
                    "peek" -> result.success(TapResults.peek(this@MainActivity))
                    "ack" -> {
                        TapResults.ack(this@MainActivity, (call.arguments as? List<*>)?.filterIsInstance<String>() ?: emptyList())
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    private fun mediaPerm(): String =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU)
            android.Manifest.permission.READ_MEDIA_IMAGES
        else
            android.Manifest.permission.READ_EXTERNAL_STORAGE

    private fun hasMediaPermission(): Boolean =
        checkSelfPermission(mediaPerm()) == PackageManager.PERMISSION_GRANTED

    private fun requestMediaPermission(result: MethodChannel.Result) {
        pendingPerm = result
        requestPermissions(arrayOf(mediaPerm()), 901)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 901) {
            pendingPerm?.success(grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED)
            pendingPerm = null
        }
    }

    /// Recent device images as {path, name}, newest first; empty until the media permission is granted.
    private fun listImages(): List<Map<String, Any>> {
        if (!hasMediaPermission()) return emptyList()
        val out = ArrayList<Map<String, Any>>()
        contentResolver.query(
            android.provider.MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
            arrayOf(
                android.provider.MediaStore.Images.Media._ID,
                android.provider.MediaStore.Images.Media.DISPLAY_NAME,
                android.provider.MediaStore.Images.Media.DATA,
            ),
            null, null,
            "${android.provider.MediaStore.Images.Media.DATE_ADDED} DESC",
        )?.use { c ->
            val idI = c.getColumnIndexOrThrow(android.provider.MediaStore.Images.Media._ID)
            val nameI = c.getColumnIndexOrThrow(android.provider.MediaStore.Images.Media.DISPLAY_NAME)
            val dataI = c.getColumnIndexOrThrow(android.provider.MediaStore.Images.Media.DATA)
            while (c.moveToNext() && out.size < 300) {
                val p = c.getString(dataI) ?: continue
                out.add(mapOf("path" to p, "name" to (c.getString(nameI) ?: ""), "id" to c.getLong(idI)))
            }
        }
        return out
    }

    private fun print(text: String, result: MethodChannel.Result) {
        val p = printer ?: return result.error("printer", "impressora não encontrada", null)
        val replied = AtomicBoolean(false)
        fun reply(error: String?) {
            if (replied.compareAndSet(false, true)) main.post { if (error == null) result.success(null) else result.error("printer", error, null) }
        }
        // every step reports through a callback; the job is done when the final performPrint answers
        val failed = AtomicBoolean(false)
        val step = object : IPosPrinterCallback.Stub() {
            override fun onRunResult(isSuccess: Boolean) { if (!isSuccess) failed.set(true) }
            override fun onReturnString(s: String?) {}
        }
        val done = object : IPosPrinterCallback.Stub() {
            override fun onRunResult(isSuccess: Boolean) =
                reply(if (isSuccess && !failed.get()) null else "a impressora recusou a impressão")
            override fun onReturnString(s: String?) {}
        }
        Thread {
            try {
                when (p.printerStatus) {
                    0 -> {}
                    1 -> return@Thread reply("impressora sem papel")
                    2, 3 -> return@Thread reply("impressora superaquecida")
                    4 -> return@Thread reply("impressora ocupada")
                    else -> return@Thread reply("impressora com erro (status ${p.printerStatus})")
                }
                p.printerInit(step)
                p.setPrinterPrintFontSize(24, step)
                p.printText(text.trimEnd() + "\n", step)
                p.printerPerformPrint(3, done)
            } catch (e: Exception) {
                reply("falha ao falar com a impressora (${e.javaClass.simpleName})")
            }
        }.start()
    }

    // null = nothing picked (also what a kiosk that blocks the picker returns)
    @Deprecated("FlutterActivity has no Activity Result API")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != PICK) return
        val result = picking ?: return
        picking = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null)
            return
        }
        try {
            val size = contentResolver.openFileDescriptor(uri, "r")?.use { it.statSize } ?: -1L
            if (size > MAX_BYTES) {
                result.error("size", "o arquivo tem $size bytes: não é um backup da seed", null)
                return
            }
            result.success(contentResolver.openInputStream(uri)?.use { it.readBytes() })
        } catch (e: Exception) {
            result.error("read", e.message, null)
        }
    }

    override fun onDestroy() {
        try { unbindService(printerConn) } catch (_: IllegalArgumentException) { /* never bound */ }
        if (liveTask == taskId) liveTask = -1
        super.onDestroy()
    }

    companion object {
        private const val PICK = 4242
        private const val MAX_BYTES = 64 * 1024L
        private const val INFINITEPAY = "io.cloudwalk.infinitepaydash" // the CloudWalk app on Google Play
        private const val INFINITETAP = "infinitepaydash://infinitetap-app?"

        // the task of the running till, for TapResultActivity to bring back; -1 when no till is alive
        @Volatile var liveTask = -1
    }
}
