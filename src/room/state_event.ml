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
