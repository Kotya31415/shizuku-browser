// Shizuku default prefs (user.js)
// Lightness here is only defaults; the PSI machinery (patches/) is
// what makes behaviour pressure-aware.

// Enable userChrome.css (Liquid Glass theme)
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);

// Tab unloading: allow it, but let PSI decide *when* (patch), so keep
// the built-in low-memory auto-unload conservative.
user_pref("browser.tabs.unloadOnLowMemory", true);
user_pref("browser.low_commit_space_threshold_percent", 5);

// Fewer content processes = less per-process overhead; 4 is a
// reasonable floor for site isolation on low-RAM machines.
user_pref("dom.ipc.processCount", 4);
user_pref("dom.ipc.processCount.webIsolated", 4);

// Discard decoded images in background tabs sooner.
user_pref("image.mem.surfacecache.min_expiration_ms", 30000);

// No telemetry / studies in a lightness-focused fork.
user_pref("datareporting.healthreport.uploadEnabled", false);
user_pref("toolkit.telemetry.enabled", false);
user_pref("app.shield.optoutstudies.enabled", false);
user_pref("browser.discovery.enabled", false);

// Pocket / sponsored content off.
user_pref("extensions.pocket.enabled", false);
user_pref("browser.newtabpage.activity-stream.showSponsored", false);
user_pref("browser.newtabpage.activity-stream.showSponsoredTopSites", false);
