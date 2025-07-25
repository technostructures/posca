type transition_event =
  | Join of string
  | Left of string
  | InviteReject of string
  | InviteWithdrawal of string * string
  | Unban of string * string
  | Kick of string * string
  | Ban of string * string
  | Knock of string
  | Invite of string * string
  | ProfileUpdate of string
  | AvatarUpdate of string
  | UsernameUpdate of
      string * string * string (*global name, previous username, new username*)
  | NoUpdate

let is_state_event event =
  match event##getType () with "m.room.member" -> true | _ -> false

let get_user_id_local_part name =
  let regexp = [%re "/@(.*):[^:]*/"] in
  match Js.String.match_ ~regexp name with
  | Some [|_; Some username|] ->
      username
  | _ ->
      name

let get_member_transition (member_event : Matrix_event.state_event) =
  let current_membership = member_event.content.membership in
  let prev_membership =
    match member_event.prev_content with
    | Some prev ->
        prev.membership
    | None ->
        ""
  in
  let sender_name = get_user_id_local_part member_event.sender in
  let receiver_name = get_user_id_local_part member_event.state_key in
  match current_membership with
  | "invite" -> (
    match prev_membership with
    | "leave" | "knock" | "" ->
        Invite (sender_name, receiver_name)
    | _ ->
        NoUpdate )
  | "join" -> (
    match prev_membership with
    | "invite" | "leave" ->
        Join receiver_name
    | "join" ->
        let username = member_event.content.displayname in
        let prev_username =
          let prev_content = Option.get member_event.prev_content in
          prev_content.displayname
        in
        if
          username <> prev_username && username <> None && prev_username <> None
        then
          UsernameUpdate
            (receiver_name, Option.get prev_username, Option.get username)
        else
          let avatar =
            let temp_avatar =
              Option.value member_event.content.avatar_url ~default:"null"
            in
            if Js.eqNull temp_avatar Js.null then "null" else temp_avatar
          in
          let prev_avatar =
            let prev_content = Option.get member_event.prev_content in
            let temp_avatar =
              Option.value prev_content.avatar_url ~default:"null"
            in
            if Js.eqNull temp_avatar Js.null then "null" else temp_avatar
          in
          if avatar <> prev_avatar then AvatarUpdate receiver_name else NoUpdate
    | _ ->
        NoUpdate )
  | "leave" -> (
    match prev_membership with
    | "invite" ->
        if member_event.state_key = member_event.sender then
          InviteReject receiver_name
        else InviteWithdrawal (sender_name, receiver_name)
    | "join" ->
        if member_event.state_key = member_event.sender then Left receiver_name
        else Kick (sender_name, receiver_name)
    | "ban" ->
        Unban (sender_name, receiver_name)
    | "knock" ->
        NoUpdate
    | _ ->
        NoUpdate )
  | "ban" -> (
    match prev_membership with
    | "invite" | "join" | "leave" | "knock" ->
        Ban
          ( sender_name
          , Option.value member_event.content.displayname
              ~default:member_event.state_key )
    | _ ->
        NoUpdate )
  | "knock" -> (
    match prev_membership with
    | "invite" | "leave" ->
        (*leaving full username here since it's potentially someone that was never in the room from a diferent homeserver*)
        Knock member_event.state_key
    | _ ->
        NoUpdate )
  | _ ->
      NoUpdate

let member_event_to_html member_event =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let username_view name = span [class' @@ " font-bold "] [text name] in
  let classes = " italic " in
  match get_member_transition member_event with
  | Invite (s1, s2) ->
      div [class' classes] [username_view s1; text " invited "; username_view s2]
  | Ban (s1, s2) ->
      div
        [class' classes]
        [ username_view s1
        ; text " banned "
        ; username_view s2
        ; text " from the room" ]
  | Kick (s1, s2) ->
      div
        [class' classes]
        [ username_view s1
        ; text " kicked "
        ; username_view s2
        ; text " from the room" ]
  | Unban (s1, s2) ->
      div
        [class' classes]
        [username_view s1; text " unbanned "; username_view s2]
  | InviteReject s ->
      div
        [class' classes]
        [username_view s; text " rejected the invitation to the room"]
  | InviteWithdrawal (s1, s2) ->
      div
        [class' classes]
        [username_view s1; text " withdrew the invitation of "; username_view s2]
  | Join s ->
      div [class' classes] [username_view s; text " joined the room"]
  | Left s ->
      div [class' classes] [username_view s; text " left the room"]
  | Knock s ->
      div [class' classes] [username_view s; text " knocked to join the room"]
  | NoUpdate ->
      noNode
  | ProfileUpdate s ->
      div [class' classes] [username_view s; text " updated their profile"]
  | UsernameUpdate (s, previous_username, new_username) ->
      div
        [class' classes]
        [ username_view s
        ; text " updated their username from "
        ; username_view previous_username
        ; text " to "
        ; username_view new_username ]
  | AvatarUpdate s ->
      div [class' classes] [username_view s; text " updated their avatar"]

let state_event_to_html (event : Matrix_event.state_event) =
  let open Tea.Html in
  match event.message_type with
  | "m.room.member" ->
      member_event_to_html event
  | _ ->
      noNode
