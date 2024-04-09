type color_theme = Dark | Light

type model = {color_theme: color_theme; locale: string ref}

type msg =
  | GoTo of Router.route
  | ChangeColorTheme of string
  | ChangeLocale of string
[@@deriving accessors]

let init () = {color_theme= Dark; locale= Locale.init}

let update model = function
  | GoTo _ ->
      (model, Tea.Cmd.none)
  | ChangeColorTheme "light" ->
      ({model with color_theme= Light}, Tea.Cmd.none)
  | ChangeColorTheme "dark" ->
      ({model with color_theme= Dark}, Tea.Cmd.none)
  | ChangeColorTheme _ ->
      (model, Tea.Cmd.none)
  | ChangeLocale lc ->
      model.locale := lc ;
      Time_ago.update_locale lc ;
      (model, Tea.Cmd.none)

let view model =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let open Tea.Html.Events in
  let locale_options =
    let select_option locale =
      option [value locale; selected (locale = !(model.locale))] [text locale]
    in
    div
      [class' ""]
      [select [onChange changeLocale] [select_option "en"; select_option "fr"]]
  in
  let color_theme_options =
    let color_theme_label color_theme =
      match color_theme with
      | Dark ->
          T.header_dark_mode ()
      | Light ->
          T.header_light_mode ()
    in
    let color_theme_name color_theme =
      match color_theme with Dark -> "dark" | Light -> "light"
    in
    let radio_and_label color_theme =
      let radio_input color_theme =
        input'
          [ type' "radio"
          ; class' "mr-2"
          ; name "display"
          ; value @@ color_theme_name color_theme
          ; onChange changeColorTheme
          ; checked (color_theme = model.color_theme) ]
          []
      in
      label
        [class' "m-5"]
        [radio_input color_theme; text @@ color_theme_label color_theme]
    in
    div [class' ""] [radio_and_label Dark; radio_and_label Light]
  in
  let setting name options =
    div [class' ""] [div [class' ""] [text name]; div [class' ""] [options]]
  in
  div
    [class' ""]
    [ setting "Interface language" locale_options
    ; setting "Color theme" color_theme_options ]
