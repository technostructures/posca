type html_element =
  < scrollTop: int [@mel.set]
  ; clientHeight: int
  ; scrollHeight: int
  ; offsetTop: int >
  Js.t

external get_element_by_id : string -> html_element Js.Nullable.t
  = "getElementById"
[@@mel.scope "document"]

type scroll_type = Top | Bottom | Free of int | Event of string

let scrolled_position_in_element element =
  match element##scrollTop with
  | 0 ->
      Top
  | n when n = element##scrollHeight - element##clientHeight ->
      Bottom
  | n ->
      Free n

let on_scroll ?(key = "") msg =
  Tea.Html.Events.onCB "scroll" ~key (fun event ->
      let target = Webapi.Dom.Event.target event in
      match scrolled_position_in_element (Obj.magic target) with
      | Bottom ->
          Some (msg Bottom)
      | Free n ->
          (* Js.log n ; *)
          Some (msg (Free n))
      | Top ->
          Some (msg Top)
      | Event _ ->
          failwith "gated" )

(* let scrolled_down_element element = *)
(*   element##scrollTop + element##clientHeight = element##scrollHeight *)

let scroll_to_bottom_of_element ?(offset = None) element =
  match offset with
  | None ->
      element ## scrollTop #= (element##scrollHeight - element##clientHeight)
  | Some o ->
      element ## scrollTop #= (element##scrollHeight - o)

let scroll_to_position_in_element position element =
  (* Js.log element ; *)
  (* Js.log element##scrollTop ; *)
  (* Js.log position ; *)
  element ## scrollTop #= position

let scroll_to_id_in_element id element =
  match get_element_by_id id |> Js.Nullable.toOption with
  | Some elm ->
      let offset = elm##offsetTop in
      element ## scrollTop #= offset
  | None ->
      ()

(* let scroll_down_cmd = *)
(*   Js.log "scrolling_down"; *)
(*   Tea.Cmd.none *)

let current_scroll_height () =
  match get_element_by_id "message-list" |> Js.Nullable.toOption with
  | Some elm ->
      Some elm##scrollHeight
  | None ->
      None

let message_list_timeout_do ?(time = 100) fn =
  Js.Global.setTimeout
    ~f:(fun () ->
      let () =
        match get_element_by_id "message-list" |> Js.Nullable.toOption with
        | Some elm ->
            fn elm
        | None ->
            ()
      in
      () )
    time

let scroll_to_bottom_timeout ?(offset = None) ?(time = 100) () =
  message_list_timeout_do ~time (fun element ->
      scroll_to_bottom_of_element ~offset element )

let scroll_to_position_timeout ?(time = 100) position =
  message_list_timeout_do ~time (fun element ->
      scroll_to_position_in_element position element )

let scroll_to_event_timeout ?(time = 100) event_id =
  message_list_timeout_do ~time (fun element ->
      scroll_to_id_in_element event_id element )
