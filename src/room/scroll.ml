type html_element =
  < scrollTop: int [@mel.set]
  ; clientHeight: int
  ; scrollHeight: int
  ; offsetTop: int
  ; lastChild: html_element Js.Nullable.t
  ; scrollIntoView: bool -> unit [@mel.meth] >
  Js.t

external get_element_by_id : string -> html_element option = "getElementById"
[@@mel.scope "document"] [@@mel.return nullable]

(* Free: distance to top, distance to bottom *)
type scroll_type = Top | Bottom | Free of int * int | Event of string

let scrolled_position_in_element element =
  match element##scrollTop with
  | 0 ->
      Top
  | n when n > element##scrollHeight - element##clientHeight - 10 ->
      Bottom
  | n ->
      Free (n, element##scrollHeight - n)

let on_scroll ?(key = "") msg =
  Tea.Html.Events.onCB "scroll" ~key (fun event ->
      (* Js.log key; *)
      let target = Obj.magic @@ Webapi.Dom.Event.target event in
      Some (msg (scrolled_position_in_element target)) )

let set_timeout ~f ms =
  let _ : Js.Global.timeoutId = Js.Global.setTimeout ~f ms in
  ()

let scroll_to_bottom_of_element ?(offset = None) element =
  let f () =
    match offset with
    | None ->
        (* Js.log "set bottom"; *)
        (* element ## scrollTop #= (element##scrollHeight) *)
        element##scrollTop#=(element##scrollHeight - element##clientHeight)
    | Some o ->
        element##scrollTop#=(element##scrollHeight - o)
  in
  f () ; set_timeout ~f 200

let scroll_to_top_of_element element =
  let f () = element##scrollTop#=0 in
  f () ; set_timeout ~f 200

let scroll_to_position_in_element position element =
  element##scrollTop#=position

let scroll_to_position_to_bottom_in_element position_to_bottom element =
  let f () = element##scrollTop#=(element##scrollHeight - position_to_bottom) in
  f () ; set_timeout ~f 50

let scroll_to_id_in_element id element =
  let f () =
    match get_element_by_id id with
    | Some elm ->
        let offset = elm##offsetTop in
        element##scrollTop#=(offset - 200)
    | None ->
        ()
  in
  f () ; set_timeout ~f 50

let current_scroll_height () =
  match get_element_by_id "message-list" with
  | Some elm ->
      Some elm##scrollHeight
  | None ->
      None

let current_scroll_position_to_bottom () =
  match get_element_by_id "message-list" with
  | Some elm ->
      Some (elm##scrollHeight - elm##scrollTop)
  | None ->
      None

let message_list_timeout_do ?(ms = 100) fn =
  set_timeout
    ~f:(fun () -> get_element_by_id "message-list" |> Option.iter fn)
    ms

let scroll_to_bottom_timeout ?offset:_ ?ms () =
  message_list_timeout_do ?ms (fun element ->
      scroll_to_bottom_of_element element )

let scroll_to_top_timeout ?ms () =
  message_list_timeout_do ?ms (fun element -> scroll_to_top_of_element element)

let scroll_to_position_to_bottom_timeout ?ms position_to_bottom =
  message_list_timeout_do ?ms (fun element ->
      scroll_to_position_to_bottom_in_element position_to_bottom element )

let scroll_to_position_timeout ?ms position =
  message_list_timeout_do ?ms (fun element ->
      scroll_to_position_in_element position element )

let scroll_to_event_timeout ?ms event_id =
  message_list_timeout_do ?ms (fun element ->
      scroll_to_id_in_element event_id element )

let init_scroll_on element = function
  | Top ->
      ()
  | Bottom ->
      scroll_to_bottom_of_element element
  | Free (position, _) ->
      scroll_to_position_in_element position element
  | Event event_id ->
      scroll_to_id_in_element event_id element

let init_scroll scroll =
  match get_element_by_id "message-list" with
  | Some elm ->
      init_scroll_on elm scroll
  | None ->
      ()

let scrolled_element_props key initial_scroll msg =
  [ Tea.Html.Attributes.id "message-list"
  ; Vdom.onMountCB (function
      | None ->
          (* Js.log "no elem on mount" ; *)
          None
      | Some elm ->
          (* Js.log "setting scroll" ; *)
          (* Js.log elm ; *)
          (* Js.log initial_scroll ; *)
          let element : html_element = Obj.magic elm in
          let () = init_scroll_on element initial_scroll in
          None )
  ; on_scroll ~key:(key ^ "scroll") msg ]
