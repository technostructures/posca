[@@@uncurried ]
[@@@warning "-27-32-33-44"]
open Ts2ocaml
module UniffiByteArray = Uniffi_bindgen_react_native.Export.UniffiByteArray
module UniffiDuration = Uniffi_bindgen_react_native.Export.UniffiDuration
module RustBuffer = Uniffi_bindgen_react_native.Export.RustBuffer
module MediaRetentionPolicy =
  struct
    module AnonymousInterface8 =
      struct
        type nonrec t
        external get_maxCacheSize : t -> Js.bigint option = "maxCacheSize"
        [@@get ][@@return nullable]
        external set_maxCacheSize :
          t -> Js.bigint option -> unit = "maxCacheSize"[@@set ]
        external get_maxFileSize : t -> Js.bigint option = "maxFileSize"
        [@@get ][@@return nullable]
        external set_maxFileSize :
          t -> Js.bigint option -> unit = "maxFileSize"[@@set ]
        external get_lastAccessExpiry :
          t -> UniffiDuration.t option = "lastAccessExpiry"[@@get ][@@return
                                                                    nullable]
        external set_lastAccessExpiry :
          t -> UniffiDuration.t option -> unit = "lastAccessExpiry"[@@set ]
        external get_cleanupFrequency :
          t -> UniffiDuration.t option = "cleanupFrequency"[@@get ][@@return
                                                                    nullable]
        external set_cleanupFrequency :
          t -> UniffiDuration.t option -> unit = "cleanupFrequency"[@@set ]
        external make :
          ?maxCacheSize:((Js.bigint)[@ns.namedArgLoc ]) ->
            ?maxFileSize:((Js.bigint)[@ns.namedArgLoc ]) ->
              ?lastAccessExpiry:((UniffiDuration.t)[@ns.namedArgLoc ]) ->
                ?cleanupFrequency:((UniffiDuration.t)[@ns.namedArgLoc ]) -> t
            = ""[@@obj ]
      end
    type nonrec t = AnonymousInterface8.t
  end
module AnonymousInterface7 =
  struct
    type nonrec t
    external create :
      t ->
        partial:(((MediaRetentionPolicy.t Partial.t,
                    (MediaRetentionPolicy.t, never) Omit.t Required.t)
                    Intersection.t2)[@ns.namedArgLoc ])
          -> MediaRetentionPolicy.t = "create"[@@send ]
    external new' :
      t ->
        partial:(((MediaRetentionPolicy.t Partial.t,
                    (MediaRetentionPolicy.t, never) Omit.t Required.t)
                    Intersection.t2)[@ns.namedArgLoc ])
          -> MediaRetentionPolicy.t = "new"[@@send ]
    external defaults : t -> MediaRetentionPolicy.t Partial.t = "defaults"
    [@@send ]
    external make :
      create:(((MediaRetentionPolicy.t Partial.t,
                 (MediaRetentionPolicy.t, never) Omit.t Required.t)
                 Intersection.t2 -> MediaRetentionPolicy.t)[@ns.namedArgLoc ])
        ->
        new':(((MediaRetentionPolicy.t Partial.t,
                (MediaRetentionPolicy.t, never) Omit.t Required.t)
                Intersection.t2 -> MediaRetentionPolicy.t)[@ns.namedArgLoc ])
          ->
          defaults:((unit -> MediaRetentionPolicy.t Partial.t)[@ns.namedArgLoc
                                                                ])
            -> t = ""[@@obj ]
  end
module AnonymousInterface6 =
  struct
    type nonrec t
    external read :
      t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> MediaRetentionPolicy.t
        = "read"[@@send ]
    external write :
      t ->
        value:((MediaRetentionPolicy.t)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@send ]
    external allocationSize :
      t -> value:((MediaRetentionPolicy.t)[@ns.namedArgLoc ]) -> float =
        "allocationSize"[@@send ]
    external lift :
      t ->
        value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
          MediaRetentionPolicy.t = "lift"[@@send ]
    external lower :
      t ->
        value:((MediaRetentionPolicy.t)[@ns.namedArgLoc ]) ->
          UniffiByteArray.t = "lower"[@@send ]
  end
module EncryptionState =
  struct
    type nonrec t =
      | Encrypted [@as 0]
      | NotEncrypted [@as 1]
      | Unknown [@as 2]
    module Encrypted = struct type nonrec t = t end
    module NotEncrypted = struct type nonrec t = t end
    module Unknown = struct type nonrec t = t end
  end
