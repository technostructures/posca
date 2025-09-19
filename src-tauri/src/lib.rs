use tauri::{AppHandle, Manager, Url, WebviewUrl, WebviewWindowBuilder};
use tauri_plugin_deep_link::DeepLinkExt;
use tauri_plugin_opener::OpenerExt;

#[cfg_attr(mobile, tauri::mobile_entry_point)]
pub fn run() {
    tauri::Builder::default()
        .plugin(tauri_plugin_opener::init())
        .plugin(tauri_plugin_deep_link::init())
        .setup(|app| {
            if cfg!(debug_assertions) {
                app.handle().plugin(
                    tauri_plugin_log::Builder::default()
                        .level(log::LevelFilter::Info)
                        .build(),
                )?;
            }

            // we need to open external links with the default browser
            // if we don't intercept `on_navigation`, even links with `target=_blank` open in the
            // webview

            let app_handle = app.handle().clone();
            // I'm not sure it really wasn't working with the name `main`
            WebviewWindowBuilder::new(&app_handle.clone(), "core", WebviewUrl::App("/".into()))
                // WebviewWindowBuilder::new(app, "main", WebviewUrl::App("/".into()))
                .on_navigation(move |url| {
                    // println!("on_navigation url: {:?}", url.to_string()); when internal url
                    // 09-18 17:01:14.463  3891  3959 I RustStdoutStderr: on_navigation url: Url { scheme: "http", cannot_be_a_base: false, username: "", password: None, host: Some(Domain("tauri.localhost")), port: None, path: "/", query: None, fragment: None }
                    // println!("on_navigation url: {:?}", url.to_string()); when external url
                    // 09-18 17:02:57.675  3891  3959 I RustStdoutStderr: on_navigation url: Url { scheme: "https", cannot_be_a_base: false, username: "", password: None, host: Some(Domain("technostructures.org")), port: None, path: "/", query: None, fragment: None }

                    // let url_str = url.as_str();
                    let url2 = url.clone();
                    println!("on_navigation url: {:?}", url);
                    println!("on_navigation url: {:?}", url.to_string());
                    let uses_https = url.scheme() == "https";
                    // this is a wrong idea to get the internal domain (to know if it's an external
                    // url or not). fausse piste
                    // let manager_url = app_handle.get_url(uses_https).make_relative(url).is_some();
                    // println!("manager url: {:?}", url.to_string());

                    // this env var is not defined (even at compile time with `env!`). fausse piste
                    // let host = std::env::var("TAURI_DEV_HOST").expect("no env var host");
                    // println!("host: {host}");

                    // this does not seem to work but I'm not sure because it wasn't clear if I had
                    // the logs
                    // let base_url = app_handle
                    //     .get_webview_window("main")
                    //     .expect("no main window")
                    //     .url()
                    //     .expect("Couldn't get the URL");
                    // println!("on_navigation url: {:?}", base_url);

                    // something like that could work if we had a good `base_url`
                    // if *url == base_url {

                    // if while debugging we only return `false`, then the program crashes on load
                    // (probably because needs to return `true` at least for the first url to
                    // load?). so it's better to always return `true`
                    if false {
                        app_handle.opener().open_url(url2.to_string(), None::<&str>);
                        println!("on_navigation url intercepted and opened");
                        false
                    } else {
                        println!("on_navigation url we allow navigating");
                        true
                    }
                })
                .build()?;

            handle_deep_links(app.handle());

            Ok(())
        })
        .run(tauri::generate_context!())
        .expect("error while running tauri application");
}

// ideally this would redirect org.technostructures.imago:/?foo=bar to
// http://{internal_host}/?foo=bar
// it's used as a redirect_uri for the OIDC server (MSC2966)
// so Posca will continue the OIDC login flow
// the function is called now but only when an external app opens Posca from
// this scheme, so hopefully if we open the OIDC server from the browser (`on_navigation` stuff
// below) then it will be OK
// it does not seem to be called if the OIDC server redirects to it while it is loaded in the webview
fn handle_deep_links(app: &AppHandle) {
    let app2 = app.clone();
    app.deep_link().on_open_url(move |event| {
        let urls = event.urls();
        dbg!("Received deep link: {:?}", &urls);
        let url = &urls[0];
        if let Some(fragment) = url.fragment() {
            let webview = app2.get_webview_window("main").expect("no main window");
            redirect_webview(webview, url, fragment);
        }
    });
}

fn redirect_webview(webview: tauri::WebviewWindow, url: &Url, fragment: &str) {
    let mut base_url = webview.url().expect("Couldn't get the URL");
    base_url.set_path(url.path());
    base_url.set_fragment(Some(fragment));

    dbg!("Redirecting webview to: {}", &base_url);
    webview
        .navigate(base_url)
        .expect("Couldn't navigate to the new URL");
}
