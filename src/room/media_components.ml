let image_to_html ?(width = Some 400) ?(height = Some 400)
    ?(resize_method = Some "scale") ?(allow_direct_links = true) ?(classes = "")
    (image_content : Matrix_event.image_content) =
  let base_url = Matrix.Client.client##getHomeserverUrl () in
  let uri =
    Matrix_sdk.Client.get_http_uri_for_mxc base_url ~mxc:image_content.url
      ~width:(Js.Undefined.fromOption width)
      ~height:(Js.Undefined.fromOption height)
      ~resize_method:(Js.Undefined.fromOption resize_method)
      ~allow_direct_links ()
  in
  let open Tea.Html in
  let open Tea.Html.Attributes in
  img [class' classes; src uri; title image_content.body] []

let video_to_html ?(allow_direct_links = true) ?(classes = "")
    ?(autoplay_enabled = false) ?(controls_enabled = true) ?(fit = "scale-down")
    ?(play_on_hover = false) ?(muted = false) ?(on_click = `PlayPause)
    ?(media_classes = "") (video_content : Matrix_event.video_content) =
  let base_url = Matrix.Client.client##getHomeserverUrl () in
  let video_uri =
    Matrix_sdk.Client.get_http_uri_for_mxc base_url ~mxc:video_content.url
      ~allow_direct_links ()
  in
  let thumbnail_uri =
    Matrix_sdk.Client.get_http_uri_for_mxc base_url
      ~mxc:video_content.info.thumbnail_url ~allow_direct_links ()
  in
  let click_prop =
    match on_click with
    | `PlayPause ->
        Tea.Html.Events.onCB "click" ~key:video_content.body (fun _ev ->
            let () =
              [%raw
                {|_ev.target.paused ? _ev.target.play() : _ev.target.pause()|}]
            in
            None )
  in
  (* let open Tea.Html in *)
  let open Tea.Html.Attributes in
  (* Js.log ("video_uri " ^ video_uri) ; *)
  let controls_view () =
    Vdom.fullnode "" "media-control-bar" "" ""
      [class' ""]
      [ Vdom.fullnode "" "media-play-button" "" ""
          [class' "px-2 hover:[--media-button-icon-transform:scale(1.1)]"]
          []
      ; Vdom.fullnode "" "media-mute-button" "" ""
          [class' "px-2 hover:[--media-button-icon-transform:scale(1.1)]"]
          []
      ; Vdom.fullnode "" "media-volume-range" "" ""
          [class' "hover:[--media-range-thumb-transform:scale(1.2)]"]
          []
      ; Vdom.fullnode "" "media-time-range" "" ""
          [class' "hover:[--media-range-thumb-transform:scale(1.2)]"]
          []
      ; Vdom.fullnode "" "media-time-display" "" "" [class' "px-2"] []
      ; Vdom.fullnode "" "media-pip-button" "" ""
          [class' "px-2 hover:[--media-button-icon-transform:scale(1.1)]"]
          []
      ; Vdom.fullnode "" "media-fullscreen-button" "" ""
          [class' "px-2 hover:[--media-button-icon-transform:scale(1.1)]"]
          [] ]
  in
  Vdom.fullnode "" "media-controller" "" ""
    [ class'
        ( "[--media-control-background:--alpha(var(--color-neutral-dark)/70%)] \
           [--media-control-hover-background:--alpha(var(--color-neutral-dark)/70%)] "
        ^ classes )
      (* ; style "--media-background-color" "var(--color-dominant-dark)" *)
    ; Vdom.attribute "" "gesturesdisabled" "true"
    ; Vdom.attribute "" "lang" !Locale.get ]
    [ Vdom.fullnode "" "matrix-video" "" ""
        [ class' media_classes
        ; controls false
        ; style "--media-object-fit" fit
        ; autoplay autoplay_enabled
        ; Vdom.attribute "" "muted" (if muted then "true" else "false")
        ; loop true
        ; poster thumbnail_uri
        ; src video_uri
        ; title video_content.body
        ; Vdom.attribute "" "slot" "media"
        ; click_prop
        ; ( if play_on_hover then
              Tea.Html.Events.onCB "mouseenter" ~key:video_content.body
                (fun _ev ->
                  let () = [%raw {|_ev.target.play()|}] in
                  None )
            else noProp )
        ; ( if play_on_hover then
              Tea.Html.Events.onCB "mouseleave" ~key:video_content.body
                (fun _ev ->
                  let () = [%raw {|_ev.target.pause()|}] in
                  None )
            else noProp ) ]
        []
    ; (if controls_enabled then controls_view () else Tea.Html.noNode) ]

let audio_to_html ?(allow_direct_links = true) ?(classes = "")
    ?(autoplay_enabled = false) ?(controls_enabled = true) ?(muted = false)
    (audio_content : Matrix_event.audio_content) =
  let base_url = Matrix.Client.client##getHomeserverUrl () in
  let audio_uri =
    Matrix_sdk.Client.get_http_uri_for_mxc base_url ~mxc:audio_content.url
      ~allow_direct_links ()
  in
  (* let open Tea.Html in *)
  let open Tea.Html.Attributes in
  (* Js.log ("audio_uri " ^ audio_uri) ; *)
  let controls_view () =
    Vdom.fullnode "" "media-control-bar" "" ""
      [class' "w-full"]
      [ Vdom.fullnode "" "media-play-button" "" ""
          [class' "px-2 hover:[--media-button-icon-transform:scale(1.1)]"]
          []
      ; Vdom.fullnode "" "media-time-display" "" ""
          [class' "px-2"; Vdom.attribute "" "showduration" "true"]
          []
      ; Vdom.fullnode "" "media-mute-button" "" ""
          [class' "px-2 hover:[--media-button-icon-transform:scale(1.1)]"]
          []
      ; Vdom.fullnode "" "media-volume-range" "" ""
          [class' "hover:[--media-range-thumb-transform:scale(1.2)]"]
          []
      ; Vdom.fullnode "" "media-time-range" "" ""
          [class' "hover:[--media-range-thumb-transform:scale(1.2)]"]
          []
      ; Vdom.fullnode "" "media-playback-rate-button" "" ""
          [class' "px-2 hover:[--media-button-icon-transform:scale(1.1)]"]
          [] ]
  in
  Vdom.fullnode "" "media-controller" "" ""
    [ class' classes
      (* ; style "--media-background-color" "var(--color-dominant-dark)" *)
    ; Vdom.attribute "" "gesturesdisabled" "true"
    ; Vdom.attribute "" "audio" "true"
    ; Vdom.attribute "" "lang" !Locale.get ]
    [ Vdom.fullnode "" "matrix-audio" "" ""
        [ class' ""
        ; controls false
        ; autoplay autoplay_enabled
        ; Vdom.attribute "" "muted" (if muted then "true" else "false")
        ; loop false
        ; src audio_uri
        ; title audio_content.body
        ; Vdom.attribute "" "slot" "media" ]
        []
    ; (if controls_enabled then controls_view () else Tea.Html.noNode) ]

external import_media_chrome : unit = "media-chrome" [@@mel.module]

external import_media_chrome_matrix_video : unit
  = "../lib/media_chrome_matrix_video.js"
[@@mel.module]

external import_media_chrome_matrix_audio : unit
  = "../lib/media_chrome_matrix_audio.js"
[@@mel.module]

external import_media_chrome_lang_fr : unit = "media-chrome/lang/fr.js"
[@@mel.module]

let () =
  import_media_chrome ;
  import_media_chrome_matrix_video ;
  import_media_chrome_matrix_audio ;
  import_media_chrome_lang_fr
