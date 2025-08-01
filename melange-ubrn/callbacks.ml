[@@@uncurried ]
[@@@warning "-27-32-33-44"]

open Ts2ocaml
module FfiConverter = Ffi_converters.FfiConverter
module UniffiByteArray = Ffi_types.UniffiByteArray
module RustBuffer = Ffi_types.RustBuffer
module UniffiHandle = Handle_map.UniffiHandle
module UniffiHandleMap = Handle_map.UniffiHandleMap
module UniffiReferenceHolder =
  struct
    module AnonymousInterface1 =
      struct
        type nonrec 'T t
        external get_pointee : 'T t -> 'T = "pointee"[@@get ]
        external set_pointee : 'T t -> 'T -> unit = "pointee"[@@set ]
        external make : pointee:(('T)[@ns.namedArgLoc ]) -> 'T t = ""
        [@@obj ]
      end
    type nonrec 'T t = 'T AnonymousInterface1.t
  end
module FfiConverterCallback =
  struct
    type nonrec 'T t = [ `FfiConverterCallback of 'T ] intf
    type nonrec 'T tags = [ `FfiConverterCallback of 'T ]
    type nonrec ('tags, 'T) this =
      'tags intf constraint 'tags = [> `FfiConverterCallback of 'T ]
    external get_handleMap : ('tags, 'T) this -> any = "handleMap"[@@get ]
    external set_handleMap : ('tags, 'T) this -> any -> unit = "handleMap"
    [@@set ]
    external make :
      ?handleMap:(('T UniffiHandleMap.t)[@ns.namedArgLoc ]) -> 'T t =
        "FfiConverterCallback"[@@new ]
    external lift :
      ('tags, 'T) this -> value:((UniffiHandle.t)[@ns.namedArgLoc ]) -> 'T =
        "lift"[@@send ]
    external lower :
      ('tags, 'T) this -> value:(('T)[@ns.namedArgLoc ]) -> UniffiHandle.t =
        "lower"[@@send ]
    external read :
      ('tags, 'T) this -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> 'T =
        "read"[@@send ]
    external write :
      ('tags, 'T) this ->
        value:(('T)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@send ]
    external allocationSize :
      ('tags, 'T) this -> value:(('T)[@ns.namedArgLoc ]) -> float =
        "allocationSize"[@@send ]
    external drop :
      ('tags, 'T) this ->
        handle:((UniffiHandle.t)[@ns.namedArgLoc ]) -> 'T option = "drop"
    [@@send ][@@return nullable]
    external castFrom : ('tags, 'T) this -> 'T t = "%identity"
    external asFfiConverter :
      'T t -> (UniffiHandle.t, 'T) FfiConverter.t = "%identity"
  end
external uniffiTraitInterfaceCall :
  makeCall:((unit -> 'T)[@ns.namedArgLoc ]) ->
    handleSuccess:(('T -> unit)[@ns.namedArgLoc ]) ->
      handleError:((callStatus:((float)[@ns.namedArgLoc ]) ->
                      errorBuffer:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
                        unit)[@ns.namedArgLoc ])
        ->
        lowerString:((string -> UniffiByteArray.t)[@ns.namedArgLoc ]) -> unit
    = "uniffiTraitInterfaceCall"[@@val ]
external uniffiTraitInterfaceCallWithError :
  makeCall:((unit -> 'T)[@ns.namedArgLoc ]) ->
    handleSuccess:(('T -> unit)[@ns.namedArgLoc ]) ->
      handleError:((callStatus:((float)[@ns.namedArgLoc ]) ->
                      errorBuffer:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
                        unit)[@ns.namedArgLoc ])
        ->
        isErrorType:((any -> bool)[@ns.namedArgLoc ]) ->
          lowerError:(('E -> UniffiByteArray.t)[@ns.namedArgLoc ]) ->
            lowerString:((string -> UniffiByteArray.t)[@ns.namedArgLoc ]) ->
              unit = "uniffiTraitInterfaceCallWithError"[@@val ]
