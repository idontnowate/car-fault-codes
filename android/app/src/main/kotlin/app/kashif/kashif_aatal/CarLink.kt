package app.kashif.kashif_aatal

import android.Manifest
import android.annotation.SuppressLint
import android.app.Activity
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothSocket
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.view.WindowManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.IOException
import java.util.UUID
import java.util.concurrent.Executors

/** Serial connection to a paired ELM327 adapter, the Wi-Fi binding for Wi-Fi adapters, and the system screens the app opens. */
class CarLink(private val activity: Activity, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    private val main = Handler(Looper.getMainLooper())
    private val worker = Executors.newSingleThreadExecutor()
    private var events: EventChannel.EventSink? = null
    private var permissionResult: MethodChannel.Result? = null

    private var socket: BluetoothSocket? = null

    /** The socket that is connecting now. Closing it ends the wait. */
    @Volatile private var trying: BluetoothSocket? = null

    /** Goes up with every connect and disconnect, so that an older attempt knows it is over. Changed on the main thread only. */
    @Volatile private var turn = 0

    init {
        MethodChannel(messenger, "app.kashif/link").setMethodCallHandler(this)
        EventChannel(messenger, "app.kashif/link/input").setStreamHandler(this)
    }

    private val adapter
        get() = (activity.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager)?.adapter

    private fun allowed() = Build.VERSION.SDK_INT < Build.VERSION_CODES.S ||
        activity.checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT) == PackageManager.PERMISSION_GRANTED

    override fun onListen(arguments: Any?, sink: EventChannel.EventSink) {
        events = sink
    }

    override fun onCancel(arguments: Any?) {
        events = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "bluetoothState" -> result.success(
                when {
                    adapter == null -> "unsupported"
                    !allowed() -> "denied"
                    adapter?.isEnabled != true -> "off"
                    else -> "ready"
                }
            )
            "askPermission" -> askPermission(result)
            "pairedDevices" -> pairedDevices(result)
            "openBluetoothSettings" -> open(Intent(Settings.ACTION_BLUETOOTH_SETTINGS), result)
            "openAppSettings" -> open(
                Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", activity.packageName, null)),
                result
            )
            "share" -> open(
                Intent.createChooser(
                    Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, call.arguments as String),
                    null
                ),
                result
            )
            "keepAwake" -> {
                val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
                if (call.arguments as Boolean) activity.window.addFlags(flag) else activity.window.clearFlags(flag)
                result.success(null)
            }
            "connect" -> connect(call.arguments as String, result)
            "write" -> write(call.arguments as ByteArray, result)
            "disconnect" -> {
                // a connection that was replaced meanwhile must not close the new one
                if (call.arguments == null || call.arguments == turn) disconnect()
                result.success(null)
            }
            "useWifi" -> result.success(useWifi(call.arguments as Boolean))
            else -> result.notImplemented()
        }
    }

    private fun open(intent: Intent, result: MethodChannel.Result) {
        try {
            activity.startActivity(intent)
            result.success(null)
        } catch (e: Exception) {
            result.error("open", e.message, null)
        }
    }

    private fun askPermission(result: MethodChannel.Result) {
        if (allowed()) return result.success(true)
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return result.success(false)
        permissionResult?.success(false)
        permissionResult = result
        activity.requestPermissions(arrayOf(Manifest.permission.BLUETOOTH_CONNECT), PERMISSION_REQUEST)
    }

    fun onPermission(requestCode: Int) {
        if (requestCode != PERMISSION_REQUEST) return
        permissionResult?.success(allowed())
        permissionResult = null
    }

    @SuppressLint("MissingPermission") // checked with allowed()
    private fun pairedDevices(result: MethodChannel.Result) {
        if (!allowed()) return result.error("denied", null, null)
        val list = adapter?.bondedDevices.orEmpty()
            .filter { it.type != BluetoothDevice.DEVICE_TYPE_LE } // only the serial profile is supported
            .map { mapOf("name" to it.name, "address" to it.address) }
        result.success(list)
    }

    @SuppressLint("MissingPermission")
    private fun connect(address: String, result: MethodChannel.Result) {
        val bluetooth = adapter
        if (!allowed()) return result.error("denied", null, null)
        if (bluetooth?.isEnabled != true) return result.error("off", null, null)
        disconnect()
        val mine = turn
        worker.execute {
            val device = bluetooth.getRemoteDevice(address)
            // cheap adapters often refuse the normal way in, so the other two follow
            val ways = listOf<() -> BluetoothSocket>(
                { device.createRfcommSocketToServiceRecord(SERIAL_PORT) },
                { device.createInsecureRfcommSocketToServiceRecord(SERIAL_PORT) },
                {
                    device.javaClass.getMethod("createRfcommSocket", Int::class.javaPrimitiveType)
                        .invoke(device, 1) as BluetoothSocket
                },
            )
            var problem: String? = null
            for (way in ways) {
                if (turn != mine) break
                var tried: BluetoothSocket? = null
                try {
                    tried = way()
                    trying = tried
                    if (turn == mine) tried.connect()
                    trying = null
                    main.post { opened(tried, mine, result) }
                    return@execute
                } catch (e: Exception) {
                    problem = e.message ?: e.javaClass.simpleName
                    trying = null
                    closeQuietly(tried)
                }
            }
            main.post { result.error(if (turn == mine) "connect" else "cancelled", problem, null) }
        }
    }

    private fun opened(new: BluetoothSocket, mine: Int, result: MethodChannel.Result) {
        if (turn != mine) {
            closeQuietly(new)
            return result.error("cancelled", null, null)
        }
        socket = new
        Thread({ receive(new) }, "obd-input").start()
        result.success(mine)
    }

    private fun receive(from: BluetoothSocket) {
        val buffer = ByteArray(1024)
        try {
            while (true) {
                val n = from.inputStream.read(buffer)
                if (n < 0) break
                val bytes = buffer.copyOf(n)
                main.post { if (socket === from) events?.success(bytes) }
            }
        } catch (_: IOException) {
            // closed by us or by the adapter; both end here
        }
        main.post {
            if (socket === from) {
                socket = null
                events?.error("lost", "connection closed", null)
            }
        }
        closeQuietly(from)
    }

    private fun write(bytes: ByteArray, result: MethodChannel.Result) {
        val to = socket ?: return result.error("lost", "not connected", null)
        worker.execute {
            try {
                to.outputStream.write(bytes)
                to.outputStream.flush()
                main.post { result.success(null) }
            } catch (e: IOException) {
                main.post { result.error("lost", e.message, null) }
            }
        }
    }

    /** Closes the connection, or ends the attempt that is still running. */
    private fun disconnect() {
        turn++
        closeQuietly(trying)
        closeQuietly(socket)
        socket = null
    }

    private fun closeQuietly(s: BluetoothSocket?) {
        try {
            s?.close()
        } catch (_: IOException) {
        }
    }

    @Suppress("DEPRECATION") // allNetworks is the only way to see a Wi-Fi without internet at once
    private fun useWifi(on: Boolean): Boolean {
        val manager = activity.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        if (!on) return manager.bindProcessToNetwork(null)
        val wifi = manager.allNetworks.firstOrNull {
            manager.getNetworkCapabilities(it)?.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) == true
        } ?: return false
        return manager.bindProcessToNetwork(wifi)
    }

    fun close() {
        disconnect()
        worker.shutdown()
    }

    private companion object {
        const val PERMISSION_REQUEST = 7301
        val SERIAL_PORT: UUID = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB")
    }
}
