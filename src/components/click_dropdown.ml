type middleware

type floating_options = {strategy: string; middleware: middleware array}

type position = {x: int; y: int}

external compute_position :
  Dom.element -> Dom.element -> floating_options -> position Js.Promise.t
  = "computePosition"
[@@mel.module "@floating-ui/dom"]

type middleware_options = {padding: int}

external shift : middleware_options -> middleware = "shift"
[@@mel.module "@floating-ui/dom"]

external flip : unit -> middleware = "flip" [@@mel.module "@floating-ui/dom"]

let first_child element =
  Webapi.Dom.Element.asNode element
  |> Webapi.Dom.Node.firstChild
  |. Belt.Option.flatMap Webapi.Dom.Element.ofNode

let dropdown_button dropdown = first_child dropdown |> Belt.Option.getUnsafe

let last_child element =
  Webapi.Dom.Element.asNode element
  |> Webapi.Dom.Node.lastChild
  |. Belt.Option.flatMap Webapi.Dom.Element.ofNode

let dropdown_items_list dropdown = last_child dropdown |> Belt.Option.getUnsafe

let position element {x; y} =
  Webapi.Dom.HtmlElement.ofElement element
  |. Belt.Option.forEach (fun e ->
         let style = Webapi.Dom.HtmlElement.style e in
         Webapi.Dom.CssStyleDeclaration.setProperty "left"
           (Printf.sprintf "%dpx" x) "" style ;
         Webapi.Dom.CssStyleDeclaration.setProperty "top"
           (Printf.sprintf "%dpx" y) "" style )

let clone_to_body element =
  let open Webapi.Dom in
  let clone = Element.cloneNodeDeep element in
  let element_list_items =
    Element.children element |> HtmlCollection.toArray |> Belt.List.fromArray
  in
  let clone_list_items =
    Element.children clone |> HtmlCollection.toArray |> Belt.List.fromArray
  in
  Belt.List.forEach2 element_list_items clone_list_items
    (fun element_li clone_li ->
      match (first_child element_li, first_child clone_li) with
      | Some element_link, Some clone_link ->
          Element.addEventListener "click"
            (fun _ ->
              Element.asHtmlElement element_link
              |. Belt.Option.forEach HtmlElement.click )
            clone_link
      | _ ->
          () ) ;
  (* Element.parentElement element *)
  (* |. Belt.Option.forEach (fun e -> *)
  (*        Element.appendChild (Document.createElement "ul" document) e ) ; *)
  document
  |> Document.getElementById "body"
  (* |. Belt.Option.flatMap HtmlDocument.body *)
  |. Belt.Option.forEach (fun body -> Element.appendChild clone body) ;
  clone

let set_position reference_element floating_element =
  compute_position reference_element floating_element
    {strategy= "absolute"; middleware= [|flip (); shift {padding= 14}|]}
  |> Js.Promise.then_ (fun coord ->
         position floating_element coord ;
         Js.Promise.resolve () )
  |> ignore

let currently_open : Dom.element option ref = ref None

let show element =
  Webapi.Dom.Element.classList element |> Webapi.Dom.DomTokenList.add "block!"

let hide element =
  Webapi.Dom.Element.classList element
  |> Webapi.Dom.DomTokenList.remove "block!"

let remove element =
  Webapi.Dom.Element.parentElement element
  |. Belt.Option.forEach (fun parent ->
         Webapi.Dom.Node.removeChild
           (Webapi.Dom.Element.asNode element)
           (Webapi.Dom.Element.asNode parent)
         |> ignore )

let show_overlay () =
  Webapi.Dom.document
  |> Webapi.Dom.Document.getElementById "overlay"
  |. Belt.Option.forEach (fun overlay -> show overlay)

let hide_overlay () =
  Webapi.Dom.document
  |> Webapi.Dom.Document.getElementById "overlay"
  |. Belt.Option.forEach (fun overlay -> hide overlay)

let open_dropdown dropdown =
  let reference_element = dropdown_button dropdown in
  let origal_floating_element = dropdown_items_list dropdown in
  let floating_element = clone_to_body origal_floating_element in
  show floating_element ;
  set_position reference_element floating_element ;
  show_overlay () ;
  floating_element

let close_dropdown dropdown_list = remove dropdown_list ; hide_overlay ()

let toggle_clicked_dropdown clicked_dropdown =
  match !currently_open with
  | None ->
      let floating_element = open_dropdown clicked_dropdown in
      currently_open := Some floating_element
  | Some floating_element ->
      close_dropdown floating_element ;
      let new_floating_element = open_dropdown clicked_dropdown in
      currently_open := Some new_floating_element
(* currently_open := None *)

let close_opened_dropdown () =
  match !currently_open with
  | None ->
      ()
  | Some floating_element ->
      close_dropdown floating_element ;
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
            ( "click-dropdown__button button_round flex cursor-pointer \
               items-center justify-center self-center bg-transparent p-1 \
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
            "click-dropdown__menu absolute z-1000 mr-6 hidden w-auto \
             overflow-hidden rounded-xl border-2 border-contrast-light \
             bg-dominant-soft-light text-contrast-light \
             dark:border-contrast-dark dark:bg-dominant-soft-dark \
             dark:text-contrast-dark" ]
        (Belt.List.map items item_view) ]
