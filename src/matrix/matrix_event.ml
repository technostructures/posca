type event_id = Matrix_sdk.Common.event_id

(* https://spec.matrix.org/latest/client-server-api/#mroommessage-msgtypes *)
(* TODO: this all assumes no encryption *)

type text_content = {body: string; formatted_body: string Js.Undefined.t}

module TextMessage = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = text_content
end)

type image_content =
  { body: string
  ; formatted_body: string Js.Undefined.t
  ; url: Matrix_sdk.Common.mxc_url }

module ImageMessage = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = image_content
end)

type thumbnail_info = {h: int; mimetype: string; size: int; w: int}

type video_info =
  { duration: int
  ; h: int
  ; mimetype: string
  ; size: int
  ; thumbnail_info: thumbnail_info
  ; thumbnail_url: Matrix_sdk.Common.mxc_url
  ; w: int }

type video_content =
  { body: string
  ; formatted_body: string Js.Undefined.t
  ; url: Matrix_sdk.Common.mxc_url
  ; info: video_info }

module VideoMessage = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = video_content
end)

type audio_content =
  { body: string
  ; formatted_body: string Js.Undefined.t
  ; url: Matrix_sdk.Common.mxc_url }

module AudioMessage = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = audio_content
end)

type canonical_alias_content = {alias: string; alt_aliases: string array}

module CanonicalAliasEvent = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = canonical_alias_content
end)

let extract_canonical_alias {alias; alt_aliases} = (alias, alt_aliases)

type join_rules =
  | Public
  | Invite
  | Knock
  | Restricted of string array
  | KnockRestricted of string array
  | Private

type allow_condition = {room_id: string}

type join_rules_content = {join_rule: string; allow: allow_condition array}

module JoinRulesEvent = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = join_rules_content
end)

let extract_allow_condition {room_id} = room_id

let extract_join_rules {join_rule; allow} =
  match join_rule with
  | "public" ->
      Public
  | "invite" ->
      Invite
  | "knock" ->
      Knock
  | "restricted" ->
      Restricted (Belt.Array.map allow extract_allow_condition)
  | "knock_restricted" ->
      KnockRestricted (Belt.Array.map allow extract_allow_condition)
  | "private" ->
      Private
  | _ ->
      failwith "unkown join rule"

(* type member_content ={alias: string; alt_aliases: string array} *)
(* module MemberEvent = Matrix_sdk.Client.MakeEventAccessors (struct *)
(*   type t = member_content *)
(* end) *)

(* type power_levels_content ={alias: string; alt_aliases: string array} *)
(* module PowerLevelsEvent = Matrix_sdk.Client.MakeEventAccessors (struct *)
(*   type t = power_levels_content *)
(* end) *)

type name_content = {name: string}

module NameEvent = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = name_content
end)

let extract_name {name} = name

type topic_content = {topic: string}

module TopicEvent = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = topic_content
end)

let extract_topic {topic} = topic

type avatar_content = {url: string}

module AvatarEvent = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = avatar_content
end)

let extract_avatar {url} = url

type pinned_events_content = {pinned: string array}

module PinnedEventsEvent = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = pinned_events_content
end)

let extract_pinned_events {pinned} = pinned

(* type encryption_content ={alias: string; alt_aliases: string array} *)
(* module EncryptionEvent = Matrix_sdk.Client.MakeEventAccessors (struct *)
(*   type t = encryption_content *)
(* end) *)

type history_visibility = Invited | Joined | Shared | WorldReadable

type history_visibility_content = {history_visibility: string}

module HistoryVisibilityEvent = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = history_visibility_content
end)

let extract_history_visibility {history_visibility} =
  match history_visibility with
  | "invited" ->
      Invited
  | "joined" ->
      Joined
  | "shared" ->
      Shared
  | "world_readable" ->
      WorldReadable
  | _ ->
      failwith "unknown history visibility"

type guest_access = CanJoin | Forbidden

type guest_access_content = {guest_access: string}

module GuestAccessEvent = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = guest_access_content
end)

let extract_guest_access {guest_access} =
  match guest_access with
  | "can_join" ->
      CanJoin
  | "forbidden" ->
      Forbidden
  | _ ->
      failwith "unknown guest access"

type member = Invite | Join | Knock | Leave | Ban

type member_content = {membership: string}

module MembershipEvent = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = member_content
end)

let extract_member {membership} =
  match membership with
  | "invite" ->
      Invite
  | "join" ->
      Join
  | "knock" ->
      Knock
  | "leave" ->
      Leave
  | "ban" ->
      Ban
  | _ ->
      failwith "unknown guest access"

