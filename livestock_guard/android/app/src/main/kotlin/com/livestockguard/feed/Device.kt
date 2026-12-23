package com.livestockguard.feed

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.speech.tts.TextToSpeech
import java.util.Locale

/** Reads text aloud. Used by lib/core/device_native.dart. */
class Device(private val context: Context) {
    private val main = Handler(Looper.getMainLooper())
    private var voice: TextToSpeech? = null

    /** Calls [done] with false when the phone has no voice for this language. */
    fun speak(text: String, lang: String, done: (Boolean) -> Unit) {
        val ready = voice
        if (ready != null) {
            done(say(ready, text, lang))
            return
        }
        var engine: TextToSpeech? = null
        engine = TextToSpeech(context.applicationContext) { status ->
            main.post {
                val v = engine
                if (status == TextToSpeech.SUCCESS && v != null) {
                    voice = v
                    done(say(v, text, lang))
                } else {
                    done(false)
                }
            }
        }
    }

    private fun say(v: TextToSpeech, text: String, lang: String): Boolean {
        val result = v.setLanguage(Locale(lang))
        if (result == TextToSpeech.LANG_MISSING_DATA || result == TextToSpeech.LANG_NOT_SUPPORTED) return false
        v.setSpeechRate(0.9f) // a little slower, easier to follow
        return v.speak(text, TextToSpeech.QUEUE_FLUSH, null, "livestockguard") == TextToSpeech.SUCCESS
    }

    fun close() {
        voice?.shutdown()
        voice = null
    }
}
