// override.js.TORcustom
// PURPOSE: Disables Mozilla cloud/telemetry features that Tor might leave
// partially enabled, without altering Tor's core fingerprint or network routing.
// NOTE: Do not add RFP, WebRTC, WebGL, or FPI prefs here. Tor handles them.

/*** 1. Kill Telemetry and Experiments (Fixed syntax) ***/
user_pref("toolkit.telemetry.enabled", false);
user_pref("toolkit.telemetry.unified", false);
user_pref("toolkit.telemetry.server", "data:,"); // Sinkhole
user_pref("datareporting.healthreport.uploadEnabled", false);
user_pref("app.shield.optoutstudies.enabled", false);
user_pref("app.normandy.enabled", false);
user_pref("app.normandy.api_url", "");

/*** 2. Kill Pocket and Mozilla Cloud Services ***/
user_pref("extensions.pocket.enabled", false);
user_pref("extensions.pocket.api", "");
user_pref("extensions.pocket.site", "");

/*** 3. Disable SafeBrowsing (Tor does this by default, but explicit is safe) ***/
user_pref("browser.safebrowsing.malware.enabled", false);
user_pref("browser.safebrowsing.phishing.enabled", false);
user_pref("browser.safebrowsing.downloads.enabled", false);
user_pref("browser.safebrowsing.provider.mozilla.updateURL", "");

/*** 4. Disable Geolocation and Media Navigator (Redundant but harmless) ***/
user_pref("geo.enabled", false);
user_pref("media.navigator.enabled", false);

/*** 5. UI/Behavior (Prevents network calls on new tab) ***/
user_pref("browser.newtabpage.activity-stream.feeds.section.topstories", false);
user_pref("browser.newtabpage.activity-stream.feeds.snippets", false);
user_pref("browser.newtabpage.activity-stream.feeds.telemetry", false);
user_pref("browser.newtabpage.activity-stream.telemetry", false);