type profile_change_content =
  {avatar_url: string Js.Undefined.t; displayname: string Js.Nullable.t}

module ProfileChangeEvent = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = profile_change_content
end)

(* type state_event_content = *)
(*   { membership: string *)
(*   ; displayname: string option [@mel.optional] *)
(*   ; avatar_url: string option [@mel.optional] *)
(*   ; topic: string option [@mel.optional] *)
(*   ; name: string option [@mel.optional] *)
(*   ; url: string option [@mel.optional] *)
(*   ; allow: string option [@mel.optional] *)
(*   ; join_rule: string option [@mel.optional] *)
(*   ; alias: string option [@mel.optional] *)
(*   ; guest_access: string option [@mel.optional] *)
(*   ; history_visibility: string option [@mel.optional] *)
(*   ; pinned: string array option [@mel.optional] *)
(*   ; reason: string option } *)
(* [@@deriving jsProperties] *)

(* type state_event = *)
(*   { content: state_event_content *)
(*   ; prev_content: state_event_content option [@mel.optional] *)
(*   ; message_type: string *)
(*   ; sender: string *)
(*   ; state_key: string } *)
(* [@@deriving jsProperties] *)

(* let is_state_event event = *)
(*   match event##getType () with *)
(*   | "m.room.member" *)
(*   | "m.room.topic" *)
(*   | "m.room.name" *)
(*   | "m.room.avatar" *)
(*   | "m.room.join_rules" *)
(*   | "m.room.encryption" *)
(*   | "m.room.create" *)
(*   | "m.room.history_visibility" *)
(*   | "m.room.guest_access" *)
(*   | "m.room.pinned_events" *)
(*   | "m.room.canonical_alias" -> *)
(*       true *)
(*   | _ -> *)
(*       false *)

(* module StateEventMessage = Matrix_sdk.Client.MakeEventAccessors (struct *)
(*   type t = state_event_content *)
(* end) *)

(* TODO: uncomment and implement all message types *)
type message =
  | Redacted
  | Text of text_content
  | Image of image_content
  | Video of video_content
  | Audio of audio_content
(* | Emote of body *)
(* | Notice of body *)
(* | File of ... *)
(* | Location of ... *)

type member_transition =
  | Joined
  | Left
  | Banned of string (* TODO: reason *)
  | Knocked
  | ReKnocked
  | Invited of string
  | RejectedInvite
  | WithdrewInvite of string (* TODO: reason *)
  | ChangedDisplayName of string
  | RemovedDisplayName (* TODO: old display name *)
  | ChangedAvatar
  | RemovedAvatar
  | Kicked of string
  | KickedAndBanned of string
  | Unbanned of string
  | AcceptedKnock of string
  | DeniedKnock of string
  | RetractedKnock
  | NoChange

let profile_change event =
  let prev_content = ProfileChangeEvent.get_prev_content event in
  let next_content = ProfileChangeEvent.get_content event in
  if prev_content.displayname <> next_content.displayname then
    match Js.Nullable.toOption next_content.displayname with
    | Some display_name ->
        ChangedDisplayName display_name
    | None ->
        RemovedDisplayName
  else if prev_content.avatar_url <> next_content.avatar_url then
    match Js.Undefined.toOption next_content.avatar_url with
    | Some _avatar ->
        ChangedAvatar
    | None ->
        RemovedAvatar
  else NoChange

let member_transition event previous_membership next_membership =
  let sender = event##getSender () in
  let state_key = event##getStateKey () |> Js.Undefined.getExn in
  match (previous_membership, next_membership) with
  | Invite, Invite ->
      NoChange
  | Invite, Join ->
      Joined
  | Invite, Leave when sender = state_key ->
      RejectedInvite
  | Invite, Leave ->
      WithdrewInvite state_key
  | Invite, Ban ->
      Banned state_key
  | Invite, Knock ->
      ReKnocked
  | Join, Invite ->
      failwith "must never happen"
  | Join, Join ->
      profile_change event
  | Join, Leave when sender = state_key ->
      Left
  | Join, Leave ->
      Kicked state_key
  | Join, Ban ->
      KickedAndBanned state_key
  | Join, Knock ->
      failwith "must never happen"
  | Leave, Invite ->
      Invited state_key
  | Leave, Join ->
      Joined
  | Leave, Leave ->
      NoChange
  | Leave, Ban ->
      Banned state_key
  | Leave, Knock ->
      Knocked
  | Ban, Invite ->
      failwith "must never happen"
  | Ban, Join ->
      failwith "must never happen"
  | Ban, Leave ->
      Unbanned state_key
  | Ban, Ban ->
      NoChange
  | Ban, Knock ->
      failwith "must never happen"
  | Knock, Invite ->
      AcceptedKnock state_key
  | Knock, Join ->
      failwith "must never happen"
  | Knock, Leave when sender = state_key ->
      RetractedKnock
  | Knock, Leave ->
      DeniedKnock state_key
  | Knock, Ban ->
      Banned state_key
  | Knock, Knock ->
      NoChange

type state_event =
  | CanonicalAlias of canonical_alias_content
  | Create
  | JoinRules of join_rules
  | Member of member_transition
  | PowerLevels (* TODO *)
  | Name of string (* TODO: removal *)
  | Topic of string (* TODO: rich topic, removal *)
  | Avatar of string (* TODO: avatar info, removal *)
  | PinnedEvents of string array
  | Encryption
  | HistoryVisibility of history_visibility
  | GuestAccess of guest_access

let member_transition_view sender = function
  | Joined ->
      T.user_joined_the_room {sender}
  | Left ->
      T.user_left_the_room {sender}
  | Banned user_id ->
      T.user_banned_target {sender; target= user_id}
  | Knocked ->
      T.user_knocked {sender}
  | ReKnocked ->
      T.user_re_knocked {sender}
  | Invited user_id ->
      T.user_invited_target {sender; target= user_id}
  | RejectedInvite ->
      T.user_rejected_the_invitation {sender}
  | WithdrewInvite user_id ->
      T.user_withdrew_invitation_target {sender; target= user_id}
  | ChangedDisplayName display_name ->
      T.user_changed_display_name {sender; display_name}
  | RemovedDisplayName ->
      T.user_removed_display_name {sender}
  | ChangedAvatar ->
      T.user_changed_avatar {sender}
  | RemovedAvatar ->
      T.user_removed_avatar {sender}
  | Kicked user_id ->
      T.user_kicked_target {sender; target= user_id}
  | KickedAndBanned user_id ->
      T.user_kicked_and_banned_target {sender; target= user_id}
  | Unbanned user_id ->
      T.user_unbanned_target {sender; target= user_id}
  | AcceptedKnock user_id ->
      T.user_accepted_knock_target {sender; target= user_id}
  | DeniedKnock user_id ->
      T.user_denied_knock_target {sender; target= user_id}
  | RetractedKnock ->
      T.user_retracted_knock {sender}
  | NoChange ->
      "TODO"

let join_rules_view sender = function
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

let history_visibility_view sender = function
  | Shared ->
      T.user_made_history_visibility_shared {sender}
  | Invited ->
      T.user_made_history_visibility_invited {sender}
  | Joined ->
      T.user_made_history_visibility_joined {sender}
  | WorldReadable ->
      T.user_made_history_visibility_world_readable {sender}

let guest_access_view sender = function
  | CanJoin ->
      T.user_has_allowed_guest_access {sender}
  | Forbidden ->
      T.user_has_prevented_guest_access {sender}

let state_event_view event state_event =
  let bold_html str = "<b>" ^ str ^ "</b>" in
  let sender =
    ( match event##sender |> Js.Nullable.toOption with
    | None ->
        "TODO"
    | Some sender ->
        sender##rawDisplayName )
    |> bold_html
  in
  match state_event with
  | CanonicalAlias _canonical_alias_content ->
      (* TODO *)
      T.user_changed_the_addresses {sender}
  | Create ->
      T.user_created_the_room {sender}
  | JoinRules join_rules ->
      join_rules_view sender join_rules
  | Member member_transition ->
      member_transition_view sender member_transition
  | PowerLevels ->
      (* TODO *)
      T.user_changed_the_power_levels {sender}
  | Name name ->
      T.user_changed_the_room_name {sender; room_name= name}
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
      history_visibility_view sender history_visibility
  | GuestAccess guest_access ->
      guest_access_view sender guest_access

(* https://spec.matrix.org/latest/client-server-api/#room-events *)
type parsed_event = Message of message | StateEvent of state_event | Redaction

let parse_message event =
  (* if is_state_event event then *)
  (*   StateEventOld *)
  (*     { content= StateEventMessage.get_content event *)
  (*     ; prev_content= *)
  (*         StateEventMessage.get_prev_content_opt event |> Js.Nullable.toOption *)
  (*     ; sender= event##getSender () *)
  (*     ; message_type= event##getType () *)
  (*     ; state_key= StateEventMessage.get_state_key event } *)
  if event##isRedacted () then Redacted
  else
    let content = event##getContent () in
    match Js.Dict.get content "msgtype" with
    | None ->
        Text (TextMessage.get_content event)
    | Some "m.text" ->
        Text (TextMessage.get_content event)
    | Some "m.image" ->
        Image (ImageMessage.get_content event)
    | Some "m.video" ->
        Video (VideoMessage.get_content event)
    | Some "m.audio" ->
        Audio (AudioMessage.get_content event)
    (* | Some "m.emote" -> *)
    (* | Some "m.notice" -> *)
    (* | Some "m.file" -> *)
    (* | Some "m.audio" -> *)
    (* | Some "m.location" -> *)
    | Some _ ->
        Text (TextMessage.get_content event)

let parse_event event =
  match event##getType () with
  | "m.room.message" ->
      Message (parse_message event)
  | "m.room.redaction" ->
      Redaction
  | "m.room.canonical_alias" ->
      StateEvent (CanonicalAlias (CanonicalAliasEvent.get_content event))
  | "m.room.create" ->
      StateEvent Create
  | "m.room.join_rules" ->
      StateEvent
        (JoinRules (JoinRulesEvent.get_content event |> extract_join_rules))
  | "m.room.member" ->
      let previous_membership =
        MembershipEvent.get_prev_content event |> extract_member
      in
      let next_membership =
        MembershipEvent.get_content event |> extract_member
      in
      StateEvent
        (Member (member_transition event previous_membership next_membership))
  | "m.room.power_levels" ->
      StateEvent PowerLevels
  | "m.room.name" ->
      StateEvent (Name (NameEvent.get_content event |> extract_name))
  | "m.room.topic" ->
      StateEvent (Topic (TopicEvent.get_content event |> extract_topic))
  | "m.room.avatar" ->
      StateEvent (Avatar (AvatarEvent.get_content event |> extract_avatar))
  | "m.room.pinned_events" ->
      StateEvent
        (PinnedEvents
           (PinnedEventsEvent.get_content event |> extract_pinned_events) )
  | "m.room.encryption" ->
      StateEvent Encryption
  | "m.room.history_visibility" ->
      StateEvent
        (HistoryVisibility
           ( HistoryVisibilityEvent.get_content event
           |> extract_history_visibility ) )
  | "m.room.guest_access" ->
      StateEvent
        (GuestAccess (GuestAccessEvent.get_content event |> extract_guest_access)
        )
  | _ ->
      failwith "unknown event"

module TypeState = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = < _type: string > Js.t
end)

module IdState = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = < id: Matrix_sdk.Common.room_id > Js.t
end)

module SpaceParentState = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = < canonical: bool ; via: string array > Js.t
end)

module SpaceChildState = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = < suggested: bool ; via: string array > Js.t
end)

module SpaceRelationState = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = < via: string array > Js.t
end)

