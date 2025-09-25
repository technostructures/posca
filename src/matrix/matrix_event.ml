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

type state_event =
  | CanonicalAlias of canonical_alias_content
  | Create (* TODO *)
  | JoinRules of join_rules
  | Member (* TODO *)
  | PowerLevels (* TODO *)
  | Name of string
  | Topic of string (* TODO: rich topic *)
  | Avatar of string (* TODO: avatar info *)
  | PinnedEvents of string array
  | Encryption
  | HistoryVisibility of history_visibility
  | GuestAccess of guest_access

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
      (* StateEvent (Create (CreateEvent.get_content event)) *)
      StateEvent Create
  | "m.room.join_rules" ->
      StateEvent
        (JoinRules (JoinRulesEvent.get_content event |> extract_join_rules))
  | "m.room.member" ->
      StateEvent Member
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
