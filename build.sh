#!/usr/bin/env bash
# =====================================================================
#  DINODRA — APK yig'uvchi skript
#  GitHub Actions ichida ishlaydi. Android loyihani noldan yaratadi,
#  index.html ni ichiga joylaydi va imzolangan APK chiqaradi.
#  Repoda faqat: index.html + build.sh + .github/workflows/build.yml
# =====================================================================
set -euo pipefail

ROOT="$(pwd)"
P="$ROOT/build-app"
APP="$P/app/src/main"
GRADLE_VERSION="8.7"

echo ">> Loyiha tuzilmasi yaratilyapti..."
rm -rf "$P"
mkdir -p "$APP/java/uz/dinov/dinodra" "$APP/assets" "$APP/res/values" "$APP/res/drawable" "$APP/res/mipmap-anydpi-v26"

# --- Ilova ichidagi sahifa (index.html) va qo'shimcha media fayllar ---
cp "$ROOT/index.html" "$APP/assets/index.html"
for f in "$ROOT"/*.png "$ROOT"/*.jpg "$ROOT"/*.jpeg "$ROOT"/*.webp "$ROOT"/*.svg "$ROOT"/*.mp3; do
  if [ -f "$f" ]; then cp "$f" "$APP/assets/"; fi
done

# --- Gradle sozlamalari ---
cat > "$P/settings.gradle" <<'EOF'
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}
rootProject.name = "DINODRA"
include ':app'
EOF

cat > "$P/build.gradle" <<'EOF'
plugins {
    id 'com.android.application' version '8.5.2' apply false
}
EOF

cat > "$P/gradle.properties" <<'EOF'
org.gradle.jvmargs=-Xmx2048m -Dfile.encoding=UTF-8
android.useAndroidX=true
EOF

SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
if [ -n "$SDK" ]; then echo "sdk.dir=$SDK" > "$P/local.properties"; fi

cat > "$P/app/build.gradle" <<'EOF'
plugins {
    id 'com.android.application'
}

def runNumber = (System.getenv("GITHUB_RUN_NUMBER") ?: "1") as Integer

android {
    namespace 'uz.dinov.dinodra'
    compileSdk 34

    defaultConfig {
        applicationId "uz.dinov.dinodra"
        minSdk 26
        targetSdk 34
        versionCode runNumber
        versionName "1.0." + runNumber
    }

    signingConfigs {
        dino {
            storeFile file('dinodra.jks')
            storeType 'pkcs12'
            storePassword 'dinodra123'
            keyAlias 'dinodra'
            keyPassword 'dinodra123'
        }
    }

    buildTypes {
        release {
            minifyEnabled false
            signingConfig signingConfigs.dino
        }
        debug {
            signingConfig signingConfigs.dino
        }
    }

    compileOptions {
        sourceCompatibility JavaVersion.VERSION_17
        targetCompatibility JavaVersion.VERSION_17
    }

    lint {
        checkReleaseBuilds false
        abortOnError false
    }
}
EOF

# --- Manifest ---
cat > "$APP/AndroidManifest.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <uses-permission android:name="android.permission.INTERNET" />

    <application
        android:label="DINODRA"
        android:icon="@mipmap/ic_launcher"
        android:roundIcon="@mipmap/ic_launcher"
        android:theme="@style/DinoTheme"
        android:allowBackup="true"
        android:usesCleartextTraffic="false">

        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:configChanges="orientation|screenSize|smallestScreenSize|screenLayout|keyboard|keyboardHidden|uiMode|density"
            android:windowSoftInputMode="adjustResize">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
EOF

# --- Ranglar va tema ---
cat > "$APP/res/values/colors.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="dino_bg">#FF050605</color>
    <color name="dino_neon">#FF39FF14</color>
</resources>
EOF

cat > "$APP/res/values/styles.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="DinoTheme" parent="android:Theme.Material.NoActionBar">
        <item name="android:windowBackground">@color/dino_bg</item>
        <item name="android:statusBarColor">@color/dino_bg</item>
        <item name="android:navigationBarColor">@color/dino_bg</item>
        <item name="android:colorAccent">@color/dino_neon</item>
    </style>
</resources>
EOF

# --- Ikonka (adaptive icon, vektor — PNG kerak emas) ---
cat > "$APP/res/mipmap-anydpi-v26/ic_launcher.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/dino_bg" />
    <foreground android:drawable="@drawable/ic_dino" />
</adaptive-icon>
EOF

cat > "$APP/res/drawable/ic_dino.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <group
        android:translateX="23"
        android:translateY="21"
        android:scaleX="0.62"
        android:scaleY="0.62">
        <group android:translateX="-6">
            <path
                android:fillColor="#39FF14"
                android:pathData="M20,140 L24,62 L21,47 L27,34 L32,41 L36,23 L43,36 L50,19 L55,33 L62,26 L64,36 L80,37 L93,45 L91,53 L73,56 L87,60 L83,67 L67,71 L54,72 L52,140 Z" />
            <path
                android:fillColor="#39FF14"
                android:pathData="M77,54.5 L81,54 L79,58.5 Z M83,54 L87,53.6 L85,57.6 Z" />
            <path
                android:fillColor="#050605"
                android:pathData="M57,44.5 L70,41 L68.5,47.5 L59,47.5 Z" />
            <path
                android:fillColor="#050605"
                android:pathData="M55,39.5 L73,35 L73.5,37.8 L56,42.6 Z" />
            <path
                android:fillColor="#39FF14"
                android:pathData="M64.3,44.6 a1.7,1.7 0 1,0 3.4,0 a1.7,1.7 0 1,0 -3.4,0 Z" />
            <path
                android:fillColor="#050605"
                android:pathData="M85.6,44.5 a1.4,1.4 0 1,0 2.8,0 a1.4,1.4 0 1,0 -2.8,0 Z" />
            <path
                android:strokeColor="#050605"
                android:strokeWidth="1.6"
                android:strokeLineCap="round"
                android:pathData="M30,70 L37,64 M33,78 L40,72 M29,56 L35,51 M32,88 L39,82" />
        </group>
    </group>
</vector>
EOF

# --- Asosiy Java kodi: WebView + AI so'rovlari uchun native ko'prik ---
cat > "$APP/java/uz/dinov/dinodra/MainActivity.java" <<'EOF'
package uz.dinov.dinodra;

import android.app.Activity;
import android.content.ClipData;
import android.content.ClipboardManager;
import android.content.Context;
import android.content.Intent;
import android.graphics.Color;
import android.net.Uri;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.webkit.JavascriptInterface;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceRequest;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;

import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.Iterator;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

public class MainActivity extends Activity {

    private static final int BG = Color.parseColor("#050605");
    private WebView web;
    private final ExecutorService pool = Executors.newCachedThreadPool();
    private final Handler ui = new Handler(Looper.getMainLooper());

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().setStatusBarColor(BG);
        getWindow().setNavigationBarColor(BG);

        web = new WebView(this);
        web.setBackgroundColor(BG);
        WebSettings s = web.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setTextZoom(100);
        s.setMediaPlaybackRequiresUserGesture(false);

        web.addJavascriptInterface(new Bridge(), "DinoBridge");
        web.setWebChromeClient(new WebChromeClient());
        web.setWebViewClient(new WebViewClient() {
            @Override
            public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
                return openExternal(request.getUrl());
            }
        });

        setContentView(web);
        web.loadUrl("file:///android_asset/index.html");
    }

    private boolean openExternal(Uri uri) {
        String scheme = uri.getScheme();
        if (scheme == null || scheme.equals("file")) return false;
        try {
            startActivity(new Intent(Intent.ACTION_VIEW, uri));
        } catch (Exception ignored) {
        }
        return true;
    }

    @Override
    public void onBackPressed() {
        if (web == null) {
            finish();
            return;
        }
        web.evaluateJavascript("(window.dinoBack&&window.dinoBack())?'1':'0'", value -> {
            if (value == null || !value.contains("1")) finish();
        });
    }

    @Override
    protected void onDestroy() {
        pool.shutdownNow();
        if (web != null) {
            web.destroy();
            web = null;
        }
        super.onDestroy();
    }

    private static String readAll(InputStream in) throws IOException {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        byte[] buf = new byte[8192];
        int n;
        while ((n = in.read(buf)) > 0) out.write(buf, 0, n);
        in.close();
        return new String(out.toByteArray(), StandardCharsets.UTF_8);
    }

    /** JS -> Java ko'prigi. AI so'rovlarini telefonning o'zi yuboradi (CORS muammosi yo'q). */
    public class Bridge {

        @JavascriptInterface
        public void request(final String id, final String url, final String headersJson, final String body) {
            pool.execute(() -> {
                int code;
                String text;
                HttpURLConnection c = null;
                try {
                    c = (HttpURLConnection) new URL(url).openConnection();
                    c.setConnectTimeout(20000);
                    c.setReadTimeout(120000);
                    boolean post = body != null && body.length() > 0;
                    c.setRequestMethod(post ? "POST" : "GET");
                    if (headersJson != null && headersJson.length() > 0) {
                        JSONObject h = new JSONObject(headersJson);
                        Iterator<String> keys = h.keys();
                        while (keys.hasNext()) {
                            String k = keys.next();
                            c.setRequestProperty(k, h.optString(k));
                        }
                    }
                    if (post) {
                        byte[] bytes = body.getBytes(StandardCharsets.UTF_8);
                        c.setDoOutput(true);
                        c.setFixedLengthStreamingMode(bytes.length);
                        OutputStream os = c.getOutputStream();
                        os.write(bytes);
                        os.close();
                    }
                    code = c.getResponseCode();
                    InputStream in = code >= 400 ? c.getErrorStream() : c.getInputStream();
                    text = in == null ? "" : readAll(in);
                } catch (Exception e) {
                    code = 0;
                    text = e.getClass().getSimpleName() + ": " + e.getMessage();
                } finally {
                    if (c != null) c.disconnect();
                }
                final String js = "window.__dinoResolve&&window.__dinoResolve("
                        + JSONObject.quote(id) + "," + code + "," + JSONObject.quote(text) + ")";
                ui.post(() -> {
                    if (web != null) web.evaluateJavascript(js, null);
                });
            });
        }

        @JavascriptInterface
        public void copy(final String text) {
            ui.post(() -> {
                ClipboardManager cm = (ClipboardManager) getSystemService(Context.CLIPBOARD_SERVICE);
                if (cm != null) cm.setPrimaryClip(ClipData.newPlainText("DINODRA", text));
            });
        }
    }
}
EOF

# --- Imzo kaliti (doim bir xil — yangi versiya eskisining ustiga o'rnatiladi) ---
base64 -d > "$P/app/dinodra.jks" <<'EOF'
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
EOF

# --- Gradle'ni yuklab olish va APK yig'ish ---
GD="$HOME/gradle-$GRADLE_VERSION"
if [ ! -x "$GD/bin/gradle" ]; then
  echo ">> Gradle $GRADLE_VERSION yuklanyapti..."
  curl -sSL -o /tmp/gradle.zip "https://services.gradle.org/distributions/gradle-$GRADLE_VERSION-bin.zip"
  unzip -q -o /tmp/gradle.zip -d "$HOME"
fi

echo ">> APK yig'ilyapti..."
"$GD/bin/gradle" -p "$P" --no-daemon --stacktrace assembleRelease

cp "$P/app/build/outputs/apk/release/app-release.apk" "$ROOT/DINODRA.apk"
echo ">> Tayyor: DINODRA.apk ($(du -h "$ROOT/DINODRA.apk" | cut -f1))"
