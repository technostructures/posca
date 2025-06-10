type media_query_list = {matches: bool}

external match_media : string -> media_query_list = "matchMedia"
[@@mel.scope "window"]

external media_query_listen : string -> (media_query_list -> unit) -> unit
  = "addEventListener"
[@@mel.send.pipe: media_query_list]

type color_theme = Dark | Light

let color_theme = ref Dark

type color_theme_preference = Force of color_theme | Automatic

let color_theme_preference = ref Automatic

type model = Empty

type msg =
  | GoTo of Router.route
  | SetColorTheme of string
  | SetLocale of string
  | SetDisplayName of string (* | SetAvatarUrl of string *)
[@@deriving accessors]

let get_browser_color_theme () =
  let light_preference = match_media "(prefers-color-scheme: light)" in
  if light_preference.matches then Light else Dark

let _ =
  let light_preference = match_media "(prefers-color-scheme: light)" in
  media_query_listen "change"
    (fun query_list ->
      if !color_theme_preference = Automatic then
        if query_list.matches then color_theme := Light else color_theme := Dark )
    light_preference

let init () =
  Dom.Storage.getItem "locale" Dom.Storage.localStorage
  |. Belt.Option.forEach Locale.set ;
  let () =
    match Dom.Storage.getItem "color_theme" Dom.Storage.localStorage with
    | Some "light" ->
        color_theme := Light ;
        color_theme_preference := Force Light
    | Some "dark" ->
        color_theme := Dark ;
        color_theme_preference := Force Dark
    | Some _ | None ->
        color_theme := get_browser_color_theme () ;
        color_theme_preference := Automatic
  in
  Empty

let update model = function
  | GoTo _ ->
      (model, Tea.Cmd.none)
  | SetColorTheme "light" ->
      Dom.Storage.setItem "color_theme" "light" Dom.Storage.localStorage ;
      color_theme := Light ;
      color_theme_preference := Force Light ;
      (model, Tea.Cmd.none)
  | SetColorTheme "dark" ->
      Dom.Storage.setItem "color_theme" "dark" Dom.Storage.localStorage ;
      color_theme := Dark ;
      color_theme_preference := Force Dark ;
      (model, Tea.Cmd.none)
  | SetColorTheme "automatic" ->
      Dom.Storage.removeItem "color_theme" Dom.Storage.localStorage ;
      color_theme := get_browser_color_theme () ;
      color_theme_preference := Automatic ;
      (model, Tea.Cmd.none)
  | SetColorTheme _ ->
      (model, Tea.Cmd.none)
  | SetLocale lc ->
      Locale.set lc ;
      Time_ago.update_locale lc ;
      Dom.Storage.setItem "locale" lc Dom.Storage.localStorage ;
      (model, Tea.Cmd.none)
  | SetDisplayName name ->
      Js.Console.log ("Setting display name to: " ^ name) ;
      Dom.Storage.setItem "displayName" name Dom.Storage.localStorage ;
      Matrix_client.client##setDisplayName name
      |> Js.Promise.then_ (fun _ ->
             Js.Console.log "Display name set successfully" ;
             Js.Promise.resolve () )
      |> Js.Promise.catch (fun e -> Js.Console.error e ; Js.Promise.resolve ())
      |> ignore ;
      (model, Tea.Cmd.none)
(* | SetAvatarUrl url ->
      Js.Console.log ("Setting avatar url to: " ^ url) ;
      Matrix_client.client##setAvatarUrl url
      |> Js.Promise.then_ (fun _ ->
             Js.Console.log "Avatar URL set successfully" ;
             Js.Promise.resolve () )
      |> Js.Promise.catch (fun e ->
             Js.Console.error e ;
             Js.Promise.resolve () )
      |> ignore ;
      (model, Tea.Cmd.none) *)

let view () =
  let display_name_value =
    Dom.Storage.getItem "displayName" Dom.Storage.localStorage
    |. Belt.Option.getWithDefault ""
  in
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let open Tea.Html.Events in
  let locale_options =
    let select_option (code, name) =
      option [value code; selected (code = !Locale.lc)] [text name]
    in
    div
      [class' "grid"]
      [ label [for' "locale-field"; class' "p-2"] [text "Interface language"]
      ; select
          [ class' "bg-dominant-light p-2 dark:bg-dominant-dark"
          ; id "locale-field"
          ; onChange setLocale ]
          ( Belt.Array.map (Js.Dict.entries Locale.available) select_option
          |> Belt.List.fromArray ) ]
  in
  let color_theme_options =
    let color_theme_label color_theme =
      match color_theme with
      | Force Dark ->
          T.header_dark_mode ()
      | Force Light ->
          T.header_light_mode ()
      | Automatic ->
          "Automatic"
    in
    let color_theme_name color_theme =
      match color_theme with
      | Force Dark ->
          "dark"
      | Force Light ->
          "light"
      | Automatic ->
          "automatic"
    in
    let radio_and_label color_theme =
      let radio_input color_theme =
        input'
          [ type' "radio"
          ; class' "mr-1"
          ; name "display"
          ; value @@ color_theme_name color_theme
          ; onChange setColorTheme
          ; checked (color_theme = !color_theme_preference) ]
          []
      in
      label
        [class' "px-2"]
        [radio_input color_theme; text @@ color_theme_label color_theme]
    in
    div
      [class' "grid"]
      [ label [for' "color-scheme-field"; class' "p-2"] [text "Color scheme"]
      ; div
          [class' "flex flex-row"]
          [ radio_and_label (Force Dark)
          ; radio_and_label (Force Light)
          ; radio_and_label Automatic ] ]
  in
  div ~unique:"settings"
    [class' "grid h-full place-content-center"]
    [ div
        [ class'
            "cut-corners-borders mx-auto border-contrast-light \
             bg-dominant-soft-light p-10 dark:bg-dominant-soft-dark \
             dark:cut-corners-borders-dark" ]
        [ h1
            [ class'
                "mb-5 text-center text-2xl font-bold text-contrast-light \
                 dark:text-contrast-dark" ]
            [text "Settings"]
        ; locale_options
        ; color_theme_options
        ; div
            [class' "grid"]
            [ label
                [for' "displayName-field"; class' "p-2"]
                [text "Display Name"]
            ; input'
                [ class' "bg-dominant-light p-2 dark:bg-dominant-dark"
                ; id "displayName-field"
                ; type' "text"
                ; value display_name_value
                ; onInput setDisplayName ]
                [] ] ] ]
