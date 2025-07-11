let rpill_button ?key ?(icon_only = false) msg icon label' =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let open Tea.Html.Events in
  let button_text = if icon_only then noNode else text label' in
  let button_other_class = if icon_only then "rounded-full" else "" in
  button ?key
    [ onClick msg
    ; Icons.aria_label label'
    ; title label'
    ; class'
        ( "bg-transparent p-2 duration-300 hover:border-contrast-light/50 \
           hover:text-contrast-light/50 focus:border-contrast-light/50 \
           dark:hover:border-contrast-dark/50 dark:hover:text-contrast-dark/50 \
           dark:focus:border-contrast-dark/50 " ^ button_other_class ) ]
    [Icons.icon ~class':"h-5 w-5" icon; span [] [button_text]]

let button_link ?unique ?msg ?route ?icon ?image ?(icon_only = false)
    ?(mobile_icon_only = false) ?(classes = "") label' =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let open Tea.Html.Events in
  let additional_link_props =
    match (msg, route) with
    | None, None ->
        [href "#"]
    | Some msg, _ ->
        [onClick msg]
    | _, Some (route_msg, route) ->
        Router.link_props route_msg route
  in
  let link_text =
    span
      [ classList
          [ ("hidden", icon_only)
          ; ("ml-2.5", Belt.Option.isSome icon)
          ; ("hidden md:inline", mobile_icon_only && not icon_only) ] ]
      [text label']
  in
  let link_inner =
    match (icon, image) with
    | Some icon, _ ->
        [ Icons.icon ~class':"stroke-contrast-light dark:stroke-contrast-dark"
            icon
        ; link_text ]
    | _, Some image ->
        [image; link_text]
    | _ ->
        [link_text]
  in
  a ?unique
    (Belt.List.concat
       [ Icons.aria_label label'
       ; class'
           ( classes
           ^ " align-center hover:bg-contrast-light/50/25 \
              dark:hover:bg-contrast-dark/50/25 flex h-full cursor-pointer \
              flex-row items-center px-5 py-2.5" )
       ; title label' ]
       additional_link_props )
    link_inner

let message_pill ?(invert_colors = false) identifier icon amount is_on
    maybe_link =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let bg_class =
    if invert_colors then
      "bg-linear-to-r from-dominant-light to-dominant-soft-light \
       dark:from-dominant-dark dark:to-dominant-soft-dark"
    else
      "bg-linear-to-r from-dominant-light/20 to-dominant-soft-light \
       dark:from-dominant-dark dark:to-dominant-dark/50 "
  in
  let border_class =
    if invert_colors then
      "border-contrast-light dark:border-2 dark:border-dominant-dark"
    else "border-contrast-light dark:border-dominant-dark"
  in
  let content =
    [ Icons.icon
        ~class':
          ( "l-0 w8 h-8 w-8 rounded-full border-2 bg-dominant-soft-light p-1 \
             dark:bg-dominant-soft-dark " ^ border_class )
        icon
    ; span [class' "py-1 pr-5 pl-2"] [text (string_of_int amount)] ]
  in
  let additional_classes =
    if is_on then
      "border-y-2 border-r-2 border-contrast-light shadow-md dark:border-l-2 \
       dark:border-contrast-dark"
    else ""
  in
  match maybe_link with
  | Some msg ->
      a ~unique:identifier
        [ class' @@ "my-1 flex h-fit w-fit cursor-pointer rounded-3xl "
          ^ bg_class ^ " " ^ additional_classes
        ; Tea.Html.Events.onClick msg ]
        content
  | None ->
      div
        [ class' @@ "my-1 flex h-fit w-fit cursor-pointer rounded-3xl "
          ^ bg_class ^ " " ^ additional_classes ]
        content

let first_codepoint s =
  match Js.String.codePointAt ~index:0 s with
  | Some n ->
      Js.String.fromCodePoint n
  | None ->
      "#"

type avatar_size = Small | Medium | Large | ExtraLarge

let default_avatar ?(rotate_text = false) ~url ~avatar_size classes avatar_name
    =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let avatar_size, letter_size =
    match avatar_size with
    | Small ->
        (" h-6 w-6 ", " text-sm ")
    | Medium when not rotate_text ->
        (" h-8 w-8 ", " text-lg ")
    | Medium ->
        (" h-6 w-6 ", " text-base ")
    | Large ->
        (" h-10 w-10 ", " text-lg ")
    | ExtraLarge ->
        ("h-10 w-10", "text-2xl")
  in
  let avatar_letter = first_codepoint avatar_name in
  match url with
  | Some url ->
      img
        [ class'
            ( classes ^ " object-cover \n               rounded-full "
            ^ avatar_size )
        ; src url ]
        []
  | None ->
      div
        [ class'
            ( classes
            ^ " rounded-full bg-dominant-soft-light dark:bg-dominant-soft-dark "
            ^ avatar_size ) ]
        [ div
            [ class'
                ( "flex items-center font-bold select-none rounded-full \
                   rounded-full uppercase justify-center h-full w-full \
                   aspect-square " ^ letter_size
                ^ if rotate_text then "-rotate-45" else "" ) ]
            [text avatar_letter] ]

module ClickDropdown = Click_dropdown