module MemberEvent = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = < membership: string > Js.t
end)

(* https://github.com/matrix-org/matrix-spec-proposals/blob/kegan/msc/threading/proposals/2836-threading.md *)

type thread_message_relationship = {rel_type: string; event_id: string}

type thread_message_in_reply_to = {event_id: string}

type thread_message_relates_to =
  { event_id: Matrix_sdk.Common.event_id
  ; is_falling_back: bool (* ; key: string Js.Undefined.t *)
  ; in_reply_to: thread_message_in_reply_to [@mel.as "m.in_reply_to"]
  ; rel_type: string }

type thread_message_content =
  { body: string
  ; msgtype: string
  ; format: string option [@mel.optional]
  ; formatted_body: string option [@mel.optional]
  ; relates_to: thread_message_relates_to option
        [@mel.as "m.relates_to"] [@mel.optional] }
[@@deriving jsProperties]

module ThreadMessage = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = thread_message_content
end)

type rich_reply_in_reply_to = {event_id: string}

type rich_reply_relates_to =
  {in_reply_to: rich_reply_in_reply_to [@mel.as "m.in_reply_to"]}

type rich_reply_message_content =
  { body: string
  ; msgtype: string
  ; format: string option [@mel.optional]
  ; formatted_body: string option [@mel.optional]
  ; relates_to: rich_reply_relates_to option
        [@mel.as "m.relates_to"] [@mel.optional] }
[@@deriving jsProperties]

module RichReplyMessage = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = rich_reply_message_content
end)

type reaction_relates_to = {event_id: event_id; rel_type: string; key: string}

type reaction_content =
  {relates_to: reaction_relates_to [@mel.as "m.relates_to"]}

module ReactionMessage = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = reaction_content
end)
