package app.tether.client.ui

import android.app.Activity
import android.content.Intent
import android.os.Bundle
import app.tether.client.model.telNumber

/**
 * tel: links and dial requests from other apps (ACTION_DIAL, ACTION_VIEW, ACTION_CALL): the number goes to the keypad.
 *
 * Baland: ACTION_CALL no longer calls at once. This activity is exported with no permission, so any app (with no
 * CALL_PHONE permission of its own) could have placed a call on the gateway's SIM without a prompt, e.g. a premium
 * number or a `*21*…#` call-forwarding code (docs/BALAND-AUDIT.md, A5). The user always presses Call on the keypad.
 */
class DialActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val number = telNumber(intent?.data?.schemeSpecificPart)
        startActivity(Intent(this, MainActivity::class.java).putExtra(MainActivity.EXTRA_NUMBER, number)
            .addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP))
        finish()
    }
}
