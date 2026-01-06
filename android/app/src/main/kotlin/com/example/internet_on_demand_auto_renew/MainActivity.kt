package com.example.internet_on_demand_auto_renew

import android.Manifest
import android.content.pm.PackageManager
import android.telephony.SmsManager
import android.os.Build
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    
    companion object {
        private const val SMS_METHOD_CHANNEL = "com.example.internet_on_demand_auto_renew/sms"
        private const val SMS_EVENT_CHANNEL = "com.example.internet_on_demand_auto_renew/sms_receiver"
        private const val SPEED_METHOD_CHANNEL = "com.example.internet_on_demand_auto_renew/speed"
        private const val SPEED_EVENT_CHANNEL = "com.example.internet_on_demand_auto_renew/speed_events"
        private const val SMS_PERMISSION_REQUEST_CODE = 100
        
        // Static event sink for SMS events (accessed by SmsReceiver)
        var smsEventSink: EventChannel.EventSink? = null
    }
    
    private val requiredSmsPermissions = arrayOf(
        Manifest.permission.SEND_SMS,
        Manifest.permission.RECEIVE_SMS,
        Manifest.permission.READ_SMS,
        Manifest.permission.READ_PHONE_STATE
    )
    
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // SMS Method Channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SMS_METHOD_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "sendSms" -> {
                    val phoneNumber = call.argument<String>("phoneNumber")
                    val message = call.argument<String>("message")
                    
                    if (phoneNumber == null || message == null) {
                        result.error("INVALID_ARGS", "Phone number and message are required", null)
                        return@setMethodCallHandler
                    }
                    
                    sendSms(phoneNumber, message, result)
                }
                "hasPermission" -> {
                    result.success(hasAllSmsPermissions())
                }
                "requestPermission" -> {
                    requestSmsPermissions()
                    result.success(hasAllSmsPermissions())
                }
                "isSupported" -> {
                    result.success(true) // Android always supports SMS
                }
                else -> result.notImplemented()
            }
        }
        
        // SMS Event Channel (for receiving SMS)
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, SMS_EVENT_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    smsEventSink = events
                }
                
                override fun onCancel(arguments: Any?) {
                    smsEventSink = null
                }
            }
        )
        
        // Speed Method Channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SPEED_METHOD_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isNetworkAvailable" -> {
                    result.success(isNetworkAvailable())
                }
                else -> result.notImplemented()
            }
        }
    }
    
    private fun sendSms(phoneNumber: String, message: String, result: MethodChannel.Result) {
        if (!hasAllSmsPermissions()) {
            result.success("permission_denied")
            return
        }
        
        try {
            val smsManager = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                getSystemService(SmsManager::class.java)
            } else {
                @Suppress("DEPRECATION")
                SmsManager.getDefault()
            }
            
            smsManager.sendTextMessage(phoneNumber, null, message, null, null)
            result.success("success")
        } catch (e: IllegalArgumentException) {
            result.success("invalid_number")
        } catch (e: Exception) {
            result.success("error")
        }
    }
    
    private fun hasAllSmsPermissions(): Boolean {
        return requiredSmsPermissions.all { permission ->
            ContextCompat.checkSelfPermission(this, permission) == PackageManager.PERMISSION_GRANTED
        }
    }
    
    private fun requestSmsPermissions() {
        val permissionsToRequest = requiredSmsPermissions.filter { permission ->
            ContextCompat.checkSelfPermission(this, permission) != PackageManager.PERMISSION_GRANTED
        }.toTypedArray()
        
        if (permissionsToRequest.isNotEmpty()) {
            ActivityCompat.requestPermissions(this, permissionsToRequest, SMS_PERMISSION_REQUEST_CODE)
        }
    }
    
    private fun isNetworkAvailable(): Boolean {
        val connectivityManager = getSystemService(android.content.Context.CONNECTIVITY_SERVICE) as android.net.ConnectivityManager
        val network = connectivityManager.activeNetwork ?: return false
        val capabilities = connectivityManager.getNetworkCapabilities(network) ?: return false
        return capabilities.hasCapability(android.net.NetworkCapabilities.NET_CAPABILITY_INTERNET)
    }
    
    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        // Permission result handling is done implicitly - the next hasPermission check will reflect the result
    }
}
