// Запускается ПОСЛЕ `npx cap add android` и ДО `npx cap sync android`.
// 1) capacitor.config.json: приложение грузит живой сайт (SITE_URL) → обновления дневника приходят сами;
//    встроенная копия www/ остаётся запасной (офлайн при первом запуске).
// 2) AndroidManifest.xml: аппаратное ускорение (GPU).
// 3) MainActivity.java: GPU-слой WebView, 120 Гц, проверка обновлений при возврате в приложение.
import fs from "node:fs";
import path from "node:path";

const SITE = (process.env.SITE_URL || "").trim();
const APP_ID = JSON.parse(fs.readFileSync("capacitor.config.json", "utf8")).appId;

// --- 1. capacitor.config.json
const cfg = JSON.parse(fs.readFileSync("capacitor.config.json", "utf8"));
cfg.server = cfg.server || {};
if (SITE) {
  const u = new URL(SITE);
  cfg.server.url = u.href;
  cfg.server.cleartext = false;
  cfg.server.allowNavigation = [u.host];
  cfg.server.errorPath = "offline.html";
  console.log("Режим живого сайта:", u.href);
} else {
  delete cfg.server.url;
  console.warn("ВНИМАНИЕ: SITE_URL не задан — приложение будет работать со встроенной копией и НЕ будет получать обновления.");
}
fs.writeFileSync("capacitor.config.json", JSON.stringify(cfg, null, 2));

// --- запасная страница на случай, когда сайт недоступен и в кэше пусто
fs.mkdirSync("www", { recursive: true });
fs.writeFileSync(
  path.join("www", "offline.html"),
  `<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<body style="margin:0;background:#000;color:#fff;font:16px system-ui;display:grid;place-items:center;height:100vh;text-align:center">
<div><h2>Нет связи</h2><p>Откройте приложение при подключении к интернету один раз —<br>дальше оно будет работать офлайн.</p>
<button onclick="location.href=location.origin" style="padding:10px 20px;border:0;border-radius:12px;font-size:16px">Повторить</button></div>`
);

// --- 2. AndroidManifest.xml
const manifestPath = "android/app/src/main/AndroidManifest.xml";
let mf = fs.readFileSync(manifestPath, "utf8");
if (!/android:hardwareAccelerated=/.test(mf)) mf = mf.replace("<application", '<application android:hardwareAccelerated="true"');
fs.writeFileSync(manifestPath, mf);

// --- 3. MainActivity.java
const dir = path.join("android/app/src/main/java", ...APP_ID.split("."));
fs.mkdirSync(dir, { recursive: true });
fs.writeFileSync(
  path.join(dir, "MainActivity.java"),
  `package ${APP_ID};

import android.os.Build;
import android.os.Bundle;
import android.view.Display;
import android.view.View;
import android.view.Window;
import android.view.WindowManager;
import android.webkit.WebSettings;
import android.webkit.WebView;

import com.getcapacitor.BridgeActivity;

public class MainActivity extends BridgeActivity {

    @Override
    public void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        requestHighRefreshRate();
    }

    @Override
    public void onStart() {
        super.onStart();
        tuneWebView();
    }

    // Вернулись в приложение — просим сервис-воркер проверить свежую версию дневника
    @Override
    public void onResume() {
        super.onResume();
        requestHighRefreshRate();
        WebView wv = getBridge() != null ? getBridge().getWebView() : null;
        if (wv != null) {
            wv.evaluateJavascript(
                "try{navigator.serviceWorker&&navigator.serviceWorker.getRegistration().then(function(r){r&&r.update()});" +
                "document.dispatchEvent(new Event('visibilitychange'))}catch(e){}", null);
        }
    }

    private void tuneWebView() {
        WebView wv = getBridge().getWebView();
        // GPU: композитинг страницы на аппаратном слое
        wv.setLayerType(View.LAYER_TYPE_HARDWARE, null);
        WebSettings s = wv.getSettings();
        s.setDomStorageEnabled(true);
        s.setCacheMode(WebSettings.LOAD_DEFAULT);
        if (Build.VERSION.SDK_INT >= 23) s.setOffscreenPreRaster(true); // растр за экраном → меньше подлагов при прокрутке
        wv.setOverScrollMode(View.OVER_SCROLL_NEVER);
    }

    // 120 Гц: выбираем самый высокий режим экрана с тем же разрешением
    private void requestHighRefreshRate() {
        try {
            Window w = getWindow();
            WindowManager.LayoutParams lp = w.getAttributes();
            if (Build.VERSION.SDK_INT >= 23) {
                Display d = Build.VERSION.SDK_INT >= 30 ? getDisplay() : getWindowManager().getDefaultDisplay();
                if (d != null) {
                    Display.Mode cur = d.getMode();
                    float best = cur.getRefreshRate();
                    int bestId = cur.getModeId();
                    for (Display.Mode m : d.getSupportedModes()) {
                        if (m.getPhysicalWidth() == cur.getPhysicalWidth()
                                && m.getPhysicalHeight() == cur.getPhysicalHeight()
                                && m.getRefreshRate() > best) {
                            best = m.getRefreshRate();
                            bestId = m.getModeId();
                        }
                    }
                    lp.preferredDisplayModeId = bestId;
                    if (Build.VERSION.SDK_INT >= 30) lp.preferredRefreshRate = best;
                    w.setAttributes(lp);
                }
            }
        } catch (Throwable ignored) { }
    }
}
`
);
console.log("Android: MainActivity, manifest и config обновлены");
