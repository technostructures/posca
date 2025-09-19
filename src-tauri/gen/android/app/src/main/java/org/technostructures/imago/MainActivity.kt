package org.technostructures.imago

import android.os.Bundle
import androidx.activity.enableEdgeToEdge
import android.view.KeyEvent
import android.webkit.WebView
import android.util.Log
import android.annotation.SuppressLint

class MainActivity : TauriActivity() {
  override fun onCreate(savedInstanceState: Bundle?) {
    enableEdgeToEdge()
    super.onCreate(savedInstanceState)
  }

  private lateinit var currentWebView: WebView
  override fun onWebViewCreate(webView: WebView) {
    currentWebView = webView
  }

  // we try to intercept the back button to go back in history
  // instead of leaving the app
  override fun dispatchKeyEvent(event: KeyEvent): Boolean {
    if (event.keyCode == KeyEvent.KEYCODE_BACK && event.action == KeyEvent.ACTION_UP) {
      val historyList = currentWebView!!.copyBackForwardList()
      val canGoBackAndroid = historyList.currentIndex > 0
      if (canGoBackAndroid){

        Log.e("WebViewHistory", "Back pressed, going back in history0")
        currentWebView.evaluateJavascript("console.log(true);", null)
        currentWebView!!.evaluateJavascript("console.log(true);", null)

        currentWebView!!.evaluateJavascript("history.back();", null)

        return true
      }
      Log.i("WebViewHistory", "Back pressed but can't go back in history")
      return true

    }
    return super.dispatchKeyEvent(event)
  }

  // @SuppressLint("MissingSuperCall", "SetTextI18n")
  // @Deprecated("")
  // override fun onBackPressed() {
  //   currentWebView.evaluateJavascript("history.back();", null)
  //       Log.e("WebViewHistory", "Back pressed, going back in history2")
  // }
  //
  // override fun onKeyDown(keyCode: Int, event: KeyEvent?): Boolean {
  //   if (keyCode == KeyEvent.KEYCODE_BACK) {
  //     currentWebView.goBack()
  //   currentWebView.evaluateJavascript("history.back();", null)
  //       Log.e("WebViewHistory", "Back pressed, going back in history3")
  //     return true
  //   }
  //   return super.onKeyDown(keyCode, event)
  // }
}