package com.example.find_pet

import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.util.Base64
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import java.security.MessageDigest

class MainActivity : FlutterActivity() {
	override fun onCreate(savedInstanceState: Bundle?) {
		super.onCreate(savedInstanceState)
		try {
			val info = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
				packageManager.getPackageInfo(packageName, PackageManager.GET_SIGNING_CERTIFICATES)
			} else {
				packageManager.getPackageInfo(packageName, PackageManager.GET_SIGNATURES)
			}

			val signatures = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
				info.signingInfo?.apkContentsSigners ?: emptyArray()
			} else {
				@Suppress("DEPRECATION")
				info.signatures ?: emptyArray()
			}

			for (signature in signatures) {
				val md = MessageDigest.getInstance("SHA")
				md.update(signature.toByteArray())
				val keyHash = Base64.encodeToString(md.digest(), Base64.DEFAULT)
				Log.d("KeyHash", keyHash)
			}
		} catch (e: Exception) {
			Log.e("KeyHash", "Error calculando key hash", e)
		}
	}
}
