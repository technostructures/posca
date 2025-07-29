type transition_event =
  | Join
  | Left
  | InviteReject
  | InviteWithdrawal of string
  | Unban of string
  | Kick of string
  | Ban of string
  | Knock
  | Invite of string
  | ProfileUpdate
  | AvatarUpdate
  | UsernameUpdate of
      string * string * string (*global name, previous username, new username*)
  | TopicUpdate of string
  | RoomNameUpdate of string
  | RoomAvatarUpdate
  | JoinRulesUpdate of string
  | AliasUpdate of string option
  | EncryptionUpdate
  | CreateRoom
  | HistoryVisibilityUpdate of string option
  | GuestAccessupdate of string
  | PinnedUpdate
  | NoUpdate

let get_user_id_local_part name =
  let regexp = [%re "/@(.*):[^:]*/"] in
  match Js.String.match_ ~regexp name with
  | Some [|_; Some username|] ->
      username
  | _ ->
      name

let get_displayame_from_id user_id =
  let user = Matrix.Client.client##getUser user_id |> Js.Nullable.toOption in
  match user with
  | Some user ->
      user##displayName
  | _ ->
      get_user_id_local_part user_id

let get_member_transition (member_event : Matrix_event.state_event) =
  let current_membership = member_event.content.membership in
  let prev_membership =
    match member_event.prev_content with
    | Some prev ->
        prev.membership
    | None ->
        ""
  in
  let receiver_name = get_displayame_from_id member_event.state_key in
  match current_membership with
  | "invite" -> (
    match prev_membership with
    | "leave" | "knock" | "" ->
        Invite receiver_name
    | _ ->
        NoUpdate )
  | "join" -> (
    match prev_membership with
    | "invite" | "leave" ->
        Join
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
          if avatar <> prev_avatar then AvatarUpdate else NoUpdate
    | _ ->
        NoUpdate )
  | "leave" -> (
    match prev_membership with
    | "invite" ->
        if member_event.state_key = member_event.sender then InviteReject
        else InviteWithdrawal receiver_name
    | "join" ->
        if member_event.state_key = member_event.sender then Left
        else Kick receiver_name
    | "ban" ->
        Unban receiver_name
    | "knock" ->
        NoUpdate
    | _ ->
        NoUpdate )
  | "ban" -> (
    match prev_membership with
    | "invite" | "join" | "leave" | "knock" ->
        Ban (get_displayame_from_id member_event.state_key)
    | _ ->
        NoUpdate )
  | "knock" -> (
    match prev_membership with
    | "invite" | "leave" ->
        (*leaving full username here since it's potentially someone that was never in the room from a diferent homeserver*)
        Knock
    | _ ->
        NoUpdate )
  | _ ->
      NoUpdate

let member_event_to_html (state_event : Matrix_event.state_event) event =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let username_view name = span [class' @@ " font-bold "] [text name] in
  let classes = " italic " in
  let sender_displayname = get_displayame_from_id state_event.sender in
  match event with
  | Invite receiver ->
      div
        [class' classes]
        [ username_view sender_displayname
        ; text " invited "
        ; username_view receiver ]
  | Ban receiver ->
      div
        [class' classes]
        [ username_view sender_displayname
        ; text " banned "
        ; username_view receiver
        ; text " from the room" ]
  | Kick receiver ->
      div
        [class' classes]
        [ username_view sender_displayname
        ; text " kicked "
        ; username_view receiver
        ; text " from the room" ]
  | Unban receiver ->
      div
        [class' classes]
        [ username_view sender_displayname
        ; text " unbanned "
        ; username_view receiver ]
  | InviteReject ->
      div
        [class' classes]
        [ username_view sender_displayname
        ; text " rejected the invitation to the room" ]
  | InviteWithdrawal receiver ->
      div
        [class' classes]
        [ username_view sender_displayname
        ; text " withdrew the invitation of "
        ; username_view receiver ]
  | Join ->
      div
        [class' classes]
        [username_view sender_displayname; text " joined the room"]
  | Left ->
      div
        [class' classes]
        [username_view sender_displayname; text " left the room"]
  | Knock ->
      div
        [class' classes]
        [username_view sender_displayname; text " knocked to join the room"]
  | NoUpdate ->
      noNode
  | ProfileUpdate ->
      div
        [class' classes]
        [username_view sender_displayname; text " updated their profile"]
  | UsernameUpdate (s, previous_username, new_username) ->
      div
        [class' classes]
        [ username_view s
        ; text " updated their username from "
        ; username_view previous_username
        ; text " to "
        ; username_view new_username ]
  | AvatarUpdate ->
      div
        [class' classes]
        [username_view sender_displayname; text " updated their avatar"]
  | TopicUpdate topic ->
      div
        [class' classes]
        [ username_view sender_displayname
        ; text (" updated the topic to \"" ^ topic ^ "\"") ]
  | RoomNameUpdate new_name ->
      div
        [class' classes]
        [ username_view sender_displayname
        ; text (" updated the room name to \"" ^ new_name ^ "\"") ]
  | RoomAvatarUpdate ->
      div
        [class' classes]
        [username_view sender_displayname; text " updated the room's avatar"]
  | JoinRulesUpdate rule ->
      let rules_text =
        match rule with
        | "public" ->
            "public"
        | "invite" ->
            "invite only"
        | "knock" ->
            "ask to join"
        | "restricted" ->
            "" (*TODO*)
        | "knock_restricted" ->
            "ask to join"
        | "private" ->
            "private"
        | _ ->
            ""
      in
      div
        [class' classes]
        [ username_view sender_displayname
        ; text (" changed the room to " ^ rules_text) ]
  | AliasUpdate alias_opt -> (
    match alias_opt with
    | Some alias ->
        div
          [class' classes]
          [ username_view sender_displayname
          ; text " set the main address of the room to "
          ; text alias ]
    | _ ->
        div
          [class' classes]
          [ username_view sender_displayname
          ; text " removed the main address of the room" ] )
  | EncryptionUpdate ->
      div
        [class' classes]
        [ username_view sender_displayname
        ; text " updated the room's encryption settings" ]
  | CreateRoom ->
      div
        [class' classes]
        [username_view sender_displayname; text " created this room"]
  | HistoryVisibilityUpdate visibility_opt ->
      let visibility =
        match visibility_opt with
        | Some "invited" ->
            "all room members, from the point they were invited"
        | Some "joined" ->
            "all room members, from the point they joined"
        | Some "shared" ->
            "all room members"
        | Some "world_readable" ->
            "anyone"
        | _ ->
            ""
      in
      div
        [class' classes]
        [ username_view sender_displayname
        ; text " set future history to be visible to "
        ; text visibility ]
  | GuestAccessupdate accessibility ->
      let string =
        match accessibility with
        | "can_join" ->
            " enabled guest access"
        | "forbidden" ->
            " disabled guest access"
        | _ ->
            " updated guest access rules"
      in
      div [class' classes] [username_view sender_displayname; text string]
  | PinnedUpdate ->
      div
        [class' classes]
        [username_view sender_displayname; text " updated the pinned messages"]

let state_event_to_html (event : Matrix_event.state_event) =
  let open Tea.Html in
  match event.message_type with
  | "m.room.member" ->
      get_member_transition event |> member_event_to_html event
  | "m.room.topic" ->
      let new_topic =
        Option.value event.content.topic ~default:"undefined_topic"
      in
      TopicUpdate new_topic |> member_event_to_html event
  | "m.room.name" ->
      let new_name =
        Option.value event.content.name ~default:"undefined_name"
      in
      RoomNameUpdate new_name |> member_event_to_html event
  | "m.room.avatar" ->
      RoomAvatarUpdate |> member_event_to_html event
  | "m.room.join_rules" ->
      let rule = Option.value event.content.join_rule ~default:"" in
      JoinRulesUpdate rule |> member_event_to_html event
  | "m.room.canonical_alias" ->
      AliasUpdate event.content.alias |> member_event_to_html event
  | "m.room.encryption" ->
      EncryptionUpdate |> member_event_to_html event
  | "m.room.create" ->
      CreateRoom |> member_event_to_html event
  | "m.room.guest_access" -> (
    match event.content.guest_access with
    | Some access ->
        GuestAccessupdate access |> member_event_to_html event
    | _ ->
        noNode )
  | "m.room.history_visibility" ->
      HistoryVisibilityUpdate event.content.history_visibility
      |> member_event_to_html event
  | "m.room.pinned_events" ->
      PinnedUpdate |> member_event_to_html event
  | _ ->
      noNode
