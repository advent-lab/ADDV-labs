# Source this file from a Bourne-compatible shell:

ASU_EDA_ROOT="${ASU_EDA_ROOT:-/usr/local2/ADDV/app}"
export ASU_EDA_ROOT

asu_eda_prepend_path() {
    local directory="$1"
    [[ -d "$directory" ]] || return 0
    case ":${PATH:-}:" in
        *":$directory:"*) ;;
        *) PATH="$directory${PATH:+:$PATH}" ;;
    esac
}

asu_eda_prepend_variable() {
    local variable="$1"
    local directory="$2"
    local current_value
    [[ -d "$directory" ]] || return 0
    current_value="${!variable:-}"
    case ":$current_value:" in
        *":$directory:"*) ;;
        *) printf -v "$variable" '%s' "$directory${current_value:+:$current_value}" ;;
    esac
    export "$variable"
}

asu_eda_prepend_path "$ASU_EDA_ROOT/verilator/current/bin"
asu_eda_prepend_path "$ASU_EDA_ROOT/surfer/current/bin"
export PATH

asu_eda_prepend_variable MANPATH "$ASU_EDA_ROOT/verilator/current/share/man"
asu_eda_prepend_variable PKG_CONFIG_PATH "$ASU_EDA_ROOT/verilator/current/share/pkgconfig"
asu_eda_prepend_variable CMAKE_PREFIX_PATH "$ASU_EDA_ROOT/verilator/current"

# An installed-prefix Verilator must discover its own shared data tree.
unset VERILATOR_ROOT

unset -f asu_eda_prepend_path asu_eda_prepend_variable

export PATH=/usr/local2/ADDV/gcc14/opt/rh/gcc-toolset-14/root/usr/bin:$PATH
export LD_LIBRARY_PATH=/usr/local2/ADDV/gcc14/opt/rh/gcc-toolset-14/root/usr/lib64${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}

