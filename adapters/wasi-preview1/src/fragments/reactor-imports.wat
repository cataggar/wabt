  ;; ── reactor-shape `__main_module__` imports ──────────────────
  ;;
  ;; The reactor adapter has no `_start` to call into, but it
  ;; still needs the embed's `cabi_realloc` for its 64 KiB scratch
  ;; page (`$ensure_ret_area`) and for `$cabi_import_realloc`
  ;; mode 0; without it every preview1 call that materialises a
  ;; result traps. The splicer aliases the embed's `cabi_realloc`
  ;; export (or synthesises a `memory.grow` fallback) under a
  ;; `__main_module__` core instance. `$main_start` stays a local
  ;; trap stub in `reactor-impl.wat`.
  (import "__main_module__" "cabi_realloc"
    (func $main_cabi_realloc (type $cabi_realloc)))
