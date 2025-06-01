type modal =
  | SelectNewDisplay
  | ComingSoon
  | ConfirmLeaveRoom
  | ConfirmDeleteMessage

let modal_to_id = function
  | SelectNewDisplay ->
      "display_modal"
  | ComingSoon ->
      "coming_soon_modal"
  | ConfirmLeaveRoom ->
      "leave_room_modal"
  | ConfirmDeleteMessage ->
      "delete_message_modal"

let show modal = modal_to_id modal |> Html.show_modal

let close modal = modal_to_id modal |> Html.close_modal
