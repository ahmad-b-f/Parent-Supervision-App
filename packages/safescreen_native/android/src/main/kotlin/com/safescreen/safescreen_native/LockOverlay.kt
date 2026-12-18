package com.safescreen.safescreen_native

import android.content.Context
import android.content.Intent
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.view.KeyEvent
import android.view.LayoutInflater
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.TextView

object LockOverlay {
    private const val WATCHDOG_MS = 10_000L

    private val mainHandler = Handler(Looper.getMainLooper())
    private var overlayView: View? = null
    private var windowManager: WindowManager? = null
    private var currentTitleView: TextView? = null
    private var currentMessageView: TextView? = null
    private var currentOkButton: Button? = null
    private var currentAskLink: TextView? = null
    private var appContext: Context? = null

    private val watchdogRunnable = Runnable {
        val ctx = appContext
        if (ctx != null) {
            removeOverlayNow(ctx)
        } else {
            removeOverlayViewOnly()
        }
    }

    fun showLock(
        context: Context,
        pkg: String,
        title: String,
        message: String,
        okLabel: String,
        askLabel: String,
    ): Boolean {
        val appCtx = context.applicationContext
        appContext = appCtx

        if (!Settings.canDrawOverlays(appCtx)) {
            hideLock(appCtx)
            return false
        }

        mainHandler.post {
            if (!Settings.canDrawOverlays(appCtx)) {
                removeOverlayNow(appCtx)
                return@post
            }

            mainHandler.removeCallbacks(watchdogRunnable)
            mainHandler.postDelayed(watchdogRunnable, WATCHDOG_MS)

            val existing = overlayView
            if (existing != null && existing.isAttachedToWindow) {
                bindContent(title, message, okLabel, askLabel)
                return@post
            }

            removeOverlayViewOnly()
            createAndAttachOverlay(appCtx, title, message, okLabel, askLabel)
        }
        return true
    }

    fun hideLock(context: Context) {
        val appCtx = context.applicationContext
        mainHandler.post {
            mainHandler.removeCallbacks(watchdogRunnable)
            removeOverlayNow(appCtx)
        }
    }

    fun isLockShowing(): Boolean = overlayView != null

    private fun createAndAttachOverlay(
        appCtx: Context,
        title: String,
        message: String,
        okLabel: String,
        askLabel: String,
    ) {
        val wm = appCtx.getSystemService(Context.WINDOW_SERVICE) as? WindowManager ?: return
        windowManager = wm

        val view = LayoutInflater.from(appCtx).inflate(R.layout.lock_overlay, null)
        val titleView = view.findViewById<TextView>(R.id.lock_title)
        val messageView = view.findViewById<TextView>(R.id.lock_message)
        val okButton = view.findViewById<Button>(R.id.lock_ok_button)
        val askLink = view.findViewById<TextView>(R.id.lock_ask_link)

        currentTitleView = titleView
        currentMessageView = messageView
        currentOkButton = okButton
        currentAskLink = askLink

        applyTypeface(appCtx, titleView, R.font.sora_bold)
        applyTypeface(appCtx, messageView, R.font.manrope_regular)
        applyTypeface(appCtx, okButton, R.font.sora_semibold)
        applyTypeface(appCtx, askLink, R.font.manrope_bold)

        bindContent(title, message, okLabel, askLabel)

        okButton.setOnClickListener {
            hideAndGoHome(appCtx)
        }

        askLink.setOnClickListener {
            mainHandler.removeCallbacks(watchdogRunnable)
            removeOverlayNow(appCtx)
            val chatIntent = Intent(Intent.ACTION_VIEW, Uri.parse("safescreen://child/chat")).apply {
                setPackage(appCtx.packageName)
                addFlags(
                    Intent.FLAG_ACTIVITY_NEW_TASK or
                        Intent.FLAG_ACTIVITY_SINGLE_TOP or
                        Intent.FLAG_ACTIVITY_CLEAR_TOP,
                )
            }
            try {
                appCtx.startActivity(chatIntent)
            } catch (_: Exception) {
                val launch = appCtx.packageManager.getLaunchIntentForPackage(appCtx.packageName)
                launch?.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                if (launch != null) appCtx.startActivity(launch)
            }
        }

        view.isFocusableInTouchMode = true
        view.requestFocus()
        view.setOnKeyListener { _, keyCode, event ->
            if (keyCode == KeyEvent.KEYCODE_BACK && event.action == KeyEvent.ACTION_UP) {
                hideAndGoHome(appCtx)
                true
            } else {
                false
            }
        }

        val type = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            type,
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT,
        )

        try {
            wm.addView(view, params)
            overlayView = view
        } catch (_: Exception) {
            clearRefs()
        }
    }

    private fun hideAndGoHome(appCtx: Context) {
        mainHandler.removeCallbacks(watchdogRunnable)
        removeOverlayNow(appCtx)
        val homeIntent = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_HOME)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        try {
            appCtx.startActivity(homeIntent)
        } catch (_: Exception) {
        }
    }

    private fun bindContent(
        title: String,
        message: String,
        okLabel: String,
        askLabel: String,
    ) {
        currentTitleView?.text = title
        currentTitleView?.contentDescription = title
        currentMessageView?.text = message
        currentMessageView?.contentDescription = message
        currentOkButton?.text = okLabel
        currentOkButton?.contentDescription = okLabel
        currentAskLink?.text = askLabel
        currentAskLink?.contentDescription = askLabel
    }

    private fun applyTypeface(context: Context, view: TextView?, fontRes: Int) {
        if (view == null) return
        try {
            val typeface: Typeface = context.resources.getFont(fontRes)
            view.typeface = typeface
        } catch (_: Exception) {
        }
    }

    private fun removeOverlayNow(context: Context) {
        val view = overlayView
        if (view != null) {
            val wm = windowManager
                ?: (context.getSystemService(Context.WINDOW_SERVICE) as? WindowManager)
            try {
                if (view.isAttachedToWindow) {
                    wm?.removeViewImmediate(view)
                }
            } catch (_: Exception) {
            }
        }
        clearRefs()
    }

    private fun removeOverlayViewOnly() {
        val view = overlayView
        if (view != null) {
            try {
                if (view.isAttachedToWindow) {
                    windowManager?.removeViewImmediate(view)
                }
            } catch (_: Exception) {
            }
        }
        clearRefs()
    }

    private fun clearRefs() {
        overlayView = null
        currentTitleView = null
        currentMessageView = null
        currentOkButton = null
        currentAskLink = null
    }
}
