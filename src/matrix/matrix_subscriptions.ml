let subscribe_to_timeline tagger =
  let open Vdom in
  let enableCall callbacks =
    let args =
      `timeline
        (fun event room to_start_of_timeline removed data ->
          (* Js.log "immediat got event"; *)
          callbacks.enqueue
            (tagger event room to_start_of_timeline removed data) )
    in
    (* Js.log "Sub to timeline"; *)
    let _ = Matrix_sdk.Client.on Matrix_client.client args in
    fun () ->
      (* let _ = off Matrix_client.client args in *)
      ()
  in
  Tea_sub.registration "Room.timeline" enableCall

let subscribe_to_room_accountdata tagger =
  let open Vdom in
  let enableCall callbacks =
    let args =
      `room_accountdata
        (fun event room old_event ->
          callbacks.enqueue (tagger event room old_event) )
    in
    let _ = Matrix_sdk.Client.on Matrix_client.client args in
    fun () ->
      (* let _ = off Matrix_client.client args in *)
      ()
  in
  Tea_sub.registration "Room.accountData" enableCall

let subscribe_to_room_redaction tagger =
  let open Vdom in
  let enableCall callbacks =
    let args =
      `room_redaction (fun event room -> callbacks.enqueue (tagger event room))
    in
    let _ = Matrix_sdk.Client.on Matrix_client.client args in
    fun () ->
      (* let _ = off Matrix_client.client args in *)
      ()
  in
  Tea_sub.registration "Room.redaction" enableCall

let subscribe_on_sync tagger =
  let open Vdom in
  let enableCall callbacks =
    let args =
      `sync
        (fun state prev_state data ->
          callbacks.enqueue (tagger state prev_state data) )
    in
    let _ = Matrix_sdk.Client.on Matrix_client.client args in
    fun () -> ()
  in
  Tea_sub.registration "sync" enableCall

let subscribe_on_room tagger =
  let open Vdom in
  let enableCall callbacks =
    let args = `room (fun room -> callbacks.enqueue (tagger room)) in
    let _ = Matrix_sdk.Client.on Matrix_client.client args in
    fun () -> ()
  in
  Tea_sub.registration "Room" enableCall

let subscribe_on_room_delete tagger =
  let open Vdom in
  let enableCall callbacks =
    let args =
      `delete_room (fun room_id -> callbacks.enqueue (tagger room_id))
    in
    let _ = Matrix_sdk.Client.on Matrix_client.client args in
    fun () -> ()
  in
  Tea_sub.registration "deleteRoom" enableCall

let subscribe_once_logged_out tagger =
  let open Vdom in
  let enableCall callbacks =
    let args = `logged_out (fun error -> callbacks.enqueue (tagger error)) in
    let _ = Matrix_sdk.Client.once Matrix_client.client args in
    fun () -> ()
  in
  Tea_sub.registration "sync" enableCall
