package com.totallynotguilty.app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec

class MainActivity : FlutterActivity() {
    private var clip: ClipEncoder? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        // L'encodage tourne sur un fil à part : l'interface reste fluide.
        val channel = MethodChannel(messenger, "totallynotguilty/clip", StandardMethodCodec.INSTANCE, messenger.makeBackgroundTaskQueue())
        channel.setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "start" -> {
                        clip?.cancel()
                        clip = ClipEncoder(
                            path = call.argument<String>("path")!!,
                            width = call.argument<Int>("width")!!,
                            height = call.argument<Int>("height")!!,
                            fps = call.argument<Int>("fps")!!,
                            rate = call.argument<Int>("rate")!!,
                            pcm = call.argument<ByteArray>("pcm")!!,
                        )
                        result.success(null)
                    }
                    "frame" -> {
                        clip!!.frame(call.argument<Int>("index")!!, call.argument<ByteArray>("rgba")!!)
                        result.success(null)
                    }
                    "finish" -> {
                        clip!!.finish()
                        clip = null
                        result.success(null)
                    }
                    "cancel" -> {
                        clip?.cancel()
                        clip = null
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                clip?.cancel()
                clip = null
                result.error("clip", e.message, null)
            }
        }
    }
}
