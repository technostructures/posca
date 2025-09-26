(* external sanitize : string -> string = "sanitize" *)
(* [@@mel.module "dompurify"] [@@mel.scope "default"] *)
(**)
(* type transition_event = *)
(*   | Join *)
(*   | Left *)
(*   | InviteReject *)
(*   | InviteWithdrawal of string *)
(*   | Unban of string *)
(*   | Kick of string *)
(*   | Ban of string *)
(*   | Knock *)
(*   | Invite of string *)
(*   | ProfileUpdate *)
(*   | AvatarUpdate *)
(*   | UsernameUpdate of *)
(*       string * string * string (*global name, previous username, new username*) *)
(*   | Topic of string *)
(*   | RoomName of string *)
(*   | RoomAvatar *)
(*   | JoinRules of string *)
(*   | CanonicalAlias of string option *)
(*   | Encryption *)
(*   | CreateRoom *)
(*   | HistoryVisibility of string option *)
(*   | GuestAccess of string *)
(*   | Pinned *)
(*   | NoUpdate *)
(**)
(* let get_user_id_local_part name = *)
(*   let regexp = [%re "/@(.*):[^:]*/"] in *)
(*   match Js.String.match_ ~regexp name with *)
(*   | Some [|_; Some username|] -> *)
(*       username *)
(*   | _ -> *)
(*       name *)
(**)
(* let get_displayame_from_id user_id = *)
(*   let user = Matrix.Client.client##getUser user_id |> Js.Nullable.toOption in *)
(*   match user with *)
(*   | Some user -> *)
(*       user##displayName |> Js.Undefined.toOption *)
(*       |> Option.value ~default:(get_user_id_local_part user_id) *)
(*   | _ -> *)
(*       get_user_id_local_part user_id *)
(**)
(* let get_update_type (member_event : Matrix_event.state_event) = *)
(*   let username = member_event.content.displayname in *)
(*   let prev_username = *)
(*     let prev_content = Option.get member_event.prev_content in *)
(*     prev_content.displayname *)
(*   in *)
(*   if username <> prev_username && username <> None && prev_username <> None then *)
(*     UsernameUpdate *)
(*       ( get_displayame_from_id member_event.state_key *)
(*       , Option.get prev_username *)
(*       , Option.get username ) *)
(*   else *)
(*     let avatar = *)
(*       let temp_avatar = *)
(*         Option.value member_event.content.avatar_url ~default:"null" *)
(*       in *)
(*       if Js.eqNull temp_avatar Js.null then "null" else temp_avatar *)
(*     in *)
(*     let prev_avatar = *)
(*       let prev_content = Option.get member_event.prev_content in *)
(*       let temp_avatar = Option.value prev_content.avatar_url ~default:"null" in *)
(*       if Js.eqNull temp_avatar Js.null then "null" else temp_avatar *)
(*     in *)
(*     if avatar <> prev_avatar then AvatarUpdate else NoUpdate *)
(**)
(* let get_member_transition (member_event : Matrix_event.state_event) = *)
(*   let current_membership = member_event.content.membership in *)
(*   let prev_membership = *)
(*     match member_event.prev_content with *)
(*     | Some prev -> *)
(*         prev.membership *)
(*     | None -> *)
(*         "" *)
(*   in *)
(*   let receiver_name = get_displayame_from_id member_event.state_key in *)
(*   match current_membership with *)
(*   | "invite" -> ( *)
(*     match prev_membership with *)
(*     | "leave" | "knock" | "" -> *)
(*         Invite receiver_name *)
(*     | _ -> *)
(*         NoUpdate ) *)
(*   | "join" -> ( *)
(*     match prev_membership with *)
(*     | "invite" | "leave" | "" -> *)
(*         Join *)
(*     | "join" -> *)
(*         get_update_type member_event *)
(*     | _ -> *)
(*         NoUpdate ) *)
(*   | "leave" -> ( *)
(*     match prev_membership with *)
(*     | "invite" -> *)
(*         if member_event.state_key = member_event.sender then InviteReject *)
(*         else InviteWithdrawal receiver_name *)
(*     | "join" -> *)
(*         if member_event.state_key = member_event.sender then Left *)
(*         else Kick receiver_name *)
(*     | "ban" -> *)
(*         Unban receiver_name *)
(*     | "knock" -> *)
(*         NoUpdate *)
(*     | _ -> *)
(*         NoUpdate ) *)
(*   | "ban" -> ( *)
(*     match prev_membership with *)
(*     | "invite" | "join" | "leave" | "knock" -> *)
(*         Ban (get_displayame_from_id member_event.state_key) *)
(*     | _ -> *)
(*         NoUpdate ) *)
(*   | "knock" -> ( *)
(*     match prev_membership with *)
(*     | "invite" | "leave" -> *)
(*         (*leaving full username here since it's potentially someone that was never in the room from a diferent homeserver*) *)
(*         Knock *)
(*     | _ -> *)
(*         NoUpdate ) *)
(*   | _ -> *)
(*       NoUpdate *)
(**)
(* let state_event_text_view text' = *)
(*   let open Tea.Html in *)
(*   let open Tea.Html.Attributes in *)
(*   div *)
(*     [ class' "italic" *)
(*       (* ; Vdom.prop "innerHTML" @@ sanitize *) *)
(*       (*   @@ text' ] *) *)
(*     ; text' |> sanitize |> Vdom.prop "innerHTML" ] *)
(*     [] *)
(**)
(* let member_event_to_html (state_event : Matrix_event.state_event) event = *)
(*   (*let username_view name = span [class' @@ " font-bold "] [text name] in*) *)
(*   let username_html name = *)
(*     "<b>" ^ name ^ "</b>" *)
(*     (*username_view name |> Vdom.renderToHtmlString*) *)
(*   in *)
(*   let sender_displayname = get_displayame_from_id state_event.sender in *)
(*   let sender_html = username_html sender_displayname in *)
(*   let text' = *)
(*     match event with *)
(*     | Invite state_key_user -> *)
(*         T.invite_state_event *)
(*           {sender= sender_html; state_key_user= username_html state_key_user} *)
(*     | Ban state_key_user -> *)
(*         T.ban_state_event *)
(*           {sender= sender_html; state_key_user= username_html state_key_user} *)
(*     | Kick state_key_user -> *)
(*         T.kick_state_event *)
(*           {sender= sender_html; state_key_user= username_html state_key_user} *)
(*     | Unban state_key_user -> *)
(*         T.unban_state_event *)
(*           {sender= sender_html; state_key_user= username_html state_key_user} *)
(*     | InviteReject -> *)
(*         T.invite_reject_state_event {sender= sender_html} *)
(*     | InviteWithdrawal state_key_user -> *)
(*         T.invite_withdrawal_state_event *)
(*           {sender= sender_html; state_key_user= username_html state_key_user} *)
(*     | Join -> *)
(*         T.join_state_event {sender= sender_html} *)
(*     | Left -> *)
(*         T.left_state_event {sender= sender_html} *)
(*     | Knock -> *)
(*         T.knock_state_event {sender= sender_html} *)
(*     | NoUpdate -> *)
(*         "" (* TODO *) *)
(*     | ProfileUpdate -> *)
(*         T.profile_update_state_event {sender= sender_html} *)
(*     | UsernameUpdate (_s, previous_username, new_username) -> *)
(*         T.username_update_state_event *)
(*           {sender= sender_html; previous_username; new_username} *)
(*     | AvatarUpdate -> *)
(*         T.avatar_update_state_event {sender= sender_html} *)
(*     | Topic topic -> *)
(*         T.topic_update_state_event {sender= sender_html; topic} *)
(*     | RoomName new_name -> *)
(*         T.room_name_update_state_event {sender= sender_html; room_name= new_name} *)
(*     | RoomAvatar -> *)
(*         T.room_avatar_update_state_event {sender= sender_html} *)
(*     | JoinRules rule -> *)
(*         let rules_text = *)
(*           match rule with *)
(*           | "public" -> *)
(*               "public" *)
(*           | "invite" -> *)
(*               "invite only" *)
(*           | "knock" -> *)
(*               "ask to join" *)
(*           | "restricted" -> *)
(*               "" (*TODO*) *)
(*           | "knock_restricted" -> *)
(*               "ask to join" *)
(*           | "private" -> *)
(*               "private" *)
(*           | _ -> *)
(*               "" *)
(*         in *)
(*         T.join_rules_update_state_event *)
(*           {sender= sender_html; join_rule= rules_text} *)
(*     | CanonicalAlias alias_opt -> ( *)
(*       match alias_opt with *)
(*       | Some alias -> *)
(*           T.alias_set_state_event {sender= sender_html; alias} *)
(*       | _ -> *)
(*           T.alias_removed_state_event {sender= sender_html} ) *)
(*     | Encryption -> *)
(*         T.encryption_update_state_event {sender= sender_html} *)
(*     | CreateRoom -> *)
(*         T.create_room_state_event {sender= sender_html} *)
(*     | HistoryVisibility visibility_opt -> *)
(*         let visibility = *)
(*           match visibility_opt with *)
(*           | Some "invited" -> *)
(*               "all room members, from the point they were invited" *)
(*           | Some "joined" -> *)
(*               "all room members, from the point they joined" *)
(*           | Some "shared" -> *)
(*               "all room members" *)
(*           | Some "world_readable" -> *)
(*               "anyone" *)
(*           | _ -> *)
(*               "" *)
(*         in *)
(*         T.history_visibility_update_state_event {sender= sender_html; visibility} *)
(*     | GuestAccess accessibility -> ( *)
(*       match accessibility with *)
(*       | "can_join" -> *)
(*           T.guest_access_update_state_event_enabled {sender= sender_html} *)
(*       | "forbidden" -> *)
(*           T.guest_access_update_state_event_disabled {sender= sender_html} *)
(*       | _ -> *)
(*           T.guest_access_update_state_event_updated {sender= sender_html} ) *)
(*     | Pinned -> *)
(*         T.pinned_update_state_event {sender= sender_html} *)
(*   in *)
(*   state_event_view text' *)
(**)
(* let state_event_to_html (event : Matrix_event.state_event) = *)
(*   let open Tea.Html in *)
(*   match event.message_type with *)
(*   | "m.room.member" -> *)
(*       get_member_transition event |> member_event_to_html event *)
(*   | "m.room.topic" -> *)
(*       let new_topic = *)
(*         Option.value event.content.topic ~default:"undefined_topic" *)
(*       in *)
(*       Topic new_topic |> member_event_to_html event *)
(*   | "m.room.name" -> *)
(*       let new_name = *)
(*         Option.value event.content.name ~default:"undefined_name" *)
(*       in *)
(*       RoomName new_name |> member_event_to_html event *)
(*   | "m.room.avatar" -> *)
(*       RoomAvatar |> member_event_to_html event *)
(*   | "m.room.join_rules" -> *)
(*       let rule = Option.value event.content.join_rule ~default:"" in *)
(*       JoinRules rule |> member_event_to_html event *)
(*   | "m.room.canonical_alias" -> *)
(*       CanonicalAlias event.content.alias |> member_event_to_html event *)
(*   | "m.room.encryption" -> *)
(*       Encryption |> member_event_to_html event *)
(*   | "m.room.create" -> *)
(*       CreateRoom |> member_event_to_html event *)
(*   | "m.room.guest_access" -> ( *)
(*     match event.content.guest_access with *)
(*     | Some access -> *)
(*         GuestAccess access |> member_event_to_html event *)
(*     | _ -> *)
(*         noNode ) *)
(*   | "m.room.history_visibility" -> *)
(*       HistoryVisibility event.content.history_visibility *)
(*       |> member_event_to_html event *)
(*   | "m.room.pinned_events" -> *)
(*       Pinned |> member_event_to_html event *)
(*   | _ -> *)
(*       noNode *)

open Matrix.Event

let room_member_displayname event ?user_id () =
  let user_id = Belt.Option.getWithDefault user_id (event##getSender ()) in
  Matrix.Client.client##getRoom (event##getRoomId ())
  |. Js.Nullable.toOption
  |. Belt.Option.flatMap (fun room ->
         room##getMember user_id
         |. Js.Nullable.toOption
         |. Belt.Option.map (fun member -> member##name) )
  |. Belt.Option.getWithDefault user_id
(* |. Belt.Option.orElse user_id *)
(* |. Belt.Option.getWithDefault (T.someone ()) *)

let member_transition_text sender target = function
  | Joined ->
      T.user_joined_the_room {sender}
  | Left ->
      T.user_left_the_room {sender}
  | Banned _user_id ->
      T.user_banned_target {sender; target}
  | Knocked ->
      T.user_knocked {sender}
  | ReKnocked ->
      T.user_re_knocked {sender}
  | Invited _user_id ->
      T.user_invited_target {sender; target}
  | RejectedInvite ->
      T.user_rejected_the_invitation {sender}
  | WithdrewInvite _user_id ->
      T.user_withdrew_invitation_target {sender; target}
  | ChangedDisplayName display_name ->
      T.user_changed_display_name {sender; display_name}
  | RemovedDisplayName ->
      T.user_removed_display_name {sender}
  | ChangedAvatar ->
      T.user_changed_avatar {sender}
  | RemovedAvatar ->
      T.user_removed_avatar {sender}
  | Kicked _user_id ->
      T.user_kicked_target {sender; target}
  | KickedAndBanned _user_id ->
      T.user_kicked_and_banned_target {sender; target}
  | Unbanned _user_id ->
      T.user_unbanned_target {sender; target}
  | AcceptedKnock _user_id ->
      T.user_accepted_knock_target {sender; target}
  | DeniedKnock _user_id ->
      T.user_denied_knock_target {sender; target}
  | RetractedKnock ->
      T.user_retracted_knock {sender}
  | NoChange ->
      "TODO"

let join_rules_text sender = function
  | Public ->
      T.user_made_join_rules_public {sender}
  | Invite ->
      T.user_made_join_rules_invite {sender}
  | Knock ->
      T.user_made_join_rules_knock {sender}
  | Restricted _ ->
      T.user_made_join_rules_restricted {sender}
  | KnockRestricted _ ->
      T.user_made_join_rules_knock_restricted {sender}
  | Private ->
      T.user_made_join_rules_private {sender}

let history_visibility_text sender = function
  | Shared ->
      T.user_made_history_visibility_shared {sender}
  | Invited ->
      T.user_made_history_visibility_invited {sender}
  | Joined ->
      T.user_made_history_visibility_joined {sender}
  | WorldReadable ->
      T.user_made_history_visibility_world_readable {sender}

let guest_access_text sender = function
  | CanJoin ->
      T.user_has_allowed_guest_access {sender}
  | Forbidden ->
      T.user_has_prevented_guest_access {sender}

let state_event_text event state_event =
  (* let bold_html str = "<b>" ^ str ^ "</b>" in *)
  let sender = room_member_displayname event () in
  match state_event with
  | CanonicalAlias _canonical_alias_content ->
      (* TODO *)
      T.user_changed_the_addresses {sender}
  | Create ->
      T.user_created_the_room {sender}
  | JoinRules join_rules ->
      join_rules_text sender join_rules
  | Member member_transition ->
      (* let target = event##target |. Js.Nullable.toOption |. Belt.Option.getExn  *)
      let target =
        room_member_displayname event
          ?user_id:(event##getStateKey () |. Js.Undefined.toOption)
          ()
      in
      member_transition_text sender target member_transition
  | PowerLevels ->
      (* TODO *)
      T.user_changed_the_power_levels {sender}
  | Name name ->
      T.user_changed_the_room_name {sender; name}
  | Topic topic ->
      T.user_changed_the_topic {sender; topic}
  | Avatar _ ->
      T.user_changed_the_room_avatar {sender}
  | PinnedEvents _pinned_events ->
      (* TODO *)
      T.user_changed_the_pinned_events {sender}
  | Encryption ->
      (* TODO *)
      T.user_has_configured_encryption {sender}
  | HistoryVisibility history_visibility ->
      history_visibility_text sender history_visibility
  | GuestAccess guest_access ->
      guest_access_text sender guest_access

let state_event_view event state_event =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  div
    [ class' "italic"
      (* ; Vdom.prop "innerHTML" @@ sanitize *)
      (*   @@ text' ] *)
    ; state_event_text event state_event
      |> Dompurify.sanitize |> Vdom.prop "innerHTML" ]
    []
