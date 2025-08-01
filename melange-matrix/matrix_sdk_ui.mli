[@@@uncurried ]
[@@@warning "-27-32-33-44"]
open Ts2ocaml
module UniffiByteArray = Uniffi_bindgen_react_native.Export.UniffiByteArray
module RustBuffer = Uniffi_bindgen_react_native.Export.RustBuffer
module rec AnonymousInterface1:
  sig
    module rec AnonymousInterface4:
      sig
        type nonrec t
        external read :
          t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> EventItemOrigin.t =
            "read"[@@send ]
        external write :
          t ->
            value:((EventItemOrigin.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@send ]
        external allocationSize :
          t -> value:((EventItemOrigin.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
              EventItemOrigin.t = "lift"[@@send ]
        external lower :
          t ->
            value:((EventItemOrigin.t)[@ns.namedArgLoc ]) ->
              UniffiByteArray.t = "lower"[@@send ]
      end
    and AnonymousInterface6:
      sig
        type nonrec t
        external read :
          t ->
            from:((RustBuffer.t)[@ns.namedArgLoc ]) ->
              RoomPinnedEventsChange.t = "read"[@@send ]
        external write :
          t ->
            value:((RoomPinnedEventsChange.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@send ]
        external allocationSize :
          t -> value:((RoomPinnedEventsChange.t)[@ns.namedArgLoc ]) -> float
            = "allocationSize"[@@send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
              RoomPinnedEventsChange.t = "lift"[@@send ]
        external lower :
          t ->
            value:((RoomPinnedEventsChange.t)[@ns.namedArgLoc ]) ->
              UniffiByteArray.t = "lower"[@@send ]
      end
    type nonrec t
    external get_FfiConverterTypeEventItemOrigin :
      t -> AnonymousInterface4.t = "FfiConverterTypeEventItemOrigin"[@@get ]
    external set_FfiConverterTypeEventItemOrigin :
      t -> AnonymousInterface4.t -> unit = "FfiConverterTypeEventItemOrigin"
    [@@set ]
    external get_FfiConverterTypeRoomPinnedEventsChange :
      t -> AnonymousInterface6.t = "FfiConverterTypeRoomPinnedEventsChange"
    [@@get ]
    external set_FfiConverterTypeRoomPinnedEventsChange :
      t -> AnonymousInterface6.t -> unit =
        "FfiConverterTypeRoomPinnedEventsChange"[@@set ]
    external make :
      ffiConverterTypeEventItemOrigin:((AnonymousInterface4.t)[@ns.namedArgLoc
                                                                ])
        ->
        ffiConverterTypeRoomPinnedEventsChange:((AnonymousInterface6.t)
          [@ns.namedArgLoc ]) -> t = ""[@@obj ]
  end
and AnonymousInterface2:
  sig
    module rec AnonymousInterface1:
      sig
        module rec AnonymousInterface4:
          sig
            type nonrec t
            external read :
              t ->
                from:((RustBuffer.t)[@ns.namedArgLoc ]) -> EventItemOrigin.t
                = "read"[@@send ]
            external write :
              t ->
                value:((EventItemOrigin.t)[@ns.namedArgLoc ]) ->
                  into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
            [@@send ]
            external allocationSize :
              t -> value:((EventItemOrigin.t)[@ns.namedArgLoc ]) -> float =
                "allocationSize"[@@send ]
            external lift :
              t ->
                value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
                  EventItemOrigin.t = "lift"[@@send ]
            external lower :
              t ->
                value:((EventItemOrigin.t)[@ns.namedArgLoc ]) ->
                  UniffiByteArray.t = "lower"[@@send ]
          end
        and AnonymousInterface6:
          sig
            type nonrec t
            external read :
              t ->
                from:((RustBuffer.t)[@ns.namedArgLoc ]) ->
                  RoomPinnedEventsChange.t = "read"[@@send ]
            external write :
              t ->
                value:((RoomPinnedEventsChange.t)[@ns.namedArgLoc ]) ->
                  into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
            [@@send ]
            external allocationSize :
              t ->
                value:((RoomPinnedEventsChange.t)[@ns.namedArgLoc ]) -> float
                = "allocationSize"[@@send ]
            external lift :
              t ->
                value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
                  RoomPinnedEventsChange.t = "lift"[@@send ]
            external lower :
              t ->
                value:((RoomPinnedEventsChange.t)[@ns.namedArgLoc ]) ->
                  UniffiByteArray.t = "lower"[@@send ]
          end
        type nonrec t
        external get_FfiConverterTypeEventItemOrigin :
          t -> AnonymousInterface4.t = "FfiConverterTypeEventItemOrigin"
        [@@get ]
        external set_FfiConverterTypeEventItemOrigin :
          t -> AnonymousInterface4.t -> unit =
            "FfiConverterTypeEventItemOrigin"[@@set ]
        external get_FfiConverterTypeRoomPinnedEventsChange :
          t -> AnonymousInterface6.t =
            "FfiConverterTypeRoomPinnedEventsChange"[@@get ]
        external set_FfiConverterTypeRoomPinnedEventsChange :
          t -> AnonymousInterface6.t -> unit =
            "FfiConverterTypeRoomPinnedEventsChange"[@@set ]
        external make :
          ffiConverterTypeEventItemOrigin:((AnonymousInterface4.t)[@ns.namedArgLoc
                                                                    ])
            ->
            ffiConverterTypeRoomPinnedEventsChange:((AnonymousInterface6.t)
              [@ns.namedArgLoc ]) -> t = ""[@@obj ]
      end
    and AnonymousInterface4:
      sig
        type nonrec t
        external read :
          t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> EventItemOrigin.t =
            "read"[@@send ]
        external write :
          t ->
            value:((EventItemOrigin.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@send ]
        external allocationSize :
          t -> value:((EventItemOrigin.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
              EventItemOrigin.t = "lift"[@@send ]
        external lower :
          t ->
            value:((EventItemOrigin.t)[@ns.namedArgLoc ]) ->
              UniffiByteArray.t = "lower"[@@send ]
      end
    and AnonymousInterface6:
      sig
        type nonrec t
        external read :
          t ->
            from:((RustBuffer.t)[@ns.namedArgLoc ]) ->
              RoomPinnedEventsChange.t = "read"[@@send ]
        external write :
          t ->
            value:((RoomPinnedEventsChange.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@send ]
        external allocationSize :
          t -> value:((RoomPinnedEventsChange.t)[@ns.namedArgLoc ]) -> float
            = "allocationSize"[@@send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
              RoomPinnedEventsChange.t = "lift"[@@send ]
        external lower :
          t ->
            value:((RoomPinnedEventsChange.t)[@ns.namedArgLoc ]) ->
              UniffiByteArray.t = "lower"[@@send ]
      end
    type nonrec t
    external initialize : t -> unit = "initialize"[@@send ]
    external get_converters : t -> AnonymousInterface1.t = "converters"
    [@@get ]
    external set_converters :
      t -> AnonymousInterface1.t -> unit = "converters"[@@set ]
    external make :
      initialize:((unit -> unit)[@ns.namedArgLoc ]) ->
        converters:((AnonymousInterface1.t)[@ns.namedArgLoc ]) -> t = ""
    [@@obj ]
  end
and AnonymousInterface4:
  sig
    type nonrec t
    external read :
      t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> EventItemOrigin.t =
        "read"[@@send ]
    external write :
      t ->
        value:((EventItemOrigin.t)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@send ]
    external allocationSize :
      t -> value:((EventItemOrigin.t)[@ns.namedArgLoc ]) -> float =
        "allocationSize"[@@send ]
    external lift :
      t -> value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> EventItemOrigin.t
        = "lift"[@@send ]
    external lower :
      t -> value:((EventItemOrigin.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t
        = "lower"[@@send ]
  end
and AnonymousInterface6:
  sig
    type nonrec t
    external read :
      t ->
        from:((RustBuffer.t)[@ns.namedArgLoc ]) -> RoomPinnedEventsChange.t =
        "read"[@@send ]
    external write :
      t ->
        value:((RoomPinnedEventsChange.t)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@send ]
    external allocationSize :
      t -> value:((RoomPinnedEventsChange.t)[@ns.namedArgLoc ]) -> float =
        "allocationSize"[@@send ]
    external lift :
      t ->
        value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
          RoomPinnedEventsChange.t = "lift"[@@send ]
    external lower :
      t ->
        value:((RoomPinnedEventsChange.t)[@ns.namedArgLoc ]) ->
          UniffiByteArray.t = "lower"[@@send ]
  end
and EventItemOrigin:
  sig
    type nonrec t =
      | Local [@as 0]
      | Sync [@as 1]
      | Pagination [@as 2]
      | Cache [@as 3]
    module Local : sig type nonrec t = t end
    module Sync : sig type nonrec t = t end
    module Pagination : sig type nonrec t = t end
    module Cache : sig type nonrec t = t end
  end
and RoomPinnedEventsChange:
  sig
    type nonrec t =
      | Added [@as 0]
      | Removed [@as 1]
      | Changed [@as 2]
    module Added : sig type nonrec t = t end
    module Removed : sig type nonrec t = t end
    module Changed : sig type nonrec t = t end
  end
external uniffiEnsureInitialized : unit -> unit = "uniffiEnsureInitialized"
[@@module "matrix_sdk_ui"][@@val ]
external _default : AnonymousInterface2.t Readonly.t = "default"[@@module
                                                                  "matrix_sdk_ui"]
[@@val ]
