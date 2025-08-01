[@@@uncurried ]
[@@@warning "-27-32-33-44"]
open Ts2ocaml
module UniffiByteArray = Uniffi_bindgen_react_native.Export.UniffiByteArray
module UniffiRustArcPtr = Uniffi_bindgen_react_native.Export.UniffiRustArcPtr
module UnsafeMutableRawPointer =
Uniffi_bindgen_react_native.Export.UnsafeMutableRawPointer
module FfiConverterObject =
Uniffi_bindgen_react_native.Export.FfiConverterObject
module RustBuffer = Uniffi_bindgen_react_native.Export.RustBuffer
module UniffiAbstractObject =
Uniffi_bindgen_react_native.Export.UniffiAbstractObject
module rec AnonymousInterface1:
  sig
    module rec AnonymousInterface20:
      sig
        type nonrec t
        external read :
          t ->
            from:((RustBuffer.t)[@ns.namedArgLoc ]) ->
              BackupDownloadStrategy.t = "read"[@@mel.send ]
        external write :
          t ->
            value:((BackupDownloadStrategy.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@mel.send ]
        external allocationSize :
          t -> value:((BackupDownloadStrategy.t)[@ns.namedArgLoc ]) -> float
            = "allocationSize"[@@mel.send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
              BackupDownloadStrategy.t = "lift"[@@mel.send ]
        external lower :
          t ->
            value:((BackupDownloadStrategy.t)[@ns.namedArgLoc ]) ->
              UniffiByteArray.t = "lower"[@@mel.send ]
      end
    and AnonymousInterface22:
      sig
        type nonrec t
        external read :
          t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> PaginatorState.t =
            "read"[@@mel.send ]
        external write :
          t ->
            value:((PaginatorState.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@mel.send ]
        external allocationSize :
          t -> value:((PaginatorState.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@mel.send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> PaginatorState.t
            = "lift"[@@mel.send ]
        external lower :
          t ->
            value:((PaginatorState.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t
            = "lower"[@@mel.send ]
      end
    and AnonymousInterface24:
      sig
        type nonrec t
        external read :
          t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> RoomMemberRole.t =
            "read"[@@mel.send ]
        external write :
          t ->
            value:((RoomMemberRole.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@mel.send ]
        external allocationSize :
          t -> value:((RoomMemberRole.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@mel.send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> RoomMemberRole.t
            = "lift"[@@mel.send ]
        external lower :
          t ->
            value:((RoomMemberRole.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t
            = "lower"[@@mel.send ]
      end
    and AnonymousInterface26:
      sig
        type nonrec t
        external read :
          t ->
            from:((RustBuffer.t)[@ns.namedArgLoc ]) -> RoomPaginationStatus.t
            = "read"[@@mel.send ]
        external write :
          t ->
            value:((RoomPaginationStatus.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@mel.send ]
        external allocationSize :
          t -> value:((RoomPaginationStatus.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@mel.send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
              RoomPaginationStatus.t = "lift"[@@mel.send ]
        external lower :
          t ->
            value:((RoomPaginationStatus.t)[@ns.namedArgLoc ]) ->
              UniffiByteArray.t = "lower"[@@mel.send ]
      end
    and AnonymousInterface28:
      sig
        type nonrec t
        external read :
          t ->
            from:((RustBuffer.t)[@ns.namedArgLoc ]) ->
              RoomPowerLevelChanges.t = "read"[@@mel.send ]
        external write :
          t ->
            value:((RoomPowerLevelChanges.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@mel.send ]
        external allocationSize :
          t -> value:((RoomPowerLevelChanges.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@mel.send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
              RoomPowerLevelChanges.t = "lift"[@@mel.send ]
        external lower :
          t ->
            value:((RoomPowerLevelChanges.t)[@ns.namedArgLoc ]) ->
              UniffiByteArray.t = "lower"[@@mel.send ]
      end
    type nonrec t
    external get_FfiConverterTypeBackupDownloadStrategy :
      t -> AnonymousInterface20.t = "FfiConverterTypeBackupDownloadStrategy"
    [@@get ]
    external set_FfiConverterTypeBackupDownloadStrategy :
      t -> AnonymousInterface20.t -> unit =
        "FfiConverterTypeBackupDownloadStrategy"[@@set ]
    external get_FfiConverterTypeOAuthAuthorizationData :
      t -> OAuthAuthorizationDataInterface.t FfiConverterObject.t =
        "FfiConverterTypeOAuthAuthorizationData"[@@get ]
    external set_FfiConverterTypeOAuthAuthorizationData :
      t -> OAuthAuthorizationDataInterface.t FfiConverterObject.t -> unit =
        "FfiConverterTypeOAuthAuthorizationData"[@@set ]
    external get_FfiConverterTypePaginatorState :
      t -> AnonymousInterface22.t = "FfiConverterTypePaginatorState"[@@get ]
    external set_FfiConverterTypePaginatorState :
      t -> AnonymousInterface22.t -> unit = "FfiConverterTypePaginatorState"
    [@@set ]
    external get_FfiConverterTypeRoomMemberRole :
      t -> AnonymousInterface24.t = "FfiConverterTypeRoomMemberRole"[@@get ]
    external set_FfiConverterTypeRoomMemberRole :
      t -> AnonymousInterface24.t -> unit = "FfiConverterTypeRoomMemberRole"
    [@@set ]
    external get_FfiConverterTypeRoomPaginationStatus :
      t -> AnonymousInterface26.t = "FfiConverterTypeRoomPaginationStatus"
    [@@get ]
    external set_FfiConverterTypeRoomPaginationStatus :
      t -> AnonymousInterface26.t -> unit =
        "FfiConverterTypeRoomPaginationStatus"[@@set ]
    external get_FfiConverterTypeRoomPowerLevelChanges :
      t -> AnonymousInterface28.t = "FfiConverterTypeRoomPowerLevelChanges"
    [@@get ]
    external set_FfiConverterTypeRoomPowerLevelChanges :
      t -> AnonymousInterface28.t -> unit =
        "FfiConverterTypeRoomPowerLevelChanges"[@@set ]
    external make :
      ffiConverterTypeBackupDownloadStrategy:((AnonymousInterface20.t)
        [@ns.namedArgLoc ]) ->
        ffiConverterTypeOAuthAuthorizationData:((OAuthAuthorizationDataInterface.t
                                                   FfiConverterObject.t)
          [@ns.namedArgLoc ]) ->
          ffiConverterTypePaginatorState:((AnonymousInterface22.t)[@ns.namedArgLoc
                                                                    ])
            ->
            ffiConverterTypeRoomMemberRole:((AnonymousInterface24.t)[@ns.namedArgLoc
                                                                    ])
              ->
              ffiConverterTypeRoomPaginationStatus:((AnonymousInterface26.t)
                [@ns.namedArgLoc ]) ->
                ffiConverterTypeRoomPowerLevelChanges:((AnonymousInterface28.t)
                  [@ns.namedArgLoc ]) -> t = ""[@@obj ]
  end
and AnonymousInterface16:
  sig
    module AnonymousInterface3 :
    sig
      type nonrec t
      external get_hitTimelineStart : t -> bool = "hitTimelineStart"[@@get ]
      external set_hitTimelineStart : t -> bool -> unit = "hitTimelineStart"
      [@@set ]
      external make : hitTimelineStart:((bool)[@ns.namedArgLoc ]) -> t = ""
      [@@obj ]
    end
    type nonrec t
    external tag : t -> RoomPaginationStatus_Tags.Idle.t = "tag"[@@get ]
    external inner : t -> AnonymousInterface3.t Readonly.t = "inner"[@@get ]
    external make :
      tag:((RoomPaginationStatus_Tags.Idle.t)[@ns.namedArgLoc ]) ->
        inner:((AnonymousInterface3.t Readonly.t)[@ns.namedArgLoc ]) -> t =
        ""[@@obj ]
  end
and AnonymousInterface18:
  sig
    type nonrec t
    external tag : t -> RoomPaginationStatus_Tags.Paginating.t = "tag"
    [@@get ]
    external make :
      tag:((RoomPaginationStatus_Tags.Paginating.t)[@ns.namedArgLoc ]) -> t =
        ""[@@obj ]
  end
and AnonymousInterface20:
  sig
    type nonrec t
    external read :
      t ->
        from:((RustBuffer.t)[@ns.namedArgLoc ]) -> BackupDownloadStrategy.t =
        "read"[@@mel.send ]
    external write :
      t ->
        value:((BackupDownloadStrategy.t)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@mel.send ]
    external allocationSize :
      t -> value:((BackupDownloadStrategy.t)[@ns.namedArgLoc ]) -> float =
        "allocationSize"[@@mel.send ]
    external lift :
      t ->
        value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
          BackupDownloadStrategy.t = "lift"[@@mel.send ]
    external lower :
      t ->
        value:((BackupDownloadStrategy.t)[@ns.namedArgLoc ]) ->
          UniffiByteArray.t = "lower"[@@mel.send ]
  end
and AnonymousInterface22:
  sig
    type nonrec t
    external read :
      t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> PaginatorState.t =
        "read"[@@mel.send ]
    external write :
      t ->
        value:((PaginatorState.t)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@mel.send ]
    external allocationSize :
      t -> value:((PaginatorState.t)[@ns.namedArgLoc ]) -> float =
        "allocationSize"[@@mel.send ]
    external lift :
      t -> value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> PaginatorState.t
        = "lift"[@@mel.send ]
    external lower :
      t -> value:((PaginatorState.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t
        = "lower"[@@mel.send ]
  end
and AnonymousInterface24:
  sig
    type nonrec t
    external read :
      t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> RoomMemberRole.t =
        "read"[@@mel.send ]
    external write :
      t ->
        value:((RoomMemberRole.t)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@mel.send ]
    external allocationSize :
      t -> value:((RoomMemberRole.t)[@ns.namedArgLoc ]) -> float =
        "allocationSize"[@@mel.send ]
    external lift :
      t -> value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> RoomMemberRole.t
        = "lift"[@@mel.send ]
    external lower :
      t -> value:((RoomMemberRole.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t
        = "lower"[@@mel.send ]
  end
and AnonymousInterface26:
  sig
    type nonrec t
    external read :
      t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> RoomPaginationStatus.t
        = "read"[@@mel.send ]
    external write :
      t ->
        value:((RoomPaginationStatus.t)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@mel.send ]
    external allocationSize :
      t -> value:((RoomPaginationStatus.t)[@ns.namedArgLoc ]) -> float =
        "allocationSize"[@@mel.send ]
    external lift :
      t ->
        value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
          RoomPaginationStatus.t = "lift"[@@mel.send ]
    external lower :
      t ->
        value:((RoomPaginationStatus.t)[@ns.namedArgLoc ]) ->
          UniffiByteArray.t = "lower"[@@mel.send ]
  end
and AnonymousInterface28:
  sig
    type nonrec t
    external read :
      t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> RoomPowerLevelChanges.t
        = "read"[@@mel.send ]
    external write :
      t ->
        value:((RoomPowerLevelChanges.t)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@mel.send ]
    external allocationSize :
      t -> value:((RoomPowerLevelChanges.t)[@ns.namedArgLoc ]) -> float =
        "allocationSize"[@@mel.send ]
    external lift :
      t ->
        value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
          RoomPowerLevelChanges.t = "lift"[@@mel.send ]
    external lower :
      t ->
        value:((RoomPowerLevelChanges.t)[@ns.namedArgLoc ]) ->
          UniffiByteArray.t = "lower"[@@mel.send ]
  end
and AnonymousInterface3:
  sig
    type nonrec t
    external get_hitTimelineStart : t -> bool = "hitTimelineStart"[@@get ]
    external set_hitTimelineStart : t -> bool -> unit = "hitTimelineStart"
    [@@set ]
    external make : hitTimelineStart:((bool)[@ns.namedArgLoc ]) -> t = ""
    [@@obj ]
  end
and AnonymousInterface30:
  sig
    module AnonymousInterface18 :
    sig
      type nonrec t
      external tag : t -> RoomPaginationStatus_Tags.Paginating.t = "tag"
      [@@get ]
      external make :
        tag:((RoomPaginationStatus_Tags.Paginating.t)[@ns.namedArgLoc ]) -> t
          = ""[@@obj ]
    end
    type nonrec t
    val make : t -> AnonymousInterface18.t
    external new' : t -> AnonymousInterface18.t = "new"[@@mel.send ]
    external instanceOf :
      t -> obj:((any)[@ns.namedArgLoc ]) -> bool = "instanceOf"[@@mel.send ]
  end
and AnonymousInterface32:
  sig
    module rec AnonymousInterface16:
      sig
        module AnonymousInterface3 :
        sig
          type nonrec t
          external get_hitTimelineStart : t -> bool = "hitTimelineStart"
          [@@get ]
          external set_hitTimelineStart :
            t -> bool -> unit = "hitTimelineStart"[@@set ]
          external make :
            hitTimelineStart:((bool)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
        end
        type nonrec t
        external tag : t -> RoomPaginationStatus_Tags.Idle.t = "tag"[@@get ]
        external inner : t -> AnonymousInterface3.t Readonly.t = "inner"
        [@@get ]
        external make :
          tag:((RoomPaginationStatus_Tags.Idle.t)[@ns.namedArgLoc ]) ->
            inner:((AnonymousInterface3.t Readonly.t)[@ns.namedArgLoc ]) -> t
            = ""[@@obj ]
      end
    and AnonymousInterface3:
      sig
        type nonrec t
        external get_hitTimelineStart : t -> bool = "hitTimelineStart"
        [@@get ]
        external set_hitTimelineStart :
          t -> bool -> unit = "hitTimelineStart"[@@set ]
        external make : hitTimelineStart:((bool)[@ns.namedArgLoc ]) -> t = ""
        [@@obj ]
      end
    and AnonymousInterface55:
      sig
        type nonrec t
        external get_hitTimelineStart : t -> bool = "hitTimelineStart"
        [@@get ]
        external set_hitTimelineStart :
          t -> bool -> unit = "hitTimelineStart"[@@set ]
        external make : hitTimelineStart:((bool)[@ns.namedArgLoc ]) -> t = ""
        [@@obj ]
      end
    type nonrec t
    val make :
      t ->
        inner:((AnonymousInterface55.t)[@ns.namedArgLoc ]) ->
          AnonymousInterface16.t
    external new' :
      t ->
        inner:((AnonymousInterface55.t)[@ns.namedArgLoc ]) ->
          AnonymousInterface16.t = "new"[@@mel.send ]
    external instanceOf :
      t -> obj:((any)[@ns.namedArgLoc ]) -> bool = "instanceOf"[@@mel.send ]
  end
and AnonymousInterface4:
  sig
    module rec AnonymousInterface1:
      sig
        module rec AnonymousInterface20:
          sig
            type nonrec t
            external read :
              t ->
                from:((RustBuffer.t)[@ns.namedArgLoc ]) ->
                  BackupDownloadStrategy.t = "read"[@@mel.send ]
            external write :
              t ->
                value:((BackupDownloadStrategy.t)[@ns.namedArgLoc ]) ->
                  into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
            [@@mel.send ]
            external allocationSize :
              t ->
                value:((BackupDownloadStrategy.t)[@ns.namedArgLoc ]) -> float
                = "allocationSize"[@@mel.send ]
            external lift :
              t ->
                value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
                  BackupDownloadStrategy.t = "lift"[@@mel.send ]
            external lower :
              t ->
                value:((BackupDownloadStrategy.t)[@ns.namedArgLoc ]) ->
                  UniffiByteArray.t = "lower"[@@mel.send ]
          end
        and AnonymousInterface22:
          sig
            type nonrec t
            external read :
              t ->
                from:((RustBuffer.t)[@ns.namedArgLoc ]) -> PaginatorState.t =
                "read"[@@mel.send ]
            external write :
              t ->
                value:((PaginatorState.t)[@ns.namedArgLoc ]) ->
                  into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
            [@@mel.send ]
            external allocationSize :
              t -> value:((PaginatorState.t)[@ns.namedArgLoc ]) -> float =
                "allocationSize"[@@mel.send ]
            external lift :
              t ->
                value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
                  PaginatorState.t = "lift"[@@mel.send ]
            external lower :
              t ->
                value:((PaginatorState.t)[@ns.namedArgLoc ]) ->
                  UniffiByteArray.t = "lower"[@@mel.send ]
          end
        and AnonymousInterface24:
          sig
            type nonrec t
            external read :
              t ->
                from:((RustBuffer.t)[@ns.namedArgLoc ]) -> RoomMemberRole.t =
                "read"[@@mel.send ]
            external write :
              t ->
                value:((RoomMemberRole.t)[@ns.namedArgLoc ]) ->
                  into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
            [@@mel.send ]
            external allocationSize :
              t -> value:((RoomMemberRole.t)[@ns.namedArgLoc ]) -> float =
                "allocationSize"[@@mel.send ]
            external lift :
              t ->
                value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
                  RoomMemberRole.t = "lift"[@@mel.send ]
            external lower :
              t ->
                value:((RoomMemberRole.t)[@ns.namedArgLoc ]) ->
                  UniffiByteArray.t = "lower"[@@mel.send ]
          end
        and AnonymousInterface26:
          sig
            type nonrec t
            external read :
              t ->
                from:((RustBuffer.t)[@ns.namedArgLoc ]) ->
                  RoomPaginationStatus.t = "read"[@@mel.send ]
            external write :
              t ->
                value:((RoomPaginationStatus.t)[@ns.namedArgLoc ]) ->
                  into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
            [@@mel.send ]
            external allocationSize :
              t ->
                value:((RoomPaginationStatus.t)[@ns.namedArgLoc ]) -> float =
                "allocationSize"[@@mel.send ]
            external lift :
              t ->
                value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
                  RoomPaginationStatus.t = "lift"[@@mel.send ]
            external lower :
              t ->
                value:((RoomPaginationStatus.t)[@ns.namedArgLoc ]) ->
                  UniffiByteArray.t = "lower"[@@mel.send ]
          end
        and AnonymousInterface28:
          sig
            type nonrec t
            external read :
              t ->
                from:((RustBuffer.t)[@ns.namedArgLoc ]) ->
                  RoomPowerLevelChanges.t = "read"[@@mel.send ]
            external write :
              t ->
                value:((RoomPowerLevelChanges.t)[@ns.namedArgLoc ]) ->
                  into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
            [@@mel.send ]
            external allocationSize :
              t ->
                value:((RoomPowerLevelChanges.t)[@ns.namedArgLoc ]) -> float
                = "allocationSize"[@@mel.send ]
            external lift :
              t ->
                value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
                  RoomPowerLevelChanges.t = "lift"[@@mel.send ]
            external lower :
              t ->
                value:((RoomPowerLevelChanges.t)[@ns.namedArgLoc ]) ->
                  UniffiByteArray.t = "lower"[@@mel.send ]
          end
        type nonrec t
        external get_FfiConverterTypeBackupDownloadStrategy :
          t -> AnonymousInterface20.t =
            "FfiConverterTypeBackupDownloadStrategy"[@@get ]
        external set_FfiConverterTypeBackupDownloadStrategy :
          t -> AnonymousInterface20.t -> unit =
            "FfiConverterTypeBackupDownloadStrategy"[@@set ]
        external get_FfiConverterTypeOAuthAuthorizationData :
          t -> OAuthAuthorizationDataInterface.t FfiConverterObject.t =
            "FfiConverterTypeOAuthAuthorizationData"[@@get ]
        external set_FfiConverterTypeOAuthAuthorizationData :
          t ->
            OAuthAuthorizationDataInterface.t FfiConverterObject.t -> unit =
            "FfiConverterTypeOAuthAuthorizationData"[@@set ]
        external get_FfiConverterTypePaginatorState :
          t -> AnonymousInterface22.t = "FfiConverterTypePaginatorState"
        [@@get ]
        external set_FfiConverterTypePaginatorState :
          t -> AnonymousInterface22.t -> unit =
            "FfiConverterTypePaginatorState"[@@set ]
        external get_FfiConverterTypeRoomMemberRole :
          t -> AnonymousInterface24.t = "FfiConverterTypeRoomMemberRole"
        [@@get ]
        external set_FfiConverterTypeRoomMemberRole :
          t -> AnonymousInterface24.t -> unit =
            "FfiConverterTypeRoomMemberRole"[@@set ]
        external get_FfiConverterTypeRoomPaginationStatus :
          t -> AnonymousInterface26.t =
            "FfiConverterTypeRoomPaginationStatus"[@@get ]
        external set_FfiConverterTypeRoomPaginationStatus :
          t -> AnonymousInterface26.t -> unit =
            "FfiConverterTypeRoomPaginationStatus"[@@set ]
        external get_FfiConverterTypeRoomPowerLevelChanges :
          t -> AnonymousInterface28.t =
            "FfiConverterTypeRoomPowerLevelChanges"[@@get ]
        external set_FfiConverterTypeRoomPowerLevelChanges :
          t -> AnonymousInterface28.t -> unit =
            "FfiConverterTypeRoomPowerLevelChanges"[@@set ]
        external make :
          ffiConverterTypeBackupDownloadStrategy:((AnonymousInterface20.t)
            [@ns.namedArgLoc ]) ->
            ffiConverterTypeOAuthAuthorizationData:((OAuthAuthorizationDataInterface.t
                                                       FfiConverterObject.t)
              [@ns.namedArgLoc ]) ->
              ffiConverterTypePaginatorState:((AnonymousInterface22.t)
                [@ns.namedArgLoc ]) ->
                ffiConverterTypeRoomMemberRole:((AnonymousInterface24.t)
                  [@ns.namedArgLoc ]) ->
                  ffiConverterTypeRoomPaginationStatus:((AnonymousInterface26.t)
                    [@ns.namedArgLoc ]) ->
                    ffiConverterTypeRoomPowerLevelChanges:((AnonymousInterface28.t)
                      [@ns.namedArgLoc ]) -> t = ""[@@obj ]
      end
    and AnonymousInterface20:
      sig
        type nonrec t
        external read :
          t ->
            from:((RustBuffer.t)[@ns.namedArgLoc ]) ->
              BackupDownloadStrategy.t = "read"[@@mel.send ]
        external write :
          t ->
            value:((BackupDownloadStrategy.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@mel.send ]
        external allocationSize :
          t -> value:((BackupDownloadStrategy.t)[@ns.namedArgLoc ]) -> float
            = "allocationSize"[@@mel.send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
              BackupDownloadStrategy.t = "lift"[@@mel.send ]
        external lower :
          t ->
            value:((BackupDownloadStrategy.t)[@ns.namedArgLoc ]) ->
              UniffiByteArray.t = "lower"[@@mel.send ]
      end
    and AnonymousInterface22:
      sig
        type nonrec t
        external read :
          t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> PaginatorState.t =
            "read"[@@mel.send ]
        external write :
          t ->
            value:((PaginatorState.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@mel.send ]
        external allocationSize :
          t -> value:((PaginatorState.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@mel.send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> PaginatorState.t
            = "lift"[@@mel.send ]
        external lower :
          t ->
            value:((PaginatorState.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t
            = "lower"[@@mel.send ]
      end
    and AnonymousInterface24:
      sig
        type nonrec t
        external read :
          t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> RoomMemberRole.t =
            "read"[@@mel.send ]
        external write :
          t ->
            value:((RoomMemberRole.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@mel.send ]
        external allocationSize :
          t -> value:((RoomMemberRole.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@mel.send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> RoomMemberRole.t
            = "lift"[@@mel.send ]
        external lower :
          t ->
            value:((RoomMemberRole.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t
            = "lower"[@@mel.send ]
      end
    and AnonymousInterface26:
      sig
        type nonrec t
        external read :
          t ->
            from:((RustBuffer.t)[@ns.namedArgLoc ]) -> RoomPaginationStatus.t
            = "read"[@@mel.send ]
        external write :
          t ->
            value:((RoomPaginationStatus.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@mel.send ]
        external allocationSize :
          t -> value:((RoomPaginationStatus.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@mel.send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
              RoomPaginationStatus.t = "lift"[@@mel.send ]
        external lower :
          t ->
            value:((RoomPaginationStatus.t)[@ns.namedArgLoc ]) ->
              UniffiByteArray.t = "lower"[@@mel.send ]
      end
    and AnonymousInterface28:
      sig
        type nonrec t
        external read :
          t ->
            from:((RustBuffer.t)[@ns.namedArgLoc ]) ->
              RoomPowerLevelChanges.t = "read"[@@mel.send ]
        external write :
          t ->
            value:((RoomPowerLevelChanges.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@mel.send ]
        external allocationSize :
          t -> value:((RoomPowerLevelChanges.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@mel.send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
              RoomPowerLevelChanges.t = "lift"[@@mel.send ]
        external lower :
          t ->
            value:((RoomPowerLevelChanges.t)[@ns.namedArgLoc ]) ->
              UniffiByteArray.t = "lower"[@@mel.send ]
      end
    type nonrec t
    external initialize : t -> unit = "initialize"[@@mel.send ]
    external get_converters : t -> AnonymousInterface1.t = "converters"
    [@@get ]
    external set_converters :
      t -> AnonymousInterface1.t -> unit = "converters"[@@set ]
    external make :
      initialize:((unit -> unit)[@ns.namedArgLoc ]) ->
        converters:((AnonymousInterface1.t)[@ns.namedArgLoc ]) -> t = ""
    [@@obj ]
  end
and AnonymousInterface5:
  sig
    module rec AnonymousInterface16:
      sig
        module AnonymousInterface3 :
        sig
          type nonrec t
          external get_hitTimelineStart : t -> bool = "hitTimelineStart"
          [@@get ]
          external set_hitTimelineStart :
            t -> bool -> unit = "hitTimelineStart"[@@set ]
          external make :
            hitTimelineStart:((bool)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
        end
        type nonrec t
        external tag : t -> RoomPaginationStatus_Tags.Idle.t = "tag"[@@get ]
        external inner : t -> AnonymousInterface3.t Readonly.t = "inner"
        [@@get ]
        external make :
          tag:((RoomPaginationStatus_Tags.Idle.t)[@ns.namedArgLoc ]) ->
            inner:((AnonymousInterface3.t Readonly.t)[@ns.namedArgLoc ]) -> t
            = ""[@@obj ]
      end
    and AnonymousInterface18:
      sig
        type nonrec t
        external tag : t -> RoomPaginationStatus_Tags.Paginating.t = "tag"
        [@@get ]
        external make :
          tag:((RoomPaginationStatus_Tags.Paginating.t)[@ns.namedArgLoc ]) ->
            t = ""[@@obj ]
      end
    and AnonymousInterface3:
      sig
        type nonrec t
        external get_hitTimelineStart : t -> bool = "hitTimelineStart"
        [@@get ]
        external set_hitTimelineStart :
          t -> bool -> unit = "hitTimelineStart"[@@set ]
        external make : hitTimelineStart:((bool)[@ns.namedArgLoc ]) -> t = ""
        [@@obj ]
      end
    and AnonymousInterface30:
      sig
        module AnonymousInterface18 :
        sig
          type nonrec t
          external tag : t -> RoomPaginationStatus_Tags.Paginating.t = "tag"
          [@@get ]
          external make :
            tag:((RoomPaginationStatus_Tags.Paginating.t)[@ns.namedArgLoc ])
              -> t = ""[@@obj ]
        end
        type nonrec t
        val make : t -> AnonymousInterface18.t
        external new' : t -> AnonymousInterface18.t = "new"[@@mel.send ]
        external instanceOf :
          t -> obj:((any)[@ns.namedArgLoc ]) -> bool = "instanceOf"[@@mel.send ]
      end
    and AnonymousInterface32:
      sig
        module rec AnonymousInterface16:
          sig
            module AnonymousInterface3 :
            sig
              type nonrec t
              external get_hitTimelineStart : t -> bool = "hitTimelineStart"
              [@@get ]
              external set_hitTimelineStart :
                t -> bool -> unit = "hitTimelineStart"[@@set ]
              external make :
                hitTimelineStart:((bool)[@ns.namedArgLoc ]) -> t = ""
              [@@obj ]
            end
            type nonrec t
            external tag : t -> RoomPaginationStatus_Tags.Idle.t = "tag"
            [@@get ]
            external inner : t -> AnonymousInterface3.t Readonly.t = "inner"
            [@@get ]
            external make :
              tag:((RoomPaginationStatus_Tags.Idle.t)[@ns.namedArgLoc ]) ->
                inner:((AnonymousInterface3.t Readonly.t)[@ns.namedArgLoc ])
                  -> t = ""[@@obj ]
          end
        and AnonymousInterface3:
          sig
            type nonrec t
            external get_hitTimelineStart : t -> bool = "hitTimelineStart"
            [@@get ]
            external set_hitTimelineStart :
              t -> bool -> unit = "hitTimelineStart"[@@set ]
            external make :
              hitTimelineStart:((bool)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
          end
        and AnonymousInterface55:
          sig
            type nonrec t
            external get_hitTimelineStart : t -> bool = "hitTimelineStart"
            [@@get ]
            external set_hitTimelineStart :
              t -> bool -> unit = "hitTimelineStart"[@@set ]
            external make :
              hitTimelineStart:((bool)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
          end
        type nonrec t
        val make :
          t ->
            inner:((AnonymousInterface55.t)[@ns.namedArgLoc ]) ->
              AnonymousInterface16.t
        external new' :
          t ->
            inner:((AnonymousInterface55.t)[@ns.namedArgLoc ]) ->
              AnonymousInterface16.t = "new"[@@mel.send ]
        external instanceOf :
          t -> obj:((any)[@ns.namedArgLoc ]) -> bool = "instanceOf"[@@mel.send ]
      end
    and AnonymousInterface55:
      sig
        type nonrec t
        external get_hitTimelineStart : t -> bool = "hitTimelineStart"
        [@@get ]
        external set_hitTimelineStart :
          t -> bool -> unit = "hitTimelineStart"[@@set ]
        external make : hitTimelineStart:((bool)[@ns.namedArgLoc ]) -> t = ""
        [@@obj ]
      end
    type nonrec t
    external instanceOf :
      t -> obj:((any)[@ns.namedArgLoc ]) -> bool = "instanceOf"[@@mel.send ]
    external get_Idle : t -> AnonymousInterface32.t = "Idle"[@@get ]
    external set_Idle : t -> AnonymousInterface32.t -> unit = "Idle"[@@set ]
    external get_Paginating : t -> AnonymousInterface30.t = "Paginating"
    [@@get ]
    external set_Paginating :
      t -> AnonymousInterface30.t -> unit = "Paginating"[@@set ]
    external make :
      instanceOf:((any -> bool)[@ns.namedArgLoc ]) ->
        idle:((AnonymousInterface32.t)[@ns.namedArgLoc ]) ->
          paginating:((AnonymousInterface30.t)[@ns.namedArgLoc ]) -> t = ""
    [@@obj ]
  end
and AnonymousInterface52:
  sig
    type nonrec t
    external create :
      t ->
        partial:(((RoomPowerLevelChanges.t Partial.t,
                    (RoomPowerLevelChanges.t,
                      [ `ban  | `eventsDefault  | `invite  | `kick 
                      | `redact  | `roomAvatar  | `roomName  | `roomTopic 
                      | `stateDefault  | `usersDefault ]) Omit.t Required.t)
                    Intersection.t2)[@ns.namedArgLoc ])
          -> RoomPowerLevelChanges.t = "create"[@@mel.send ]
    external new' :
      t ->
        partial:(((RoomPowerLevelChanges.t Partial.t,
                    (RoomPowerLevelChanges.t,
                      [ `ban  | `eventsDefault  | `invite  | `kick 
                      | `redact  | `roomAvatar  | `roomName  | `roomTopic 
                      | `stateDefault  | `usersDefault ]) Omit.t Required.t)
                    Intersection.t2)[@ns.namedArgLoc ])
          -> RoomPowerLevelChanges.t = "new"[@@mel.send ]
    external defaults : t -> RoomPowerLevelChanges.t Partial.t = "defaults"
    [@@mel.send ]
    external make :
      create:(((RoomPowerLevelChanges.t Partial.t,
                 (RoomPowerLevelChanges.t,
                   [ `ban  | `eventsDefault  | `invite  | `kick  | `redact 
                   | `roomAvatar  | `roomName  | `roomTopic  | `stateDefault 
                   | `usersDefault ]) Omit.t Required.t)
                 Intersection.t2 -> RoomPowerLevelChanges.t)[@ns.namedArgLoc
                                                              ])
        ->
        new':(((RoomPowerLevelChanges.t Partial.t,
                (RoomPowerLevelChanges.t,
                  [ `ban  | `eventsDefault  | `invite  | `kick  | `redact 
                  | `roomAvatar  | `roomName  | `roomTopic  | `stateDefault 
                  | `usersDefault ]) Omit.t Required.t)
                Intersection.t2 -> RoomPowerLevelChanges.t)[@ns.namedArgLoc ])
          ->
          defaults:((unit -> RoomPowerLevelChanges.t Partial.t)[@ns.namedArgLoc
                                                                 ])
            -> t = ""[@@obj ]
  end
and AnonymousInterface55:
  sig
    type nonrec t
    external get_hitTimelineStart : t -> bool = "hitTimelineStart"[@@get ]
    external set_hitTimelineStart : t -> bool -> unit = "hitTimelineStart"
    [@@set ]
    external make : hitTimelineStart:((bool)[@ns.namedArgLoc ]) -> t = ""
    [@@obj ]
  end
and BackupDownloadStrategy:
  sig
    type nonrec t =
      | OneShot [@as 0]
      | AfterDecryptionFailure [@as 1]
      | Manual [@as 2]
    module OneShot : sig type nonrec t = t end
    module AfterDecryptionFailure : sig type nonrec t = t end
    module Manual : sig type nonrec t = t end
  end
and OAuthAuthorizationData:
  sig
    type nonrec t =
      [ `OAuthAuthorizationData  | `OAuthAuthorizationDataInterface ] intf
    type nonrec tags =
      [ `OAuthAuthorizationData  | `OAuthAuthorizationDataInterface ]
    type nonrec 'tags this =
      'tags intf constraint 'tags = [> `OAuthAuthorizationData ]
    external make : unit -> t = "OAuthAuthorizationData"[@@mel.new ][@@mel.module
                                                                  "matrix_sdk"]
    external loginUrl : 'tags this -> string = "loginUrl"[@@mel.send ]
    external uniffiDestroy : 'tags this -> unit = "uniffiDestroy"[@@mel.send ]
    external instanceOf : any -> bool = "instanceOf"[@@mel.module "matrix_sdk"]
    [@@scope "OAuthAuthorizationData"][@@val ]
    external castFrom : 'tags this -> t = "%identity"
    external asUniffiAbstractObject :
      t -> UniffiAbstractObject.t = "%identity"
    external asOAuthAuthorizationDataInterface :
      t -> OAuthAuthorizationDataInterface.t = "%identity"
  end
and OAuthAuthorizationDataInterface:
  sig
    type nonrec t = [ `OAuthAuthorizationDataInterface ] intf
    type nonrec tags = [ `OAuthAuthorizationDataInterface ]
    type nonrec 'tags this =
      'tags intf constraint 'tags = [> `OAuthAuthorizationDataInterface ]
    external loginUrl : 'tags this -> string = "loginUrl"[@@mel.send ]
    external castFrom : 'tags this -> t = "%identity"
  end
and PaginatorState:
  sig
    type nonrec t =
      | Initial [@as 0]
      | FetchingTargetEvent [@as 1]
      | Idle [@as 2]
      | Paginating [@as 3]
    module Initial : sig type nonrec t = t end
    module FetchingTargetEvent : sig type nonrec t = t end
    module Idle : sig type nonrec t = t end
    module Paginating : sig type nonrec t = t end
  end
and QrCodeLoginError:
  sig
    module rec AnonymousInterface10:
      sig
        type nonrec t
        external tag : t -> QrCodeLoginError_Tags.SecretImport.t = "tag"
        [@@get ]
        external get_name : t -> string = "name"[@@get ]
        external set_name : t -> string -> unit = "name"[@@set ]
        external get_message : t -> string = "message"[@@get ]
        external set_message : t -> string -> unit = "message"[@@set ]
        external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                   nullable]
        external set_stack : t -> string option -> unit = "stack"[@@set ]
        external make :
          tag:((QrCodeLoginError_Tags.SecretImport.t)[@ns.namedArgLoc ]) ->
            name:((string)[@ns.namedArgLoc ]) ->
              message:((string)[@ns.namedArgLoc ]) ->
                ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
      end
    and AnonymousInterface11:
      sig
        type nonrec t
        external tag : t -> QrCodeLoginError_Tags.SecureChannel.t = "tag"
        [@@get ]
        external get_name : t -> string = "name"[@@get ]
        external set_name : t -> string -> unit = "name"[@@set ]
        external get_message : t -> string = "message"[@@get ]
        external set_message : t -> string -> unit = "message"[@@set ]
        external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                   nullable]
        external set_stack : t -> string option -> unit = "stack"[@@set ]
        external make :
          tag:((QrCodeLoginError_Tags.SecureChannel.t)[@ns.namedArgLoc ]) ->
            name:((string)[@ns.namedArgLoc ]) ->
              message:((string)[@ns.namedArgLoc ]) ->
                ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
      end
    and AnonymousInterface12:
      sig
        type nonrec t
        external tag : t -> QrCodeLoginError_Tags.SessionTokens.t = "tag"
        [@@get ]
        external get_name : t -> string = "name"[@@get ]
        external set_name : t -> string -> unit = "name"[@@set ]
        external get_message : t -> string = "message"[@@get ]
        external set_message : t -> string -> unit = "message"[@@set ]
        external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                   nullable]
        external set_stack : t -> string option -> unit = "stack"[@@set ]
        external make :
          tag:((QrCodeLoginError_Tags.SessionTokens.t)[@ns.namedArgLoc ]) ->
            name:((string)[@ns.namedArgLoc ]) ->
              message:((string)[@ns.namedArgLoc ]) ->
                ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
      end
    and AnonymousInterface13:
      sig
        type nonrec t
        external tag : t -> QrCodeLoginError_Tags.UnexpectedMessage.t = "tag"
        [@@get ]
        external get_name : t -> string = "name"[@@get ]
        external set_name : t -> string -> unit = "name"[@@set ]
        external get_message : t -> string = "message"[@@get ]
        external set_message : t -> string -> unit = "message"[@@set ]
        external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                   nullable]
        external set_stack : t -> string option -> unit = "stack"[@@set ]
        external make :
          tag:((QrCodeLoginError_Tags.UnexpectedMessage.t)[@ns.namedArgLoc ])
            ->
            name:((string)[@ns.namedArgLoc ]) ->
              message:((string)[@ns.namedArgLoc ]) ->
                ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
      end
    and AnonymousInterface14:
      sig
        type nonrec t
        external tag : t -> QrCodeLoginError_Tags.UserIdDiscovery.t = "tag"
        [@@get ]
        external get_name : t -> string = "name"[@@get ]
        external set_name : t -> string -> unit = "name"[@@set ]
        external get_message : t -> string = "message"[@@get ]
        external set_message : t -> string -> unit = "message"[@@set ]
        external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                   nullable]
        external set_stack : t -> string option -> unit = "stack"[@@set ]
        external make :
          tag:((QrCodeLoginError_Tags.UserIdDiscovery.t)[@ns.namedArgLoc ])
            ->
            name:((string)[@ns.namedArgLoc ]) ->
              message:((string)[@ns.namedArgLoc ]) ->
                ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
      end
    and AnonymousInterface34:
      sig
        module AnonymousInterface6 :
        sig
          type nonrec t
          external tag :
            t -> QrCodeLoginError_Tags.CrossProcessRefreshLock.t = "tag"
          [@@get ]
          external get_name : t -> string = "name"[@@get ]
          external set_name : t -> string -> unit = "name"[@@set ]
          external get_message : t -> string = "message"[@@get ]
          external set_message : t -> string -> unit = "message"[@@set ]
          external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                    nullable]
          external set_stack : t -> string option -> unit = "stack"[@@set ]
          external make :
            tag:((QrCodeLoginError_Tags.CrossProcessRefreshLock.t)[@ns.namedArgLoc
                                                                    ])
              ->
              name:((string)[@ns.namedArgLoc ]) ->
                message:((string)[@ns.namedArgLoc ]) ->
                  ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
        end
        type nonrec t
        val make :
          t -> message:((string)[@ns.namedArgLoc ]) -> AnonymousInterface6.t
        external instanceOf :
          t -> e:((any)[@ns.namedArgLoc ]) -> bool = "instanceOf"[@@mel.send ]
        external captureStackTrace :
          t ->
            targetObject:((object')[@ns.namedArgLoc ]) ->
              ?constructorOpt:((function')[@ns.namedArgLoc ]) -> unit =
            "captureStackTrace"[@@mel.send ]
        external prepareStackTrace :
          t ->
            err:((Js.Exn.t)[@ns.namedArgLoc ]) ->
              stackTraces:((string array)[@ns.namedArgLoc ]) ->
                any = "prepareStackTrace"[@@mel.send ]
        external get_stackTraceLimit : t -> float = "stackTraceLimit"
        [@@get ]
        external set_stackTraceLimit : t -> float -> unit = "stackTraceLimit"
        [@@set ]
      end
    and AnonymousInterface36:
      sig
        module AnonymousInterface7 :
        sig
          type nonrec t
          external tag : t -> QrCodeLoginError_Tags.DeviceKeyUpload.t = "tag"
          [@@get ]
          external get_name : t -> string = "name"[@@get ]
          external set_name : t -> string -> unit = "name"[@@set ]
          external get_message : t -> string = "message"[@@get ]
          external set_message : t -> string -> unit = "message"[@@set ]
          external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                    nullable]
          external set_stack : t -> string option -> unit = "stack"[@@set ]
          external make :
            tag:((QrCodeLoginError_Tags.DeviceKeyUpload.t)[@ns.namedArgLoc ])
              ->
              name:((string)[@ns.namedArgLoc ]) ->
                message:((string)[@ns.namedArgLoc ]) ->
                  ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
        end
        type nonrec t
        val make :
          t -> message:((string)[@ns.namedArgLoc ]) -> AnonymousInterface7.t
        external instanceOf :
          t -> e:((any)[@ns.namedArgLoc ]) -> bool = "instanceOf"[@@mel.send ]
        external captureStackTrace :
          t ->
            targetObject:((object')[@ns.namedArgLoc ]) ->
              ?constructorOpt:((function')[@ns.namedArgLoc ]) -> unit =
            "captureStackTrace"[@@mel.send ]
        external prepareStackTrace :
          t ->
            err:((Js.Exn.t)[@ns.namedArgLoc ]) ->
              stackTraces:((string array)[@ns.namedArgLoc ]) ->
                any = "prepareStackTrace"[@@mel.send ]
        external get_stackTraceLimit : t -> float = "stackTraceLimit"
        [@@get ]
        external set_stackTraceLimit : t -> float -> unit = "stackTraceLimit"
        [@@set ]
      end
    and AnonymousInterface38:
      sig
        module AnonymousInterface8 :
        sig
          type nonrec t
          external tag : t -> QrCodeLoginError_Tags.LoginFailure.t = "tag"
          [@@get ]
          external get_name : t -> string = "name"[@@get ]
          external set_name : t -> string -> unit = "name"[@@set ]
          external get_message : t -> string = "message"[@@get ]
          external set_message : t -> string -> unit = "message"[@@set ]
          external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                    nullable]
          external set_stack : t -> string option -> unit = "stack"[@@set ]
          external make :
            tag:((QrCodeLoginError_Tags.LoginFailure.t)[@ns.namedArgLoc ]) ->
              name:((string)[@ns.namedArgLoc ]) ->
                message:((string)[@ns.namedArgLoc ]) ->
                  ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
        end
        type nonrec t
        val make :
          t -> message:((string)[@ns.namedArgLoc ]) -> AnonymousInterface8.t
        external instanceOf :
          t -> e:((any)[@ns.namedArgLoc ]) -> bool = "instanceOf"[@@mel.send ]
        external captureStackTrace :
          t ->
            targetObject:((object')[@ns.namedArgLoc ]) ->
              ?constructorOpt:((function')[@ns.namedArgLoc ]) -> unit =
            "captureStackTrace"[@@mel.send ]
        external prepareStackTrace :
          t ->
            err:((Js.Exn.t)[@ns.namedArgLoc ]) ->
              stackTraces:((string array)[@ns.namedArgLoc ]) ->
                any = "prepareStackTrace"[@@mel.send ]
        external get_stackTraceLimit : t -> float = "stackTraceLimit"
        [@@get ]
        external set_stackTraceLimit : t -> float -> unit = "stackTraceLimit"
        [@@set ]
      end
    and AnonymousInterface40:
      sig
        module AnonymousInterface9 :
        sig
          type nonrec t
          external tag : t -> QrCodeLoginError_Tags.OAuth.t = "tag"[@@get ]
          external get_name : t -> string = "name"[@@get ]
          external set_name : t -> string -> unit = "name"[@@set ]
          external get_message : t -> string = "message"[@@get ]
          external set_message : t -> string -> unit = "message"[@@set ]
          external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                    nullable]
          external set_stack : t -> string option -> unit = "stack"[@@set ]
          external make :
            tag:((QrCodeLoginError_Tags.OAuth.t)[@ns.namedArgLoc ]) ->
              name:((string)[@ns.namedArgLoc ]) ->
                message:((string)[@ns.namedArgLoc ]) ->
                  ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
        end
        type nonrec t
        val make :
          t -> message:((string)[@ns.namedArgLoc ]) -> AnonymousInterface9.t
        external instanceOf :
          t -> e:((any)[@ns.namedArgLoc ]) -> bool = "instanceOf"[@@mel.send ]
        external captureStackTrace :
          t ->
            targetObject:((object')[@ns.namedArgLoc ]) ->
              ?constructorOpt:((function')[@ns.namedArgLoc ]) -> unit =
            "captureStackTrace"[@@mel.send ]
        external prepareStackTrace :
          t ->
            err:((Js.Exn.t)[@ns.namedArgLoc ]) ->
              stackTraces:((string array)[@ns.namedArgLoc ]) ->
                any = "prepareStackTrace"[@@mel.send ]
        external get_stackTraceLimit : t -> float = "stackTraceLimit"
        [@@get ]
        external set_stackTraceLimit : t -> float -> unit = "stackTraceLimit"
        [@@set ]
      end
    and AnonymousInterface42:
      sig
        module AnonymousInterface10 :
        sig
          type nonrec t
          external tag : t -> QrCodeLoginError_Tags.SecretImport.t = "tag"
          [@@get ]
          external get_name : t -> string = "name"[@@get ]
          external set_name : t -> string -> unit = "name"[@@set ]
          external get_message : t -> string = "message"[@@get ]
          external set_message : t -> string -> unit = "message"[@@set ]
          external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                    nullable]
          external set_stack : t -> string option -> unit = "stack"[@@set ]
          external make :
            tag:((QrCodeLoginError_Tags.SecretImport.t)[@ns.namedArgLoc ]) ->
              name:((string)[@ns.namedArgLoc ]) ->
                message:((string)[@ns.namedArgLoc ]) ->
                  ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
        end
        type nonrec t
        val make :
          t -> message:((string)[@ns.namedArgLoc ]) -> AnonymousInterface10.t
        external instanceOf :
          t -> e:((any)[@ns.namedArgLoc ]) -> bool = "instanceOf"[@@mel.send ]
        external captureStackTrace :
          t ->
            targetObject:((object')[@ns.namedArgLoc ]) ->
              ?constructorOpt:((function')[@ns.namedArgLoc ]) -> unit =
            "captureStackTrace"[@@mel.send ]
        external prepareStackTrace :
          t ->
            err:((Js.Exn.t)[@ns.namedArgLoc ]) ->
              stackTraces:((string array)[@ns.namedArgLoc ]) ->
                any = "prepareStackTrace"[@@mel.send ]
        external get_stackTraceLimit : t -> float = "stackTraceLimit"
        [@@get ]
        external set_stackTraceLimit : t -> float -> unit = "stackTraceLimit"
        [@@set ]
      end
    and AnonymousInterface44:
      sig
        module AnonymousInterface11 :
        sig
          type nonrec t
          external tag : t -> QrCodeLoginError_Tags.SecureChannel.t = "tag"
          [@@get ]
          external get_name : t -> string = "name"[@@get ]
          external set_name : t -> string -> unit = "name"[@@set ]
          external get_message : t -> string = "message"[@@get ]
          external set_message : t -> string -> unit = "message"[@@set ]
          external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                    nullable]
          external set_stack : t -> string option -> unit = "stack"[@@set ]
          external make :
            tag:((QrCodeLoginError_Tags.SecureChannel.t)[@ns.namedArgLoc ])
              ->
              name:((string)[@ns.namedArgLoc ]) ->
                message:((string)[@ns.namedArgLoc ]) ->
                  ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
        end
        type nonrec t
        val make :
          t -> message:((string)[@ns.namedArgLoc ]) -> AnonymousInterface11.t
        external instanceOf :
          t -> e:((any)[@ns.namedArgLoc ]) -> bool = "instanceOf"[@@mel.send ]
        external captureStackTrace :
          t ->
            targetObject:((object')[@ns.namedArgLoc ]) ->
              ?constructorOpt:((function')[@ns.namedArgLoc ]) -> unit =
            "captureStackTrace"[@@mel.send ]
        external prepareStackTrace :
          t ->
            err:((Js.Exn.t)[@ns.namedArgLoc ]) ->
              stackTraces:((string array)[@ns.namedArgLoc ]) ->
                any = "prepareStackTrace"[@@mel.send ]
        external get_stackTraceLimit : t -> float = "stackTraceLimit"
        [@@get ]
        external set_stackTraceLimit : t -> float -> unit = "stackTraceLimit"
        [@@set ]
      end
    and AnonymousInterface46:
      sig
        module AnonymousInterface12 :
        sig
          type nonrec t
          external tag : t -> QrCodeLoginError_Tags.SessionTokens.t = "tag"
          [@@get ]
          external get_name : t -> string = "name"[@@get ]
          external set_name : t -> string -> unit = "name"[@@set ]
          external get_message : t -> string = "message"[@@get ]
          external set_message : t -> string -> unit = "message"[@@set ]
          external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                    nullable]
          external set_stack : t -> string option -> unit = "stack"[@@set ]
          external make :
            tag:((QrCodeLoginError_Tags.SessionTokens.t)[@ns.namedArgLoc ])
              ->
              name:((string)[@ns.namedArgLoc ]) ->
                message:((string)[@ns.namedArgLoc ]) ->
                  ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
        end
        type nonrec t
        val make :
          t -> message:((string)[@ns.namedArgLoc ]) -> AnonymousInterface12.t
        external instanceOf :
          t -> e:((any)[@ns.namedArgLoc ]) -> bool = "instanceOf"[@@mel.send ]
        external captureStackTrace :
          t ->
            targetObject:((object')[@ns.namedArgLoc ]) ->
              ?constructorOpt:((function')[@ns.namedArgLoc ]) -> unit =
            "captureStackTrace"[@@mel.send ]
        external prepareStackTrace :
          t ->
            err:((Js.Exn.t)[@ns.namedArgLoc ]) ->
              stackTraces:((string array)[@ns.namedArgLoc ]) ->
                any = "prepareStackTrace"[@@mel.send ]
        external get_stackTraceLimit : t -> float = "stackTraceLimit"
        [@@get ]
        external set_stackTraceLimit : t -> float -> unit = "stackTraceLimit"
        [@@set ]
      end
    and AnonymousInterface48:
      sig
        module AnonymousInterface13 :
        sig
          type nonrec t
          external tag :
            t -> QrCodeLoginError_Tags.UnexpectedMessage.t = "tag"[@@get ]
          external get_name : t -> string = "name"[@@get ]
          external set_name : t -> string -> unit = "name"[@@set ]
          external get_message : t -> string = "message"[@@get ]
          external set_message : t -> string -> unit = "message"[@@set ]
          external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                    nullable]
          external set_stack : t -> string option -> unit = "stack"[@@set ]
          external make :
            tag:((QrCodeLoginError_Tags.UnexpectedMessage.t)[@ns.namedArgLoc
                                                              ])
              ->
              name:((string)[@ns.namedArgLoc ]) ->
                message:((string)[@ns.namedArgLoc ]) ->
                  ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
        end
        type nonrec t
        val make :
          t -> message:((string)[@ns.namedArgLoc ]) -> AnonymousInterface13.t
        external instanceOf :
          t -> e:((any)[@ns.namedArgLoc ]) -> bool = "instanceOf"[@@mel.send ]
        external captureStackTrace :
          t ->
            targetObject:((object')[@ns.namedArgLoc ]) ->
              ?constructorOpt:((function')[@ns.namedArgLoc ]) -> unit =
            "captureStackTrace"[@@mel.send ]
        external prepareStackTrace :
          t ->
            err:((Js.Exn.t)[@ns.namedArgLoc ]) ->
              stackTraces:((string array)[@ns.namedArgLoc ]) ->
                any = "prepareStackTrace"[@@mel.send ]
        external get_stackTraceLimit : t -> float = "stackTraceLimit"
        [@@get ]
        external set_stackTraceLimit : t -> float -> unit = "stackTraceLimit"
        [@@set ]
      end
    and AnonymousInterface50:
      sig
        module AnonymousInterface14 :
        sig
          type nonrec t
          external tag : t -> QrCodeLoginError_Tags.UserIdDiscovery.t = "tag"
          [@@get ]
          external get_name : t -> string = "name"[@@get ]
          external set_name : t -> string -> unit = "name"[@@set ]
          external get_message : t -> string = "message"[@@get ]
          external set_message : t -> string -> unit = "message"[@@set ]
          external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                    nullable]
          external set_stack : t -> string option -> unit = "stack"[@@set ]
          external make :
            tag:((QrCodeLoginError_Tags.UserIdDiscovery.t)[@ns.namedArgLoc ])
              ->
              name:((string)[@ns.namedArgLoc ]) ->
                message:((string)[@ns.namedArgLoc ]) ->
                  ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
        end
        type nonrec t
        val make :
          t -> message:((string)[@ns.namedArgLoc ]) -> AnonymousInterface14.t
        external instanceOf :
          t -> e:((any)[@ns.namedArgLoc ]) -> bool = "instanceOf"[@@mel.send ]
        external captureStackTrace :
          t ->
            targetObject:((object')[@ns.namedArgLoc ]) ->
              ?constructorOpt:((function')[@ns.namedArgLoc ]) -> unit =
            "captureStackTrace"[@@mel.send ]
        external prepareStackTrace :
          t ->
            err:((Js.Exn.t)[@ns.namedArgLoc ]) ->
              stackTraces:((string array)[@ns.namedArgLoc ]) ->
                any = "prepareStackTrace"[@@mel.send ]
        external get_stackTraceLimit : t -> float = "stackTraceLimit"
        [@@get ]
        external set_stackTraceLimit : t -> float -> unit = "stackTraceLimit"
        [@@set ]
      end
    and AnonymousInterface6:
      sig
        type nonrec t
        external tag :
          t -> QrCodeLoginError_Tags.CrossProcessRefreshLock.t = "tag"
        [@@get ]
        external get_name : t -> string = "name"[@@get ]
        external set_name : t -> string -> unit = "name"[@@set ]
        external get_message : t -> string = "message"[@@get ]
        external set_message : t -> string -> unit = "message"[@@set ]
        external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                   nullable]
        external set_stack : t -> string option -> unit = "stack"[@@set ]
        external make :
          tag:((QrCodeLoginError_Tags.CrossProcessRefreshLock.t)[@ns.namedArgLoc
                                                                  ])
            ->
            name:((string)[@ns.namedArgLoc ]) ->
              message:((string)[@ns.namedArgLoc ]) ->
                ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
      end
    and AnonymousInterface7:
      sig
        type nonrec t
        external tag : t -> QrCodeLoginError_Tags.DeviceKeyUpload.t = "tag"
        [@@get ]
        external get_name : t -> string = "name"[@@get ]
        external set_name : t -> string -> unit = "name"[@@set ]
        external get_message : t -> string = "message"[@@get ]
        external set_message : t -> string -> unit = "message"[@@set ]
        external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                   nullable]
        external set_stack : t -> string option -> unit = "stack"[@@set ]
        external make :
          tag:((QrCodeLoginError_Tags.DeviceKeyUpload.t)[@ns.namedArgLoc ])
            ->
            name:((string)[@ns.namedArgLoc ]) ->
              message:((string)[@ns.namedArgLoc ]) ->
                ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
      end
    and AnonymousInterface8:
      sig
        type nonrec t
        external tag : t -> QrCodeLoginError_Tags.LoginFailure.t = "tag"
        [@@get ]
        external get_name : t -> string = "name"[@@get ]
        external set_name : t -> string -> unit = "name"[@@set ]
        external get_message : t -> string = "message"[@@get ]
        external set_message : t -> string -> unit = "message"[@@set ]
        external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                   nullable]
        external set_stack : t -> string option -> unit = "stack"[@@set ]
        external make :
          tag:((QrCodeLoginError_Tags.LoginFailure.t)[@ns.namedArgLoc ]) ->
            name:((string)[@ns.namedArgLoc ]) ->
              message:((string)[@ns.namedArgLoc ]) ->
                ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
      end
    and AnonymousInterface9:
      sig
        type nonrec t
        external tag : t -> QrCodeLoginError_Tags.OAuth.t = "tag"[@@get ]
        external get_name : t -> string = "name"[@@get ]
        external set_name : t -> string -> unit = "name"[@@set ]
        external get_message : t -> string = "message"[@@get ]
        external set_message : t -> string -> unit = "message"[@@set ]
        external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                   nullable]
        external set_stack : t -> string option -> unit = "stack"[@@set ]
        external make :
          tag:((QrCodeLoginError_Tags.OAuth.t)[@ns.namedArgLoc ]) ->
            name:((string)[@ns.namedArgLoc ]) ->
              message:((string)[@ns.namedArgLoc ]) ->
                ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
      end
    type nonrec t = any InstanceType.t
    external oAuth : AnonymousInterface40.t = "OAuth"[@@mel.module "matrix_sdk"]
    [@@scope "QrCodeLoginError"][@@val ]
    external loginFailure : AnonymousInterface38.t = "LoginFailure"[@@mel.module
                                                                    "matrix_sdk"]
    [@@scope "QrCodeLoginError"][@@val ]
    external unexpectedMessage : AnonymousInterface48.t = "UnexpectedMessage"
    [@@mel.module "matrix_sdk"][@@scope "QrCodeLoginError"][@@val ]
    external secureChannel : AnonymousInterface44.t = "SecureChannel"
    [@@mel.module "matrix_sdk"][@@scope "QrCodeLoginError"][@@val ]
    external crossProcessRefreshLock :
      AnonymousInterface34.t = "CrossProcessRefreshLock"[@@mel.module
                                                          "matrix_sdk"]
    [@@scope "QrCodeLoginError"][@@val ]
    external userIdDiscovery : AnonymousInterface50.t = "UserIdDiscovery"
    [@@mel.module "matrix_sdk"][@@scope "QrCodeLoginError"][@@val ]
    external sessionTokens : AnonymousInterface46.t = "SessionTokens"
    [@@mel.module "matrix_sdk"][@@scope "QrCodeLoginError"][@@val ]
    external deviceKeyUpload : AnonymousInterface36.t = "DeviceKeyUpload"
    [@@mel.module "matrix_sdk"][@@scope "QrCodeLoginError"][@@val ]
    external secretImport : AnonymousInterface42.t = "SecretImport"[@@mel.module
                                                                    "matrix_sdk"]
    [@@scope "QrCodeLoginError"][@@val ]
    external instanceOf : any -> bool = "instanceOf"[@@mel.module "matrix_sdk"]
    [@@scope "QrCodeLoginError"][@@val ]
  end
and QrCodeLoginError_Tags:
  sig
    type nonrec t =
      | OAuth [@as "OAuth"]
      | LoginFailure [@as "LoginFailure"]
      | UnexpectedMessage [@as "UnexpectedMessage"]
      | SecureChannel [@as "SecureChannel"]
      | CrossProcessRefreshLock [@as "CrossProcessRefreshLock"]
      | UserIdDiscovery [@as "UserIdDiscovery"]
      | SessionTokens [@as "SessionTokens"]
      | DeviceKeyUpload [@as "DeviceKeyUpload"]
      | SecretImport [@as "SecretImport"]
    module OAuth : sig type nonrec t = t end
    module LoginFailure : sig type nonrec t = t end
    module UnexpectedMessage : sig type nonrec t = t end
    module SecureChannel : sig type nonrec t = t end
    module CrossProcessRefreshLock : sig type nonrec t = t end
    module UserIdDiscovery : sig type nonrec t = t end
    module SessionTokens : sig type nonrec t = t end
    module DeviceKeyUpload : sig type nonrec t = t end
    module SecretImport : sig type nonrec t = t end
  end
and RoomMemberRole:
  sig
    type nonrec t =
      | Administrator [@as 0]
      | Moderator [@as 1]
      | User [@as 2]
    module Administrator : sig type nonrec t = t end
    module Moderator : sig type nonrec t = t end
    module User : sig type nonrec t = t end
  end and RoomPaginationStatus: sig type nonrec t = any InstanceType.t end
and RoomPaginationStatus_Tags:
  sig
    type nonrec t =
      | Idle [@as "Idle"]
      | Paginating [@as "Paginating"]
    module Idle : sig type nonrec t = t end
    module Paginating : sig type nonrec t = t end
  end
and RoomPowerLevelChanges:
  sig
    module AnonymousInterface51 :
    sig
      type nonrec t
      external get_ban : t -> Js.bigint option = "ban"[@@get ][@@return
                                                               nullable]
      external set_ban : t -> Js.bigint option -> unit = "ban"[@@set ]
      external get_invite : t -> Js.bigint option = "invite"[@@get ][@@return
                                                                    nullable]
      external set_invite : t -> Js.bigint option -> unit = "invite"[@@set ]
      external get_kick : t -> Js.bigint option = "kick"[@@get ][@@return
                                                                 nullable]
      external set_kick : t -> Js.bigint option -> unit = "kick"[@@set ]
      external get_redact : t -> Js.bigint option = "redact"[@@get ][@@return
                                                                    nullable]
      external set_redact : t -> Js.bigint option -> unit = "redact"[@@set ]
      external get_eventsDefault : t -> Js.bigint option = "eventsDefault"
      [@@get ][@@return nullable]
      external set_eventsDefault :
        t -> Js.bigint option -> unit = "eventsDefault"[@@set ]
      external get_stateDefault : t -> Js.bigint option = "stateDefault"
      [@@get ][@@return nullable]
      external set_stateDefault :
        t -> Js.bigint option -> unit = "stateDefault"[@@set ]
      external get_usersDefault : t -> Js.bigint option = "usersDefault"
      [@@get ][@@return nullable]
      external set_usersDefault :
        t -> Js.bigint option -> unit = "usersDefault"[@@set ]
      external get_roomName : t -> Js.bigint option = "roomName"[@@get ]
      [@@return nullable]
      external set_roomName : t -> Js.bigint option -> unit = "roomName"
      [@@set ]
      external get_roomAvatar : t -> Js.bigint option = "roomAvatar"[@@get ]
      [@@return nullable]
      external set_roomAvatar : t -> Js.bigint option -> unit = "roomAvatar"
      [@@set ]
      external get_roomTopic : t -> Js.bigint option = "roomTopic"[@@get ]
      [@@return nullable]
      external set_roomTopic : t -> Js.bigint option -> unit = "roomTopic"
      [@@set ]
      external make :
        ?ban:((Js.bigint)[@ns.namedArgLoc ]) ->
          ?invite:((Js.bigint)[@ns.namedArgLoc ]) ->
            ?kick:((Js.bigint)[@ns.namedArgLoc ]) ->
              ?redact:((Js.bigint)[@ns.namedArgLoc ]) ->
                ?eventsDefault:((Js.bigint)[@ns.namedArgLoc ]) ->
                  ?stateDefault:((Js.bigint)[@ns.namedArgLoc ]) ->
                    ?usersDefault:((Js.bigint)[@ns.namedArgLoc ]) ->
                      ?roomName:((Js.bigint)[@ns.namedArgLoc ]) ->
                        ?roomAvatar:((Js.bigint)[@ns.namedArgLoc ]) ->
                          ?roomTopic:((Js.bigint)[@ns.namedArgLoc ]) -> t = ""
      [@@obj ]
    end
    type nonrec t = AnonymousInterface51.t
  end
external roomPowerLevelChanges :
  AnonymousInterface52.t Readonly.t = "RoomPowerLevelChanges"[@@mel.module
                                                               "matrix_sdk"]
[@@val ]
external roomPaginationStatus :
  AnonymousInterface5.t Readonly.t = "RoomPaginationStatus"[@@mel.module
                                                             "matrix_sdk"]
[@@val ]
external uniffiEnsureInitialized : unit -> unit = "uniffiEnsureInitialized"
[@@mel.module "matrix_sdk"][@@val ]
external _default : AnonymousInterface4.t Readonly.t = "default"[@@mel.module
                                                                  "matrix_sdk"]
[@@val ]
