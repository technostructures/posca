external sanitize : string -> string = "sanitize"
[@@mel.module "dompurify"] [@@mel.scope "default"]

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
  | Topic of string
  | RoomName of string
  | RoomAvatar
  | JoinRules of string
  | CanonicalAlias of string option
  | Encryption
  | CreateRoom
  | HistoryVisibility of string option
  | GuestAccess of string
  | Pinned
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
      user##displayName |> Js.Undefined.toOption
      |> Option.value ~default:(get_user_id_local_part user_id)
  | _ ->
      get_user_id_local_part user_id

let get_update_type (member_event : Matrix_event.state_event) =
  let username = member_event.content.displayname in
  let prev_username =
    let prev_content = Option.get member_event.prev_content in
    prev_content.displayname
  in
  if username <> prev_username && username <> None && prev_username <> None then
    UsernameUpdate
      ( get_displayame_from_id member_event.state_key
      , Option.get prev_username
      , Option.get username )
  else
    let avatar =
      let temp_avatar =
        Option.value member_event.content.avatar_url ~default:"null"
      in
      if Js.eqNull temp_avatar Js.null then "null" else temp_avatar
    in
    let prev_avatar =
      let prev_content = Option.get member_event.prev_content in
      let temp_avatar = Option.value prev_content.avatar_url ~default:"null" in
      if Js.eqNull temp_avatar Js.null then "null" else temp_avatar
    in
    if avatar <> prev_avatar then AvatarUpdate else NoUpdate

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
    | "invite" | "leave" | "" ->
        Join
    | "join" ->
        get_update_type member_event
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
  (*let username_view name = span [class' @@ " font-bold "] [text name] in*)
  let username_html name =
    "<b>" ^ name ^ "</b>"
    (*username_view name |> Vdom.renderToHtmlString*)
  in
  let classes = " italic " in
  let sender_displayname = get_displayame_from_id state_event.sender in
  let sender_html = username_html sender_displayname in
  match event with
  | Invite state_key_user ->
      div
        [ class' classes
        ; Vdom.prop "innerHTML" @@ sanitize
          @@ T.invite_state_event
               { sender= sender_html
               ; state_key_user= username_html state_key_user } ]
        []
  | Ban state_key_user ->
      div
        [ class' classes
        ; Vdom.prop "innerHTML" @@ sanitize
          @@ T.ban_state_event
               { sender= sender_html
               ; state_key_user= username_html state_key_user } ]
        []
  | Kick state_key_user ->
      div
        [ class' classes
        ; Vdom.prop "innerHTML" @@ sanitize
          @@ T.kick_state_event
               { sender= sender_html
               ; state_key_user= username_html state_key_user } ]
        []
  | Unban state_key_user ->
      div
        [ class' classes
        ; Vdom.prop "innerHTML" @@ sanitize
          @@ T.unban_state_event
               { sender= sender_html
               ; state_key_user= username_html state_key_user } ]
        []
  | InviteReject ->
      div
        [ class' classes
        ; Vdom.prop "innerHTML" @@ sanitize
          @@ T.invite_reject_state_event {sender= sender_html} ]
        []
  | InviteWithdrawal state_key_user ->
      div
        [ class' classes
        ; Vdom.prop "innerHTML" @@ sanitize
          @@ T.invite_withdrawal_state_event
               { sender= sender_html
               ; state_key_user= username_html state_key_user } ]
        []
  | Join ->
      div
        [ class' classes
        ; Vdom.prop "innerHTML" @@ sanitize
          @@ T.join_state_event {sender= sender_html} ]
        []
  | Left ->
      div
        [ class' classes
        ; Vdom.prop "innerHTML" @@ sanitize
          @@ T.left_state_event {sender= sender_html} ]
        []
  | Knock ->
      div
        [ class' classes
        ; Vdom.prop "innerHTML" @@ sanitize
          @@ T.knock_state_event {sender= sender_html} ]
        []
  | NoUpdate ->
      noNode
  | ProfileUpdate ->
      div
        [ class' classes
        ; Vdom.prop "innerHTML" @@ sanitize
          @@ T.profile_update_state_event {sender= sender_html} ]
        []
  | UsernameUpdate (_s, previous_username, new_username) ->
      div
        [ class' classes
        ; Vdom.prop "innerHTML" @@ sanitize
          @@ T.username_update_state_event
               {sender= sender_html; previous_username; new_username} ]
        []
  | AvatarUpdate ->
      div
        [ class' classes
        ; Vdom.prop "innerHTML" @@ sanitize
          @@ T.avatar_update_state_event {sender= sender_html} ]
        []
  | Topic topic ->
      div
        [ class' classes
        ; Vdom.prop "innerHTML" @@ sanitize
          @@ T.topic_update_state_event {sender= sender_html; topic} ]
        []
  | RoomName new_name ->
      div
        [ class' classes
        ; Vdom.prop "innerHTML" @@ sanitize
          @@ T.room_name_update_state_event
               {sender= sender_html; room_name= new_name} ]
        []
  | RoomAvatar ->
      div
        [ class' classes
        ; Vdom.prop "innerHTML" @@ sanitize
          @@ T.room_avatar_update_state_event {sender= sender_html} ]
        []
  | JoinRules rule ->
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
        [ class' classes
        ; Vdom.prop "innerHTML" @@ sanitize
          @@ T.join_rules_update_state_event
               {sender= sender_html; join_rule= rules_text} ]
        []
  | CanonicalAlias alias_opt -> (
    match alias_opt with
    | Some alias ->
        div
          [ class' classes
          ; Vdom.prop "innerHTML" @@ sanitize
            @@ T.alias_set_state_event {sender= sender_html; alias} ]
          []
    | _ ->
        div
          [ class' classes
          ; Vdom.prop "innerHTML" @@ sanitize
            @@ T.alias_removed_state_event {sender= sender_html} ]
          [] )
  | Encryption ->
      div
        [ class' classes
        ; Vdom.prop "innerHTML" @@ sanitize
          @@ T.encryption_update_state_event {sender= sender_html} ]
        []
  | CreateRoom ->
      div
        [ class' classes
        ; Vdom.prop "innerHTML" @@ sanitize
          @@ T.create_room_state_event {sender= sender_html} ]
        []
  | HistoryVisibility visibility_opt ->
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
        [ class' classes
        ; Vdom.prop "innerHTML" @@ sanitize
          @@ T.history_visibility_update_state_event
               {sender= sender_html; visibility} ]
        []
  | GuestAccess accessibility -> (
    match accessibility with
    | "can_join" ->
        div
          [ class' classes
          ; Vdom.prop "innerHTML" @@ sanitize
            @@ T.guest_access_update_state_event_enabled {sender= sender_html}
          ]
          []
    | "forbidden" ->
        div
          [ class' classes
          ; Vdom.prop "innerHTML" @@ sanitize
            @@ T.guest_access_update_state_event_disabled {sender= sender_html}
          ]
          []
    | _ ->
        div
          [ class' classes
          ; Vdom.prop "innerHTML" @@ sanitize
            @@ T.guest_access_update_state_event_updated {sender= sender_html}
          ]
          [] )
  | Pinned ->
      div
        [ class' classes
        ; Vdom.prop "innerHTML" @@ sanitize
          @@ T.pinned_update_state_event {sender= sender_html} ]
        []

let state_event_to_html (event : Matrix_event.state_event) =
  let open Tea.Html in
  match event.message_type with
  | "m.room.member" ->
      get_member_transition event |> member_event_to_html event
  | "m.room.topic" ->
      let new_topic =
        Option.value event.content.topic ~default:"undefined_topic"
      in
      Topic new_topic |> member_event_to_html event
  | "m.room.name" ->
      let new_name =
        Option.value event.content.name ~default:"undefined_name"
      in
      RoomName new_name |> member_event_to_html event
  | "m.room.avatar" ->
      RoomAvatar |> member_event_to_html event
  | "m.room.join_rules" ->
      let rule = Option.value event.content.join_rule ~default:"" in
      JoinRules rule |> member_event_to_html event
  | "m.room.canonical_alias" ->
      CanonicalAlias event.content.alias |> member_event_to_html event
  | "m.room.encryption" ->
      Encryption |> member_event_to_html event
  | "m.room.create" ->
      CreateRoom |> member_event_to_html event
  | "m.room.guest_access" -> (
    match event.content.guest_access with
    | Some access ->
        GuestAccess access |> member_event_to_html event
    | _ ->
        noNode )
  | "m.room.history_visibility" ->
      HistoryVisibility event.content.history_visibility
      |> member_event_to_html event
  | "m.room.pinned_events" ->
      Pinned |> member_event_to_html event
  | _ ->
      noNode
