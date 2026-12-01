# Packed UVM for Verilator

These files are the pre-packaged UVM that Verilator ships for its `--binary`
flow (single-file, self-contained UVM packages). They are **not** a separate
Accellera download — they were copied straight out of the Verilator source tree.

## Provenance

- **Source:** Verilator repository, tag **`v5.054`**
  <https://github.com/verilator/verilator> → directory `test_regress/t/uvm/`
- **Copied from:** the `addv-vnc:v1` course image, path `/opt/uvm/`, which is
  built by `platform/image-vnc/Dockerfile`:

  ```dockerfile
  git clone --depth 1 --branch v5.054 https://github.com/verilator/verilator.git
  ...
  mkdir -p /opt/uvm && cp -r test_regress/t/uvm/. /opt/uvm/
  ```

The packed `.svh` files themselves are **Accellera UVM** (the versions are in the
file names), re-packaged by Verilator into one includable file each.

## Files

| File | UVM version | DPI |
|------|-------------|-----|
| `uvm_pkg_all_v2020_3_1_nodpi.svh` | 2020-3.1 | no (**used by the labs**) |
| `uvm_pkg_all_v2020_3_1_dpi.svh`   | 2020-3.1 | yes |
| `uvm_pkg_all_v2020_3_2_nodpi.svh` | 2020-3.2 | no |
| `uvm_pkg_all_v2020_3_2_dpi.svh`   | 2020-3.2 | yes |
| `uvm_pkg_all_v2017_1_0_nodpi.svh` | 2017-1.0 | no |
| `uvm_pkg_all_v2017_1_0_dpi.svh`   | 2017-1.0 | yes |
| `uvm_macros.svh` | — | stub; macros come from the packed `uvm_pkg_all_*.svh` |

- **`nodpi`** variants need no C/DPI layer — the right choice for Verilator's
  pure `--binary` simulation (what the labs use).
- **`dpi`** variants expect the UVM DPI C code to be compiled/linked.

## Usage

Point a flow at this directory and compile the packed file first, e.g.:

```sh
UVM_HOME=<path>/LAB6/UVM
verilator --binary --timing -Wno-fatal \
    +incdir+$UVM_HOME $UVM_HOME/uvm_pkg_all_v2020_3_1_nodpi.svh \
    <your sources>
```

Code still does `` `include "uvm_macros.svh" ``; the stub here lets that resolve,
since the macros are already defined inside the packed package file.

> Note: this UVM is tied to **Verilator v5.054**. Pair it with that Verilator
> version — constraint-solving / randomization behavior differs on older ones.