module AnonymousInterface4 =
  struct
    type nonrec t
    external read :
      t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> EncryptionState.t =
        "read"[@@send ]
    external write :
      t ->
        value:((EncryptionState.t)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@send ]
    external allocationSize :
      t -> value:((EncryptionState.t)[@ns.namedArgLoc ]) -> float =
        "allocationSize"[@@send ]
    external lift :
      t -> value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> EncryptionState.t
        = "lift"[@@send ]
    external lower :
      t -> value:((EncryptionState.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t
        = "lower"[@@send ]
  end
module AnonymousInterface1 =
  struct
    module AnonymousInterface6 =
      struct
        type nonrec t
        external read :
          t ->
            from:((RustBuffer.t)[@ns.namedArgLoc ]) -> MediaRetentionPolicy.t
            = "read"[@@send ]
        external write :
          t ->
            value:((MediaRetentionPolicy.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@send ]
        external allocationSize :
          t -> value:((MediaRetentionPolicy.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
              MediaRetentionPolicy.t = "lift"[@@send ]
        external lower :
          t ->
            value:((MediaRetentionPolicy.t)[@ns.namedArgLoc ]) ->
              UniffiByteArray.t = "lower"[@@send ]
      end
    module AnonymousInterface4 =
      struct
        type nonrec t
        external read :
          t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> EncryptionState.t =
            "read"[@@send ]
        external write :
          t ->
            value:((EncryptionState.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@send ]
        external allocationSize :
          t -> value:((EncryptionState.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
              EncryptionState.t = "lift"[@@send ]
        external lower :
          t ->
            value:((EncryptionState.t)[@ns.namedArgLoc ]) ->
              UniffiByteArray.t = "lower"[@@send ]
      end
    type nonrec t
    external get_FfiConverterTypeEncryptionState :
      t -> AnonymousInterface4.t = "FfiConverterTypeEncryptionState"[@@get ]
    external set_FfiConverterTypeEncryptionState :
      t -> AnonymousInterface4.t -> unit = "FfiConverterTypeEncryptionState"
    [@@set ]
    external get_FfiConverterTypeMediaRetentionPolicy :
      t -> AnonymousInterface6.t = "FfiConverterTypeMediaRetentionPolicy"
    [@@get ]
    external set_FfiConverterTypeMediaRetentionPolicy :
      t -> AnonymousInterface6.t -> unit =
        "FfiConverterTypeMediaRetentionPolicy"[@@set ]
    external make :
      ffiConverterTypeEncryptionState:((AnonymousInterface4.t)[@ns.namedArgLoc
                                                                ])
        ->
        ffiConverterTypeMediaRetentionPolicy:((AnonymousInterface6.t)
          [@ns.namedArgLoc ]) -> t = ""[@@obj ]
  end
module AnonymousInterface2 =
  struct
    module AnonymousInterface6 =
      struct
        type nonrec t
        external read :
          t ->
            from:((RustBuffer.t)[@ns.namedArgLoc ]) -> MediaRetentionPolicy.t
            = "read"[@@send ]
        external write :
          t ->
            value:((MediaRetentionPolicy.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@send ]
        external allocationSize :
          t -> value:((MediaRetentionPolicy.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
              MediaRetentionPolicy.t = "lift"[@@send ]
        external lower :
          t ->
            value:((MediaRetentionPolicy.t)[@ns.namedArgLoc ]) ->
              UniffiByteArray.t = "lower"[@@send ]
      end
    module AnonymousInterface4 =
      struct
        type nonrec t
        external read :
          t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> EncryptionState.t =
            "read"[@@send ]
        external write :
          t ->
            value:((EncryptionState.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@send ]
        external allocationSize :
          t -> value:((EncryptionState.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
              EncryptionState.t = "lift"[@@send ]
        external lower :
          t ->
            value:((EncryptionState.t)[@ns.namedArgLoc ]) ->
              UniffiByteArray.t = "lower"[@@send ]
      end
    module AnonymousInterface1 =
      struct
        module AnonymousInterface6 =
          struct
            type nonrec t
            external read :
              t ->
                from:((RustBuffer.t)[@ns.namedArgLoc ]) ->
                  MediaRetentionPolicy.t = "read"[@@send ]
            external write :
              t ->
                value:((MediaRetentionPolicy.t)[@ns.namedArgLoc ]) ->
                  into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
            [@@send ]
            external allocationSize :
              t ->
                value:((MediaRetentionPolicy.t)[@ns.namedArgLoc ]) -> float =
                "allocationSize"[@@send ]
            external lift :
              t ->
                value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
                  MediaRetentionPolicy.t = "lift"[@@send ]
            external lower :
              t ->
                value:((MediaRetentionPolicy.t)[@ns.namedArgLoc ]) ->
                  UniffiByteArray.t = "lower"[@@send ]
          end
        module AnonymousInterface4 =
          struct
            type nonrec t
            external read :
              t ->
                from:((RustBuffer.t)[@ns.namedArgLoc ]) -> EncryptionState.t
                = "read"[@@send ]
            external write :
              t ->
                value:((EncryptionState.t)[@ns.namedArgLoc ]) ->
                  into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
            [@@send ]
            external allocationSize :
              t -> value:((EncryptionState.t)[@ns.namedArgLoc ]) -> float =
                "allocationSize"[@@send ]
            external lift :
              t ->
                value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
                  EncryptionState.t = "lift"[@@send ]
            external lower :
              t ->
                value:((EncryptionState.t)[@ns.namedArgLoc ]) ->
                  UniffiByteArray.t = "lower"[@@send ]
          end
        type nonrec t
        external get_FfiConverterTypeEncryptionState :
          t -> AnonymousInterface4.t = "FfiConverterTypeEncryptionState"
        [@@get ]
        external set_FfiConverterTypeEncryptionState :
          t -> AnonymousInterface4.t -> unit =
            "FfiConverterTypeEncryptionState"[@@set ]
        external get_FfiConverterTypeMediaRetentionPolicy :
          t -> AnonymousInterface6.t = "FfiConverterTypeMediaRetentionPolicy"
        [@@get ]
        external set_FfiConverterTypeMediaRetentionPolicy :
          t -> AnonymousInterface6.t -> unit =
            "FfiConverterTypeMediaRetentionPolicy"[@@set ]
        external make :
          ffiConverterTypeEncryptionState:((AnonymousInterface4.t)[@ns.namedArgLoc
                                                                    ])
            ->
            ffiConverterTypeMediaRetentionPolicy:((AnonymousInterface6.t)
              [@ns.namedArgLoc ]) -> t = ""[@@obj ]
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
external mediaRetentionPolicy :
  AnonymousInterface7.t Readonly.t = "MediaRetentionPolicy"[@@module
                                                             "matrix_sdk_base"]
[@@val ]
external uniffiEnsureInitialized : unit -> unit = "uniffiEnsureInitialized"
[@@module "matrix_sdk_base"]
external _default : AnonymousInterface2.t Readonly.t = "default"[@@module
                                                                  "matrix_sdk_base"]
[@@val ]
