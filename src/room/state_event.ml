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
  | TopicUpdate of string * string
  | RoomNameUpdate of string * string
  | RoomAvatarUpdate of string
  | JoinRulesUpdate of string * string
  | AliasUpdate of string * string option
  | EncryptionUpdate of string
  | CreateRoom of string
  | HistoryVisibilityUpdate of string * string option
  | GuestAccessupdate of string * string
  | PinnedUpdate of string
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
  let sender_name = get_displayame_from_id member_event.sender in
  let receiver_name = get_displayame_from_id member_event.state_key in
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
        Ban (sender_name, get_displayame_from_id member_event.state_key)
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

let member_event_to_html event =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let username_view name = span [class' @@ " font-bold "] [text name] in
  let classes = " italic " in
  match event with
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
  | TopicUpdate (s, topic) ->
      div
        [class' classes]
        [username_view s; text (" updated the topic to \"" ^ topic ^ "\"")]
  | RoomNameUpdate (s, new_name) ->
      div
        [class' classes]
        [ username_view s
        ; text (" updated the room name to \"" ^ new_name ^ "\"") ]
  | RoomAvatarUpdate s ->
      div [class' classes] [username_view s; text " updated the room's avatar"]
  | JoinRulesUpdate (s, rule) ->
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
        [username_view s; text (" changed the room to " ^ rules_text)]
  | AliasUpdate (s, alias_opt) -> (
    match alias_opt with
    | Some alias ->
        div
          [class' classes]
          [ username_view s
          ; text " set the main address of the room to "
          ; text alias ]
    | _ ->
        div
          [class' classes]
          [username_view s; text " removed the main address of the room"] )
  | EncryptionUpdate s ->
      div
        [class' classes]
        [username_view s; text " updated the room's encryption settings"]
  | CreateRoom s ->
      div [class' classes] [username_view s; text " created this room"]
  | HistoryVisibilityUpdate (s, visibility_opt) ->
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
        [ username_view s
        ; text " set future history to be visible to "
        ; text visibility ]
  | GuestAccessupdate (s, accessibility) ->
      let string =
        match accessibility with
        | "can_join" ->
            " enabled guest access"
        | "forbidden" ->
            " disabled guest access"
        | _ ->
            " updated guest access rules"
      in
      div [class' classes] [username_view s; text string]
  | PinnedUpdate s ->
      div [class' classes] [username_view s; text " updated the pinned messages"]

let state_event_to_html (event : Matrix_event.state_event) =
  let open Tea.Html in
  let sender_name = get_displayame_from_id event.sender in
  match event.message_type with
  | "m.room.member" ->
      get_member_transition event |> member_event_to_html
  | "m.room.topic" ->
      let new_topic =
        Option.value event.content.topic ~default:"undefined_topic"
      in
      TopicUpdate (sender_name, new_topic) |> member_event_to_html
  | "m.room.name" ->
      let new_name =
        Option.value event.content.name ~default:"undefined_name"
      in
      RoomNameUpdate (sender_name, new_name) |> member_event_to_html
  | "m.room.avatar" ->
      RoomAvatarUpdate sender_name |> member_event_to_html
  | "m.room.join_rules" ->
      let rule = Option.value event.content.join_rule ~default:"" in
      JoinRulesUpdate (sender_name, rule) |> member_event_to_html
  | "m.room.canonical_alias" ->
      AliasUpdate (sender_name, event.content.alias) |> member_event_to_html
  | "m.room.encryption" ->
      EncryptionUpdate sender_name |> member_event_to_html
  | "m.room.create" ->
      CreateRoom sender_name |> member_event_to_html
  | "m.room.guest_access" -> (
    match event.content.guest_access with
    | Some access ->
        GuestAccessupdate (sender_name, access) |> member_event_to_html
    | _ ->
        noNode )
  | "m.room.history_visibility" ->
      HistoryVisibilityUpdate (sender_name, event.content.history_visibility)
      |> member_event_to_html
  | "m.room.pinned_events" ->
      PinnedUpdate sender_name |> member_event_to_html
  | _ ->
      noNode
