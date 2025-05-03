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
        ( "bg-[transparent] p-2 duration-300 hover:border-contrast-light/50 \
           hover:text-contrast-light/50 focus:border-contrast-light/50 \
           dark:hover:border-contrast-dark/50 dark:hover:text-contrast-dark/50 \
           dark:focus:border-contrast-dark/50 " ^ button_other_class ) ]
    [Icons.icon ~class':"h-5 w-5" icon; span [] [button_text]]

let rpill_link msg route icon label' =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  Router.link
    ~props:[Icons.aria_label label'; class' "button icon rpill"; title label']
    msg route
    [Icons.icon ~class':"h-5 w-5" icon; span [] [text label']]

let button_link ?msg ?route ?icon ?image ?(icon_only = false)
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
        [Icons.icon icon; link_text]
    | _, Some image ->
        [image; link_text]
    | _ ->
        [link_text]
  in
  a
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
    ; span [class' "py-1 pl-2 pr-5"] [text (string_of_int amount)] ]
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

module ClickDropdown = struct
  (* type dom_rect = *)
  (*   < height: int *)
  (*   ; width: int *)
  (*   ; top: int *)
  (*   ; right: int *)
  (*   ; bottom: int *)
  (*   ; left: int > *)
  (*   Js.t *)
  (**)
  (* let get_rect _elem = [%raw {|_elem.getBoundingClientRect()|}] *)
  (**)
  (* let position dropdown btn = *)
  (*   let btn_rect : dom_rect = get_rect btn in *)
  (*   let dropdown_rect : dom_rect = get_rect dropdown in *)
  (*   let ideal_left_pos = btn_rect##right + 10 in *)
  (*   let ideal_top_pos = btn_rect##top - 10 in *)
  (*   let () = *)
  (*     if *)
  (*       ideal_left_pos + [%raw {|dropdown.offsetWidth|}] *)
  (*       < [%raw {|document.documentElement.clientWidth|}] *)
  (*     then *)
  (*       let _ = *)
  (*         Web.Node.setStyleProperty dropdown "left" *)
  (*           (Js.Null.return @@ string_of_int ideal_left_pos ^ "px") *)
  (*       in *)
  (*       Web.Node.setStyleProperty dropdown "right" (Js.Null.return "unset") *)
  (*     else *)
  (*       let _ = *)
  (*         Web.Node.setStyleProperty dropdown "right" (Js.Null.return "0") *)
  (*       in *)
  (*       Web.Node.setStyleProperty dropdown "left" (Js.Null.return "unset") *)
  (*   in *)
  (*   let () = *)
  (*     if *)
  (*       ideal_top_pos + dropdown_rect##height *)
  (*       < [%raw {|document.documentElement.clientHeight|}] *)
  (*     then *)
  (*       let _ = *)
  (*         Web.Node.setStyleProperty dropdown "top" *)
  (*           (Js.Null.return @@ string_of_int ideal_top_pos ^ "px") *)
  (*       in *)
  (*       Web.Node.setStyleProperty dropdown "bottom" (Js.Null.return "unset") *)
  (*     else *)
  (*       let _ = *)
  (*         Web.Node.setStyleProperty dropdown "bottom" (Js.Null.return "0") *)
  (*       in *)
  (*       Web.Node.setStyleProperty dropdown "top" (Js.Null.return "unset") *)
  (*   in *)
  (*   () *)

  let currently_open : Dom.element option ref = ref None

  let show element =
    Webapi.Dom.Element.classList element |> Webapi.Dom.DomTokenList.add "block!"

  let hide element =
    Webapi.Dom.Element.classList element
    |> Webapi.Dom.DomTokenList.remove "block!"

  let open_dropdown dropdown =
    Webapi.Dom.Element.asNode dropdown
    |> Webapi.Dom.Node.lastChild |> Belt.Option.getUnsafe
    |> Webapi.Dom.Element.ofNode |> Belt.Option.getUnsafe |> show

  let close_dropdown dropdown =
    Webapi.Dom.Element.asNode dropdown
    |> Webapi.Dom.Node.lastChild |> Belt.Option.getUnsafe
    |> Webapi.Dom.Element.ofNode |> Belt.Option.getUnsafe |> hide

  let toggle_clicked_dropdown clicked_dropdown =
    match !currently_open with
    | None ->
        open_dropdown clicked_dropdown ;
        currently_open := Some clicked_dropdown
    | Some opened_dropdown ->
        close_dropdown opened_dropdown ;
        currently_open := None

  let close_opened_dropdown () =
    match !currently_open with
    | None ->
        ()
    | Some opened_dropdown ->
        close_dropdown opened_dropdown ;
        currently_open := None

  let handle_click : Dom.event -> unit =
   fun [@bs] event ->
    let clicked_dropdown =
      Webapi.Dom.Event.target event
      |> Webapi.Dom.EventTarget.unsafeAsElement
      |> Webapi.Dom.Element.closest ".click-dropdown"
    in
    match clicked_dropdown with
    | None ->
        close_opened_dropdown ()
    | Some dropdown ->
        toggle_clicked_dropdown dropdown

  let _ =
    Webapi.Dom.document |> Webapi.Dom.Document.asEventTarget
    |> Webapi.Dom.EventTarget.addEventListener "click" handle_click

  let element ?button_text ?button_icon classes ~button_label ~items =
    let open Tea.Html in
    let open Tea.Html.Attributes in
    let item_view item =
      li
        [ class'
            "block cursor-pointer font-normal hover:bg-dominant-light \
             dark:hover:bg-dominant-dark dark:active:bg-deco-blue" ]
        [item]
    in
    let button_classes =
      match button_text with None -> "h-8 w-8 rounded-full" | Some _ -> ""
    in
    div
      [class' (classes ^ " click-dropdown relative")]
      (* ; Tea.Html2.Attributes.tabindex 0 ] *)
      [ button
          [ class'
              ( "click-dropdown__button button_round cursor-pointer flex \
                 items-center justify-center self-center bg-[transparent] p-1 \
                 text-center hover:border-contrast-light/50 \
                 hover:text-contrast-light/50 focus:border-contrast-light/50 \
                 dark:hover:border-contrast-dark/50 \
                 dark:hover:text-contrast-dark/50 \
                 dark:focus:border-contrast-dark/50 " ^ button_classes )
          ; Icons.aria_label button_label
          ; title button_label
            (* ; Tea.Html.onCB "click" "" (fun event -> *)
            (*   event##stopPropagation () |> ignore; *)
            (*   event##preventDefault () |> ignore; *)
            (*   None *)
            (*   ) *) ]
          [ ( match button_icon with
            | Some icon ->
                Icons.icon icon
            | None ->
                noNode )
          ; (match button_text with Some t -> text t | None -> noNode) ]
      ; ul
          [ class'
              "click-dropdown__menu absolute right-2 top-0 z-50 mr-6 hidden \
               w-auto overflow-hidden rounded-xl border-2 \
               bg-dominant-soft-light dark:bg-dominant-soft-dark" ]
          (Belt.List.map items item_view) ]
end
