[@@@uncurried ]
[@@@warning "-27-32-33-44"]

open Ts2ocaml
module AbstractFfiConverterByteArray =
  Ffi_converters.AbstractFfiConverterByteArray
module FfiConverter = Ffi_converters.FfiConverter
module RustBuffer = Ffi_types.RustBuffer
module UniffiRustArcPtr = Rust_call.UniffiRustArcPtr
module UniffiHandle = Handle_map.UniffiHandle
module UniffiHandleMap = Handle_map.UniffiHandleMap
module UniffiThrownObject = Errors.UniffiThrownObject
module UniffiAbstractObject =
  struct
    type nonrec t = [ `UniffiAbstractObject ] intf
    type nonrec tags = [ `UniffiAbstractObject ]
    type nonrec 'tags this =
      'tags intf constraint 'tags = [> `UniffiAbstractObject ]
    external make : unit -> t = "UniffiAbstractObject"[@@new ]
    external uniffiDestroy : 'tags this -> unit = "uniffiDestroy"[@@send ]
    external uniffiUse :
      'tags this -> block:(('tags this -> 'T)[@ns.namedArgLoc ]) -> 'T =
        "uniffiUse"[@@send ]
    external castFrom : 'tags this -> t = "%identity"
  end
module UnsafeMutableRawPointer = struct type nonrec t = Js.bigint end
module UniffiObjectFactory =
  struct
    type nonrec 'T t = [ `UniffiObjectFactory of 'T ] intf
    type nonrec 'T tags = [ `UniffiObjectFactory of 'T ]
    type nonrec ('tags, 'T) this =
      'tags intf constraint 'tags = [> `UniffiObjectFactory of 'T ]
    external bless :
      ('tags, 'T) this ->
        pointer:((UnsafeMutableRawPointer.t)[@ns.namedArgLoc ]) ->
          UniffiRustArcPtr.t = "bless"[@@send ]
    external unbless :
      ('tags, 'T) this ->
        ptr:((UniffiRustArcPtr.t)[@ns.namedArgLoc ]) -> unit = "unbless"
    [@@send ]
    external create :
      ('tags, 'T) this ->
        pointer:((UnsafeMutableRawPointer.t)[@ns.namedArgLoc ]) -> 'T =
        "create"[@@send ]
    external pointer :
      ('tags, 'T) this ->
        obj:(('T)[@ns.namedArgLoc ]) -> UnsafeMutableRawPointer.t = "pointer"
    [@@send ]
    external clonePointer :
      ('tags, 'T) this ->
        obj:(('T)[@ns.namedArgLoc ]) -> UnsafeMutableRawPointer.t =
        "clonePointer"[@@send ]
    external freePointer :
      ('tags, 'T) this ->
        pointer:((UnsafeMutableRawPointer.t)[@ns.namedArgLoc ]) -> unit =
        "freePointer"[@@send ]
    external isConcreteType :
      ('tags, 'T) this -> obj:((any)[@ns.namedArgLoc ]) -> bool =
        "isConcreteType"[@@send ]
    external castFrom : ('tags, 'T) this -> 'T t = "%identity"
  end
module FfiConverterObject =
  struct
    type nonrec 'T t = [ `FfiConverterObject of 'T ] intf
    type nonrec 'T tags = [ `FfiConverterObject of 'T ]
    type nonrec ('tags, 'T) this =
      'tags intf constraint 'tags = [> `FfiConverterObject of 'T ]
    external get_factory : ('tags, 'T) this -> any = "factory"[@@get ]
    external set_factory : ('tags, 'T) this -> any -> unit = "factory"
    [@@set ]
    external make : 'T UniffiObjectFactory.t -> 'T t = "FfiConverterObject"
    [@@new ]
    external lift :
      ('tags, 'T) this ->
        value:((UnsafeMutableRawPointer.t)[@ns.namedArgLoc ]) -> 'T = "lift"
    [@@send ]
    external lower :
      ('tags, 'T) this ->
        value:(('T)[@ns.namedArgLoc ]) -> UnsafeMutableRawPointer.t = "lower"
    [@@send ]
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
    external castFrom : ('tags, 'T) this -> 'T t = "%identity"
    external asFfiConverter :
      'T t -> (UnsafeMutableRawPointer.t, 'T) FfiConverter.t = "%identity"
  end
module FfiConverterObjectWithCallbacks =
  struct
    type nonrec 'T t =
      [ `FfiConverterObject of 'T  | `FfiConverterObjectWithCallbacks of 'T ]
        intf
    type nonrec 'T tags =
      [ `FfiConverterObject of 'T  | `FfiConverterObjectWithCallbacks of 'T ]
    type nonrec ('tags, 'T) this =
      'tags intf constraint 'tags =
                  [> `FfiConverterObjectWithCallbacks of 'T ]
    external get_handleMap : ('tags, 'T) this -> any = "handleMap"[@@get ]
    external set_handleMap : ('tags, 'T) this -> any -> unit = "handleMap"
    [@@set ]
    external make :
      factory:(('T UniffiObjectFactory.t)[@ns.namedArgLoc ]) ->
        ?handleMap:(('T UniffiHandleMap.t)[@ns.namedArgLoc ]) -> 'T t =
        "FfiConverterObjectWithCallbacks"[@@new ]
    external lower :
      ('tags, 'T) this ->
        value:(('T)[@ns.namedArgLoc ]) -> UnsafeMutableRawPointer.t = "lower"
    [@@send ]
    external lift :
      ('tags, 'T) this ->
        value:((UnsafeMutableRawPointer.t)[@ns.namedArgLoc ]) -> 'T = "lift"
    [@@send ]
    external drop :
      ('tags, 'T) this ->
        handle:((UniffiHandle.t)[@ns.namedArgLoc ]) -> 'T option = "drop"
    [@@send ][@@return nullable]
    external castFrom : ('tags, 'T) this -> 'T t = "%identity"
    external asFfiConverterObject :
      'T t -> 'T FfiConverterObject.t = "%identity"
  end
module FfiConverterObjectAsError =
  struct
    type nonrec 'T t = [ `FfiConverterObjectAsError of 'T ] intf
    type nonrec 'T tags = [ `FfiConverterObjectAsError of 'T ]
    type nonrec ('tags, 'T) this =
      'tags intf constraint 'tags = [> `FfiConverterObjectAsError of 'T ]
    external get_typeName : ('tags, 'T) this -> any = "typeName"[@@get ]
    external set_typeName : ('tags, 'T) this -> any -> unit = "typeName"
    [@@set ]
    external get_innerConverter : ('tags, 'T) this -> any = "innerConverter"
    [@@get ]
    external set_innerConverter :
      ('tags, 'T) this -> any -> unit = "innerConverter"[@@set ]
    external make :
      typeName:((string)[@ns.namedArgLoc ]) ->
        innerConverter:(((UnsafeMutableRawPointer.t, 'T) FfiConverter.t)
          [@ns.namedArgLoc ]) -> 'T t = "FfiConverterObjectAsError"[@@new ]
    external read :
      ('tags, 'T) this ->
        from:((RustBuffer.t)[@ns.namedArgLoc ]) -> 'T UniffiThrownObject.t =
        "read"[@@send ]
    external write :
      ('tags, 'T) this ->
        value:(('T UniffiThrownObject.t)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@send ]
    external allocationSize :
      ('tags, 'T) this ->
        value:(('T UniffiThrownObject.t)[@ns.namedArgLoc ]) -> float =
        "allocationSize"[@@send ]
    external castFrom : ('tags, 'T) this -> 'T t = "%identity"
    external asAbstractFfiConverterByteArray :
      'T t -> 'T UniffiThrownObject.t AbstractFfiConverterByteArray.t =
        "%identity"
  end
