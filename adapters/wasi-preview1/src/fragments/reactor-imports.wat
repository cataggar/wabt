  ;; ── reactor-shape `__main_module__` import ───────────────────
  ;;
  ;; Like the command shape, the reactor adapter allocates its
  ;; 64 KiB scratch page through the embed's `cabi_realloc` (via
  ;; `$ensure_ret_area` → `$main_cabi_realloc`). Nearly every
  ;; preview1 entry point needs that page. When the embed does not
  ;; export `cabi_realloc`, the splicer supplies one that uses
  ;; `memory.grow`.
  ;;
  ;; There is no `_start` to import. The shared body still refers
  ;; to `$main_start`, which `reactor-impl.wat` defines.
  (import "__main_module__" "cabi_realloc"
    (func $main_cabi_realloc (type $cabi_realloc)))
