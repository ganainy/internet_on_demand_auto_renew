package com.example.internet_on_demand_auto_renew

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.provider.Telephony
import android.util.Log

/**
 * Broadcast receiver for incoming SMS messages.
 * 
 * Receives SMS broadcasts and forwards them to Flutter via EventChannel.
 */
class SmsReceiver : BroadcastReceiver() {
    
    companion object {
        private const val TAG = "SmsReceiver"
    }
    
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Telephony.Sms.Intents.SMS_RECEIVED_ACTION) {
            return
        }
        
        try {
            val messages = Telephony.Sms.Intents.getMessagesFromIntent(intent)
            
            // Combine multi-part messages
            val messagesByAddress = mutableMapOf<String, StringBuilder>()
            var latestTimestamp = 0L
            
            for (sms in messages) {
                val sender = sms.originatingAddress ?: "unknown"
                val body = sms.messageBody ?: ""
                val timestamp = sms.timestampMillis
                
                if (timestamp > latestTimestamp) {
                    latestTimestamp = timestamp
                }
                
                messagesByAddress.getOrPut(sender) { StringBuilder() }.append(body)
            }
            
            // Send each complete message to Flutter
            for ((sender, bodyBuilder) in messagesByAddress) {
                val messageData = mapOf(
                    "sender" to sender,
                    "body" to bodyBuilder.toString(),
                    "timestamp" to latestTimestamp
                )
                
                Log.d(TAG, "Received SMS from $sender: ${bodyBuilder.toString().take(50)}...")
                
                // Send to Flutter via EventChannel
                MainActivity.smsEventSink?.success(messageData)
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error processing SMS: ${e.message}", e)
        }
    }
}
