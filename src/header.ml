type color_theme = Dark | Light

type model = {current_color_theme: color_theme; current_locale: string ref}

let init () = {current_color_theme= Dark; current_locale= Locale.init}

type msg =
  | GoTo of Router.route
  | ChangeColorTheme of color_theme
  | ChangeLocale of string
  | ToggleMenu
[@@bs.deriving {accessors}]

let update model = function
  | ChangeColorTheme Light ->
      ({model with current_color_theme= Light}, Tea.Cmd.none)
  | ChangeColorTheme Dark ->
      ({model with current_color_theme= Dark}, Tea.Cmd.none)
  | ChangeLocale lc ->
      model.current_locale := lc ;
      (model, Tea.Cmd.none)
  | GoTo _route ->
      (model, Tea.Cmd.none)
  | ToggleMenu ->
      (* should not happen *)
      (model, Tea.Cmd.none)

let header_button_link ?msg ?route ?icon ?(icon_only = false) ?(classes = "")
    label' =
  let open Tea.Html in
  let additional_link_props =
    match (msg, route) with
    | None, None ->
        [href "#"]
    | Some msg, _ ->
        [href "#"; onClick msg]
    | _, Some (route_msg, route) ->
        Router.link_props route_msg route
  in
  let link_text =
    span
      [classList [("hidden", icon_only); ("ml-2.5", Belt.Option.isSome icon)]]
      [text label']
  in
  let link_inner =
    match icon with
    | None ->
        [link_text]
    | Some icon ->
        [Icons.icon ~class':"h-10 w-10" icon; link_text]
  in
  a
    (Belt.List.concat
       [ Icons.aria_label label'
       ; class'
           ( classes
           ^ " flex flex-row align-center h-full items-center px-5 py-2.5 \
              hover:bg-contrast-dark/50/25" )
       ; title label' ]
       additional_link_props )
    link_inner

let header_button ?msg ?route ?icon ?(icon_only = false) ?(classes = "") label'
    =
  let open Tea.Html in
  li
    [class' "clear-both m-0"]
    [header_button_link ?msg ?route ?icon ~icon_only ~classes label']

let dropdown outer_button inside_buttons =
  let open Tea.Html in
  li
    [class' "m-0 flex flex-col justify-center relative group"]
    [ outer_button
    ; ul
        [ class'
            "dropdown invisible opacity-0 absolute top-14 mt-[-1px] left-0 \
             hidden border-contrast-dark border-t-0 hover:visible \
             hover:opacity-100 hover:block group-hover:visible \
             group-hover:opacity-100 group-hover:block \
             group-focus-within:visible group-focus-within:opacity-100 \
             group-focus-within:block bg-dominant-soft-dark \
             text-cardboard-gray" ]
        inside_buttons ]

let view model =
  let open Tea.Html in
  let logo =
    li
      [class' "m-0 flex flex-col justify-center relative grow"]
      [ Router.link goTo Index
          ~props:[class' "p-0 flex flex-row"]
          [h1 [class' "text-5xl ml-5 m-0 font-bold"] [text "Posca"]] ]
  in
  let change_theme_button =
    let msg =
      match model.current_color_theme with
      | Dark ->
          ChangeColorTheme Light
      | Light ->
          ChangeColorTheme Dark
    in
    let label =
      match model.current_color_theme with
      | Dark ->
          T.header_light_mode ()
      | Light ->
          T.header_dark_mode ()
    in
    header_button ~msg ~icon:"moon" label
  in
  (* let signup_button = *)
  (*   li [] [ Components.rpill_button (GoTo Signup) "sign-in" "Register" ] *)
  (* in *)
  let logout_button =
    header_button ~msg:(GoTo Logout) ~icon:"sign-out" (T.header_logout ())
  in
  let login_button =
    header_button ~route:(goTo, Login) ~icon:"sign-in" (T.header_login ())
  in
  let profile_button =
    header_button ~route:(goTo, Index) ~icon:"user" (T.header_profile ())
  in
  let settings_button =
    header_button ~route:(goTo, Index) ~icon:"settings" (T.header_settings ())
  in
  let hamburger_button =
    header_button ~icon_only:true ~msg:ToggleMenu ~icon:"main-menu"
      (T.header_toggle_menu ())
  in
  let locale_dropdown_button = header_button_link !(model.current_locale) in
  let locale_button locale = header_button ~msg:(ChangeLocale locale) locale in
  let profile_dropdown_button =
    let button_text =
      match Matrix.current_user_name Matrix.client with
      | Some name ->
          name
      | None ->
          T.header_profile ()
    in
    header_button_link ~icon:"user" ~classes:"font-bold" button_text
  in
  let settings_dropdown_button =
    header_button_link ~icon:"options" (T.header_settings ())
  in
  let items_list =
    if Auth.is_logged_in () && not (Auth.is_guest ()) then
      [ hamburger_button
      ; logo
      ; dropdown locale_dropdown_button [locale_button "en"; locale_button "fr"]
      ; dropdown profile_dropdown_button [profile_button; logout_button]
      ; dropdown settings_dropdown_button [settings_button; change_theme_button]
      ]
    else
      [ hamburger_button
      ; logo
      ; dropdown locale_dropdown_button [locale_button "en"; locale_button "fr"]
      ; login_button (* ; signup_button *)
      ; change_theme_button ]
  in
  header
    [ class'
        "border-b-8 border-contrast-dark h-24 items-center text-lg shrink-0 \
         bg-cardboard-gray text-dominant-dark dark:bg-dominant-dark \
         dark:text-cardboard-gray" ]
    [ nav
        [class' "h-full"]
        [ul [class' "flex flex-row h-full items-stretch m-0 p-0"] items_list] ]
