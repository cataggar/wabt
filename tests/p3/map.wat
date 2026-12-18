;; WASI 0.3.1/0.3.3 Component Model map<string, u32> import + export.
(module
  (import "local:p/kv-in@0.1.0" "roundtrip" (func $imp (param i32 i32 i32)))
  (memory (export "memory") 1)
  (func (export "cabi_realloc") (param i32 i32 i32 i32) (result i32) (i32.const 0))
  (func (export "local:p/kv-out@0.1.0#roundtrip") (param i32 i32) (result i32)
    (call $imp (local.get 0) (local.get 1) (i32.const 64))
    (i32.const 64))
)
