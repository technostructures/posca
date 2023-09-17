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

let header_button ?msg ?route ?icon ?(icon_only = false) ?(classes = "") label'
    =
  let open Tea.Html in
  li
    [class' "clear-both m-0"]
    [Components.button_link ?msg ?route ?icon ~icon_only ~classes label']

let dropdown outer_button inside_buttons =
  let open Tea.Html in
  li
    [class' "group relative m-0 flex flex-col justify-center"]
    [ outer_button
    ; ul
        [ class'
            "dropdown invisible absolute left-0 top-14 mt-[-1px] hidden \
             border-t-0 border-contrast-dark bg-dominant-soft-dark \
             text-cardboard-gray opacity-0 hover:visible hover:block \
             hover:opacity-100 group-focus-within:visible \
             group-focus-within:block group-focus-within:opacity-100 \
             group-hover:visible group-hover:block group-hover:opacity-100" ]
        inside_buttons ]

let view model =
  let open Tea.Html in
  let logo =
    li
      [class' "relative m-0 flex grow flex-col justify-center"]
      [ Router.link goTo Index
          ~props:[class' "flex flex-row p-0"]
          [ img
              [ class' "m-0 mt-1 h-10"
              ; src "/logo_posca.svg"
              ; Tea.Html2.Attributes.alt "Posca" ]
              [] ] ]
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
  let hamburger_button =
    header_button ~icon_only:true ~msg:ToggleMenu ~icon:"main-menu"
      (T.header_toggle_menu ())
  in
  let locale_dropdown_button = Components.button_link !(model.current_locale) in
  let locale_button locale = header_button ~msg:(ChangeLocale locale) locale in
  let profile_dropdown_button =
    let button_text =
      match Matrix.current_user_name Matrix.client with
      | Some name ->
          name
      | None ->
          T.header_profile ()
    in
    Components.button_link ~icon:"user" ~classes:"font-bold" button_text
  in
  let settings_dropdown_button =
    Components.button_link ~icon:"options" (T.header_settings ())
  in
  let settings_button =
    header_button ~route:(goTo, Settings) ~icon:"settings"
      (T.header_settings ())
  in
  let items_list =
    if Auth.is_logged_in () && not (Auth.is_guest ()) then
      [ hamburger_button
      ; logo
        (* ; dropdown locale_dropdown_button [locale_button "en"; locale_button "fr"] *)
      ; dropdown profile_dropdown_button [profile_button; logout_button]
        (* ; dropdown settings_dropdown_button [settings_button; change_theme_button] *)
      ; settings_button ]
    else
      [ hamburger_button
      ; logo
        (* ; dropdown locale_dropdown_button [locale_button "en"; locale_button "fr"] *)
      ; login_button
        (* ; signup_button *)
        (* ; change_theme_button *)
      ; settings_button ]
  in
  header
    [ class'
        "h-16 shrink-0 items-center border-b-4 border-contrast-dark \
         bg-cardboard-gray text-lg text-dominant-dark dark:bg-dominant-dark \
         dark:text-cardboard-gray" ]
    [ nav
        [class' "h-full"]
        [ul [class' "m-0 flex h-full flex-row items-stretch p-0"] items_list] ]
