package com.ibirapay.ibirapay_pdv

import android.app.Activity
import android.app.ActivityManager
import android.content.Context
import android.content.Intent
import android.os.Bundle
import org.json.JSONArray

// InfiniteTap (lib/infinitetap.dart): when a Tap ends, the InfinitePay app opens ibirapaycaixa://infinitetap/result?...
// This activity only receives that URI. It saves it where the till reads it (SharedPreferences, written before anything
// else: it survives the process being killed while the customer taps), brings the till's own task back and finishes.
// It never starts MainActivity in this task: MainActivity has an empty taskAffinity, so starting it from the InfinitePay
// task would stack a second till (a second Flutter engine) instead of returning to the open sale.
class TapResultActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val uri = intent?.data
        if (uri != null && uri.scheme == SCHEME && uri.host == HOST) TapResults.add(this, uri.toString())
        val task = MainActivity.liveTask
        if (task != -1) {
            (getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager).moveTaskToFront(task, 0)
        } else {
            // the till was not running (killed during the Tap): a cold start reads the saved result at launch
            packageManager.getLaunchIntentForPackage(packageName)?.let { startActivity(it.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)) }
        }
        finish()
    }

    companion object {
        const val SCHEME = "ibirapaycaixa"
        const val HOST = "infinitetap"
    }
}

// The Tap results not yet written to the till's database, oldest first. Dart reads them (peek) and removes only the
// ones it has stored (ack), so a crash between the two loses nothing. Anyone can open our deeplink, so the queue is
// capped: past MAX the oldest goes (real results are acked as soon as the till sees them).
object TapResults {
    private const val PREFS = "infinitetap"
    private const val KEY = "results"
    private const val MAX = 50
    private const val MAX_LEN = 4096

    private fun prefs(c: Context) = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    private fun read(c: Context): MutableList<String> {
        val a = try { JSONArray(prefs(c).getString(KEY, "[]")) } catch (_: Exception) { JSONArray() }
        return MutableList(a.length()) { a.optString(it) }
    }

    private fun write(c: Context, all: List<String>) {
        prefs(c).edit().putString(KEY, JSONArray(all).toString()).commit() // commit: on disk before the till returns
    }

    @Synchronized fun add(c: Context, uri: String) {
        if (uri.length > MAX_LEN) return
        val all = read(c)
        if (uri in all) return
        all.add(uri)
        while (all.size > MAX) all.removeAt(0)
        write(c, all)
    }

    @Synchronized fun peek(c: Context): List<String> = read(c)

    @Synchronized fun ack(c: Context, done: Collection<String>) {
        val all = read(c)
        if (all.removeAll(done.toSet())) write(c, all)
    }
}
