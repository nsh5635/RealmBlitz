#!/usr/bin/env python3
"""RealmBlitz 전용 Lua(LÖVE) → GDScript 변환기.
Lua 의미를 L(런타임)·LG(그래픽 shim)·LOV(기타 shim) 자동 로드로 맞춘다.
사용: python3 lua2gd.py <모듈설정 json> (아래 MODULES 참고)
"""
import sys, re, json
from luaparser import ast
from luaparser import astnodes as A

# require 이름 → 자동 로드 이름
REQUIRE_MAP = {
    "hero_roster": "HeroRoster", "hero_inventory": "HeroInv", "meta_systems": "MetaSys",
    "save_system": "SaveSystem", "sfx": "SFX", "pathfinding": "Nav", "team_art": "TeamArt",
    "stage_maps": "StageMaps", "sprite_manifest": "SpriteManifest",
    "ui_skin": "UISkin", "intro_scene": "IntroScene", "match_names": "MatchNames",
    "lobby_ui": "LobbyUI", "army_ui": "ArmyUI", "studio_splash": "StudioSplash", "logo_splash": "LogoSplash", "title_screen": "TitleScreen", "haptics": "Haptics", "kinetic_scroll": "KineticScroll", "battle_deck": "BattleDeck", "vs_screen": "VsScreen", "px_fx": "PxFx", "promo_fx": "PromoFx", "race_synergy": "RaceSyn", "building_up": "BuildingUp", "badge_art": "BadgeArt", "deck_view": "DeckView", "card_deck": "CardDeck", "clash_mode": "ClashMode",
    "card_grade": "CardGrade", "unit_catalog": "UnitCatalog", "deck_dial": "DeckDial", "card_face": "CardFace", "village_scene": "VillageScene", "lobby_hud": "LobbyHud", "profile_view": "ProfileView",
}
AUTOLOADS = set(REQUIRE_MAP.values()) | {"App"}

GD_RESERVED = {
    "class", "class_name", "const", "enum", "extends", "func", "is", "match", "pass", "preload",
    "self", "signal", "static", "super", "var", "void", "await", "breakpoint", "as", "assert",
    "when", "namespace", "trait", "yield", "PI", "TAU", "INF", "NAN", "in", "and", "or", "not",
    "continue", "elif", "null", "true", "false", "return", "while", "for", "if", "else", "break",
    # 내장 함수 · 타입 이름 (지역 변수로 쓰면 충돌)
    "len", "str", "range", "print", "min", "max", "abs", "floor", "ceil", "round", "sign", "clamp",
    "lerp", "sqrt", "pow", "sin", "cos", "tan", "atan2", "load", "char", "ord", "hash", "seed",
    "randf", "randi", "typeof", "int", "float", "bool", "String", "Array", "Dictionary", "Color",
    "Vector2", "Rect2", "Callable", "Node", "Object", "Image", "Font", "Time", "Input", "OS",
    "Engine", "JSON", "L", "LG", "LOV", "G", "Skin", "inst_to_dict", "weakref", "is_instance_valid",
    "exp", "log", "fmod", "posmod", "snapped", "wrap", "step", "deg_to_rad", "rad_to_deg", "instance_from_id",
    "convert", "type_exists", "push_error", "push_warning", "printerr", "prints", "printt", "get_stack",
    "rand_from_seed", "randomize", "type_string", "error_string", "var_to_str", "str_to_var",
}
# Node / Node2D 멤버와 겹치는 이름 (모듈 함수·필드로 쓰면 충돌)
NODE_MEMBERS = {
    "name", "owner", "position", "rotation", "scale", "visible", "modulate", "transform", "material",
    "get", "set", "has", "free", "call", "connect", "disconnect", "notification", "draw", "show", "hide",
    "update", "ready", "init", "duplicate", "get_parent", "remove", "add", "clear", "move", "skew",
    "process_mode", "unique_name_in_owner", "editor_description", "z_index", "texture", "top_level",
    "light_mask", "y_sort_enabled", "get_name", "queue_free", "is_inside_tree", "tr", "emit_signal",
    "set_meta", "get_meta", "has_method", "callv", "to_string", "print_tree", "propagate_call", "get_class",
    "is_class", "get_script", "set_script", "get_tree", "get_viewport", "get_window", "queue_redraw",
    "draw_rect", "draw_circle", "draw_line", "draw_string", "rotate", "translate", "global_position",
}

STRING_METHODS = {"sub": "L.ssub", "len": "L.length", "upper": "L.supper", "lower": "L.slower",
                  "find": "L.sfind", "match": "L.smatch", "gsub": "L.sgsub", "rep": "L.srep",
                  "byte": "L.sbyte", "format": None}
MULTI_EXTERNAL = {"L.sfind", "L.sgsub", "L.pcall"}
MULTI_METHODS = {"getDimensions", "getViewport", "getPixel", "getWrap", "getColor"}

MATH_MAP = {
    "floor": "L.floor_", "ceil": "L.ceil_", "abs": "abs", "sqrt": "sqrt", "sin": "sin", "cos": "cos",
    "tan": "tan", "atan2": "atan2", "atan": "atan", "random": "L.random", "randomseed": "L.randomseed",
    "fmod": "fmod", "pow": "pow", "exp": "exp", "log": "log", "max": "L.lmax", "min": "L.lmin",
    "asin": "asin", "acos": "acos", "modf": "L.modf",
}


def _walk(n):
    yield n
    for key, v in vars(n).items():
        if key.startswith("_"):
            continue
        if isinstance(v, A.Node):
            yield from _walk(v)
        elif isinstance(v, list):
            for x in v:
                if isinstance(x, A.Node):
                    yield from _walk(x)


def _func_nodes_direct(block):
    """block 안(중첩 함수 안쪽은 제외)의 함수 노드들"""
    out = []
    def visit(n):
        for key, v in vars(n).items():
            if key.startswith("_"):
                continue
            items = v if isinstance(v, list) else [v]
            for x in items:
                if not isinstance(x, A.Node):
                    continue
                if tname(x) in ("AnonymousFunction", "LocalFunction", "Function", "Method"):
                    out.append(x)
                else:
                    visit(x)
    visit(block)
    return out


def upvalue_writes(block):
    """중첩 함수 안에서 바깥 지역 변수에 대입하는 이름들 (GD 람다는 값 복사라 상자에 담아야 함)"""
    res = set()
    for f in _func_nodes_direct(block):
        declared = set()
        assigned = set()
        for n in _walk(f):
            k = tname(n)
            if k == "LocalAssign":
                declared |= {t.id for t in n.targets}
            elif k in ("LocalFunction",):
                declared.add(n.name.id)
            elif k in ("Fornum",):
                declared.add(n.target.id)
            elif k == "Forin":
                declared |= {t.id for t in n.targets}
            elif k == "Assign":
                for t in n.targets:
                    if tname(t) == "Name":
                        assigned.add(t.id)
        for a in getattr(f, "args", []):
            if tname(a) == "Name":
                declared.add(a.id)
        res |= (assigned - declared)
    return res


class Fn:
    """함수 하나의 변환 상태"""
    def __init__(self, parent=None, is_lambda=False, vararg=False):
        self.scopes = [dict()]
        self.parent = parent
        self.is_lambda = is_lambda
        self.vararg = vararg
        self.used_names = set()
        self.multi = False
        self.arity = 1
        self.lambda_counter = 0
        self.boxed_names = set()
        self.boxed = set()


class Module:
    def __init__(self, path, autoload, is_app=False, info=None):
        self.path = path
        self.autoload = autoload
        self.is_app = is_app
        self.tree = ast.parse(open(path, encoding="utf-8").read())
        self.self_tables = set()     # 이 모듈 자기 자신을 가리키는 테이블 이름 (local M = {})
        self.aliases = {}           # 로컬 이름 → 자동로드 이름
        self.members = {}           # Lua 이름 → GD 이름 (모듈 수준 지역 변수·필드)
        self.funcs = {}             # Lua 함수 키 → GD 이름. 키: "f" / "M.f" / "T.f"
        self.func_tables = set()    # 함수가 붙은 일반 테이블 (UI, Screen)
        self.multi = {}             # GD 함수 이름 → arity
        self.varargs = set()
        self.info = info or {}
        self.warnings = []
        self.lambda_seq = 0


def gd_ident(name, avoid_node=False):
    n = name
    if n == "_":
        return "_u"
    if n in GD_RESERVED or (avoid_node and n in NODE_MEMBERS):
        n = n + "_"
    return n


def lua_str(b):
    if isinstance(b, bytes):
        s = b.decode("utf-8", errors="replace")
    else:
        s = b
    out = []
    for ch in s:
        if ch == "\\": out.append("\\\\")
        elif ch == '"': out.append('\\"')
        elif ch == "\n": out.append("\\n")
        elif ch == "\t": out.append("\\t")
        elif ch == "\r": out.append("\\r")
        elif ord(ch) < 32: out.append("\\u%04x" % ord(ch))
        else: out.append(ch)
    return '"' + "".join(out) + '"'


def tname(n):
    return type(n).__name__


BOOL_NODES = {"EqToOp", "NotEqToOp", "LessThanOp", "GreaterThanOp", "LessOrEqThanOp",
              "GreaterOrEqThanOp", "TrueExpr", "FalseExpr", "ULNotOp"}


class Transpiler:
    def __init__(self, mod: Module, all_modules):
        self.m = mod
        self.all = all_modules
        self.out = []
        self.fn = None

    # ───────── 1단계: 모듈 구조 수집 ─────────
    def collect(self):
        m = self.m
        last = m.tree.body.body[-1] if m.tree.body.body else None
        m.returns_table = last is not None and tname(last) == "Return" and len(last.values) == 1 and tname(last.values[0]) == "Table"
        if m.returns_table:
            m.members["__DATA__"] = "DATA"
        for st in m.tree.body.body:
            k = tname(st)
            if k == "LocalAssign":
                for i, tg in enumerate(st.targets):
                    v = st.values[i] if i < len(st.values) else None
                    nm = tg.id
                    if v is not None and tname(v) == "Call" and tname(v.func) == "Name" and v.func.id == "require":
                        req = v.args[0].s.decode()
                        m.aliases[nm] = REQUIRE_MAP.get(req, req)
                        continue
                    if v is not None and tname(v) == "Table" and len(v.fields) == 0 and not m.is_app and nm in ("M", m.autoload) and not m.self_tables:
                        m.self_tables.add(nm)
                        continue
                    if v is not None and tname(v) == "AnonymousFunction":
                        m.funcs[nm] = gd_ident(nm, True)
                        if any(tname(a) == "Varargs" for a in v.args):
                            m.varargs.add(m.funcs[nm])
                        continue
                    m.members[nm] = gd_ident(nm, True)
            elif k == "LocalFunction":
                nm = st.name.id
                m.funcs[nm] = gd_ident(nm, True)
                if any(tname(a) == "Varargs" for a in st.args):
                    m.varargs.add(m.funcs[nm])
            elif k == "Function":
                key, gd = self.func_def_name(st.name)
                m.funcs[key] = gd
                if any(tname(a) == "Varargs" for a in st.args):
                    m.varargs.add(gd)
            elif k == "Assign" and len(st.targets) == 1 and tname(st.targets[0]) == "Name" and len(st.values) == 1 and tname(st.values[0]) == "AnonymousFunction":
                nm = st.targets[0].id
                m.members.pop(nm, None)
                m.funcs[nm] = gd_ident(nm, True)
                if any(tname(a) == "Varargs" for a in st.values[0].args):
                    m.varargs.add(m.funcs[nm])
            elif k == "Assign":
                for tg in st.targets:
                    if tname(tg) == "Name" and tg.id not in m.members:
                        m.members[tg.id] = gd_ident(tg.id, True)
                    elif tname(tg) == "Index" and tname(tg.value) == "Name" and tg.value.id in m.self_tables and tname(tg.idx) == "Name":
                        fld = tg.idx.id
                        m.members[m.autoload + "." + fld] = gd_ident(fld, True)
        # 함수 안에서 M.field = ... 로 처음 생기는 필드도 멤버로
        for node in ast.walk(m.tree):
            if tname(node) == "Assign":
                for tg in node.targets:
                    if tname(tg) == "Index" and tname(tg.value) == "Name" and tg.value.id in m.self_tables and str(tg.notation) .endswith("DOT"):
                        fld = tg.idx.id
                        key = m.autoload + "." + fld
                        if key not in m.members and (m.autoload + "." + fld) not in m.funcs:
                            m.members[key] = gd_ident(fld, True)
        for nm in list(m.members):
            if nm in m.funcs:
                del m.members[nm]
        # 멤버 변수 이름이 함수 이름과 겹치면 멤버 쪽 이름을 바꿈
        fnames = set(m.funcs.values())
        for k2 in list(m.members):
            if m.members[k2] in fnames:
                m.members[k2] = "m_" + m.members[k2]
        # 지역 함수 이름이 모듈 함수(M.f) 이름과 겹치면 지역 쪽 이름을 바꿈
        mod_gd = {v for k2, v in m.funcs.items() if "." in k2}
        for k2 in list(m.funcs):
            if "." not in k2 and m.funcs[k2] in mod_gd:
                m.funcs[k2] = "l_" + m.funcs[k2]
        # 다중 반환 함수 표시
        for st in ast.walk(m.tree):
            if tname(st) in ("LocalFunction", "Function"):
                if tname(st) == "LocalFunction":
                    gd = m.funcs.get(st.name.id)
                else:
                    gd = self.func_def_name(st.name)[1]
                ar = self.max_return_arity(st.body)
                if ar > 1 and gd:
                    m.multi[gd] = ar
            if tname(st) == "LocalAssign":
                for i, tg in enumerate(st.targets):
                    v = st.values[i] if i < len(st.values) else None
                    if v is not None and tname(v) == "AnonymousFunction" and tg.id in m.funcs:
                        ar = self.max_return_arity(v.body)
                        if ar > 1:
                            m.multi[m.funcs[tg.id]] = ar

    def func_def_name(self, nm):
        """function a.b() / function a() 이름 → (키, GD 이름)"""
        m = self.m
        if tname(nm) == "Name":
            return nm.id, gd_ident(nm.id, True)
        if tname(nm) == "Index":
            base = nm.value.id if tname(nm.value) == "Name" else None
            fld = nm.idx.id
            if base in m.self_tables:
                return m.autoload + "." + fld, gd_ident(fld, True)
            if base == "love":
                return "love." + fld, "love_" + fld
            if base is not None:
                m.func_tables.add(base)
                return base + "." + fld, base + "_" + fld
        raise ValueError("알 수 없는 함수 이름 형식")

    def max_return_arity(self, block):
        best = 0
        def visit(n, top=True):
            nonlocal best
            k = tname(n)
            if k in ("AnonymousFunction", "LocalFunction", "Function") and not top:
                return
            if k == "Return":
                best = max(best, len(n.values))
            for key, v in vars(n).items():
                if key.startswith("_"):
                    continue
                if isinstance(v, A.Node):
                    visit(v, False)
                elif isinstance(v, list):
                    for x in v:
                        if isinstance(x, A.Node):
                            visit(x, False)
        visit(block, True)
        return best

    # ───────── 출력 도우미 ─────────
    def emit(self, line, ind):
        self.out.append("\t" * ind + line)

    def warn(self, msg, node=None):
        ln = getattr(node, "line", None) if node is not None else None
        self.m.warnings.append(f"{self.m.path}:{ln}: {msg}")

    # ───────── 이름 해석 ─────────
    def declare_local(self, name):
        fn = self.fn
        gd = gd_ident(name)
        # 바깥 스코프(같은 함수)나 매개변수에 같은 이름이 있으면 새 이름
        taken = set()
        f = fn
        while f is not None:
            taken |= f.used_names
            for sc in f.scopes:
                taken |= set(sc.values())
            f = f.parent
        taken |= set(self.m.members.values()) | set(self.m.funcs.values())
        base = gd
        i = 2
        while gd in taken:
            gd = f"{base}_{i}"
            i += 1
        fn.scopes[-1][name] = gd
        fn.used_names.add(gd)
        if name in fn.boxed_names:
            fn.boxed.add(gd)
        return gd

    def is_boxed(self, name):
        gd, owner = self.lookup_local(name)
        return gd is not None and owner is not None and gd in owner.boxed

    def lookup_local(self, name):
        f = self.fn
        while f is not None:
            for sc in reversed(f.scopes):
                if name in sc:
                    return sc[name], f
            f = f.parent
        return None, None

    def resolve_name(self, name):
        """값으로 쓰인 이름"""
        gd, owner = self.lookup_local(name)
        if gd is not None:
            if owner is not self.fn and self.fn is not None and self.fn.is_lambda:
                pass  # 람다에서 바깥 지역 변수 읽기 (값 복사)
            return gd
        m = self.m
        if name in m.aliases:
            al = m.aliases[name]
            if al in self.all and getattr(self.all[al], "returns_table", False):
                return al + ".DATA"
            return al
        if name in m.self_tables:
            return "self"
        if name in m.members:
            return m.members[name]
        if name in m.funcs:
            return m.funcs[name]
        if name in AUTOLOADS:
            return name
        builtins = {"nil": "null", "_G": "self", "math": "L", "string": "L", "table": "L", "love": "LOV", "io": "LOV.io"}
        if name in builtins:
            return builtins[name]
        if name in ("pairs", "ipairs", "type", "tostring", "tonumber", "print", "unpack", "error", "select"):
            return "L." + name
        self.warn(f"알 수 없는 전역 이름 '{name}' → 멤버로 처리")
        m.members[name] = gd_ident(name, True)
        return m.members[name]

    # ───────── 식 ─────────
    def is_bool(self, e):
        k = tname(e)
        if k in BOOL_NODES:
            return True
        if k in ("AndLoOp", "OrLoOp"):
            return self.is_bool(e.left) and self.is_bool(e.right)
        return False

    def cond(self, e):
        """조건 문맥 → GD bool 식"""
        k = tname(e)
        if k == "AndLoOp":
            return f"({self.cond(e.left)} and {self.cond(e.right)})"
        if k == "OrLoOp":
            return f"({self.cond(e.left)} or {self.cond(e.right)})"
        if k == "ULNotOp":
            return f"(not {self.cond(e.operand)})"
        if self.is_bool(e):
            return self.expr(e)
        return f"L.t({self.expr(e)})"

    def is_int_expr(self, e):
        k = tname(e)
        if k == "Number":
            return isinstance(e.n, int)
        if k == "Name":
            gd, owner = self.lookup_local(e.id)
            return gd is not None and owner is not None and getattr(owner, "int_vars", set()) and gd in owner.int_vars
        if k == "ULengthOP" or k == "ULengthOp":
            return True
        if k in ("AddOp", "SubOp", "MultOp"):
            return self.is_int_expr(e.left) and self.is_int_expr(e.right)
        return False

    def key_expr(self, e):
        if tname(e) == "String":
            return lua_str(e.s)
        if self.is_int_expr(e):
            return self.expr(e)
        return f"L.k({self.expr(e)})"

    def index(self, e):
        """Index 노드 → 값 읽기"""
        base = e.value
        notation_dot = str(e.notation).endswith("DOT")
        if notation_dot and tname(base) == "Name":
            bn = base.id
            gd_local, _ = self.lookup_local(bn)
            if gd_local is None:
                fld = e.idx.id
                if bn in self.m.self_tables:
                    key = self.m.autoload + "." + fld
                    if key in self.m.funcs:
                        return self.m.funcs[key]
                    return self.m.members.get(key, gd_ident(fld, True))
                if bn in self.m.aliases or bn in AUTOLOADS:
                    al = self.m.aliases.get(bn, bn)
                    return f"{al}.{gd_ident(fld, True)}"
                if bn == "math":
                    if fld in ("pi", "huge"):
                        return {"pi": "PI", "huge": "INF"}[fld]
                    mp = MATH_MAP.get(fld, fld)
                    if mp.startswith("L."):
                        return f"Callable(L, {lua_str(mp[2:])})"
                    if fld in ("atan2", "fmod", "pow"):
                        return f"(func(a, b): return {mp}(a, b))"
                    return f"(func(a): return {mp}(a))"
                if bn in self.m.func_tables and (bn + "." + fld) in self.m.funcs:
                    return self.m.funcs[bn + "." + fld]
        b = self.expr(base)
        if notation_dot:
            return f"{b}.get({lua_str(e.idx.id)})"
        return f"{b}.get({self.key_expr(e.idx)})"

    def table(self, e):
        if len(e.fields) == 1 and tname(e.fields[0].value) == "Dots":
            return "L.arr(__va)"
        items = []
        pos = 1
        for f in e.fields:
            v = self.expr(f.value)
            if f.key is None or (tname(f.key) == "Number" and not f.between_brackets and False):
                items.append(f"{pos}: {v}")
                pos += 1
            elif not f.between_brackets and tname(f.key) == "Name":
                items.append(f"{lua_str(f.key.id)}: {v}")
            elif tname(f.key) == "Number" and not getattr(f, "between_brackets", True):
                items.append(f"{pos}: {v}")
                pos += 1
            else:
                items.append(f"{self.key_expr(f.key)}: {v}")
        if not items:
            return "{}"
        return "{" + ", ".join(items) + "}"

    def concat_parts(self, e, parts):
        if tname(e) == "Concat":
            self.concat_parts(e.left, parts)
            self.concat_parts(e.right, parts)
        else:
            parts.append(e)

    def expr(self, e, single=True):
        k = tname(e)
        if k == "Nil": return "null"
        if k == "TrueExpr": return "true"
        if k == "FalseExpr": return "false"
        if k == "Number":
            n = e.n
            if isinstance(n, float):
                r = repr(n)
                return r if ("." in r or "e" in r or "inf" in r) else r + ".0"
            return str(n)
        if k == "String": return lua_str(e.s)
        if k == "Name":
            r = self.resolve_name(e.id)
            return r + "[0]" if self.is_boxed(e.id) else r
        if k == "Index": return self.index(e)
        if k in ("Call", "Invoke"): return self.call(e, single)
        if k == "Table": return self.table(e)
        if k == "Dots":
            return "__va"
        if k == "AnonymousFunction":
            return self.lambda_(e)
        if k == "AddOp": return f"({self.expr(e.left)} + {self.expr(e.right)})"
        if k == "SubOp": return f"({self.expr(e.left)} - {self.expr(e.right)})"
        if k == "MultOp": return f"({self.expr(e.left)} * {self.expr(e.right)})"
        if k == "FloatDivOp": return f"L.div({self.expr(e.left)}, {self.expr(e.right)})"
        if k == "FloorDivOp": return f"L.floor_(L.div({self.expr(e.left)}, {self.expr(e.right)}))"
        if k == "ModOp": return f"L.mod({self.expr(e.left)}, {self.expr(e.right)})"
        if k == "ExpoOp": return f"pow({self.expr(e.left)}, {self.expr(e.right)})"
        if k == "UMinusOp": return f"(-{self.expr(e.operand)})"
        if k == "ULNotOp": return f"(not {self.cond(e.operand)})"
        if k in ("ULengthOP", "ULengthOp"): return f"L.length({self.expr(e.operand)})"
        if k == "EqToOp": return f"({self.expr(e.left)} == {self.expr(e.right)})"
        if k == "NotEqToOp": return f"({self.expr(e.left)} != {self.expr(e.right)})"
        if k == "LessThanOp": return f"({self.expr(e.left)} < {self.expr(e.right)})"
        if k == "GreaterThanOp": return f"({self.expr(e.left)} > {self.expr(e.right)})"
        if k == "LessOrEqThanOp": return f"({self.expr(e.left)} <= {self.expr(e.right)})"
        if k == "GreaterOrEqThanOp": return f"({self.expr(e.left)} >= {self.expr(e.right)})"
        if k == "Concat":
            parts = []
            self.concat_parts(e, parts)
            out = []
            for p in parts:
                if tname(p) == "String":
                    out.append(lua_str(p.s))
                else:
                    out.append(f"L.tostring({self.expr(p)})")
            if all(tname(p) != "String" for p in parts[:1]) and tname(parts[0]) != "String":
                pass
            return "(" + " + ".join(out) + ")"
        if k == "AndLoOp":
            # cond and X or Y 형태는 OrLoOp 쪽에서 처리
            if self.is_bool(e):
                return self.cond(e)
            l = self.expr(e.left)
            return f"({self.expr(e.right)} if {self.cond(e.left)} else {l})"
        if k == "OrLoOp":
            if self.is_bool(e):
                return self.cond(e)
            if tname(e.left) == "AndLoOp":
                c = e.left.left
                x = e.left.right
                if tname(x) not in ("Nil", "FalseExpr"):
                    return f"({self.expr(x)} if {self.cond(c)} else {self.expr(e.right)})"
            l = self.expr(e.left)
            return f"({l} if L.t({l}) else {self.expr(e.right)})"
        raise NotImplementedError(f"식 {k} (줄 {getattr(e, 'line', '?')})")

    # ───────── 함수 호출 ─────────
    def args_list(self, args):
        return ", ".join(self.expr(a) for a in args)

    def call(self, e, single=True):
        k = tname(e)
        if k == "Invoke":
            src = self.expr(e.source)
            meth = e.func.id
            if meth in STRING_METHODS and STRING_METHODS[meth]:
                fnm = STRING_METHODS[meth]
                res = f"{fnm}({src}{', ' if e.args else ''}{self.args_list(e.args)})"
                if single and fnm in MULTI_EXTERNAL:
                    return res + "[0]"
                return res
            if meth == "format":
                return f"L.format({src}, [{self.args_list(e.args)}])"
            res = f"{src}.{gd_ident(meth)}({self.args_list(e.args)})"
            if single and meth in MULTI_METHODS:
                return res + "[0]"
            return res
        f = e.func
        args = e.args
        fk = tname(f)
        # 내장 함수
        if fk == "Name" and self.lookup_local(f.id)[0] is None and f.id not in self.m.funcs and f.id not in self.m.members:
            n = f.id
            if n == "print": return f"print({self.args_list(args)})"
            if n == "type": return f"L.type_({self.args_list(args)})"
            if n == "next": return f"L.next_({self.args_list(args)})"
            if n == "tostring": return f"L.tostring({self.args_list(args)})"
            if n == "tonumber": return f"L.tonumber({self.args_list(args)})"
            if n == "unpack": return f"L.unpack({self.args_list(args)})"
            if n == "error": return f"push_error(L.tostring({self.expr(args[0]) if args else 'null'}))"
            if n == "assert": return f"assert(L.t({self.expr(args[0])}))"
            if n == "require":
                req = args[0].s.decode()
                return REQUIRE_MAP.get(req, req)
            if n == "pcall":
                return self.pcall(args, single)
            if n == "setmetatable":
                self.warn("setmetatable 무시", e)
                return self.expr(args[0])
        if fk == "Index" and tname(f.value) == "Name" and self.lookup_local(f.value.id)[0] is None:
            bn = f.value.id
            fld = f.idx.id if tname(f.idx) == "Name" else None
            if bn == "math" and fld:
                mapped = MATH_MAP.get(fld)
                if mapped is None:
                    raise NotImplementedError(f"math.{fld}")
                return f"{mapped}({self.args_list(args)})"
            if bn == "string" and fld:
                if fld == "format":
                    return f"L.format({self.expr(args[0])}, [{self.args_list(args[1:])}])"
                mp = {"rep": "L.srep", "sub": "L.ssub", "upper": "L.supper", "lower": "L.slower", "char": "L.schar",
                      "byte": "L.sbyte", "find": "L.sfind", "match": "L.smatch", "gsub": "L.sgsub", "len": "L.length"}
                fnm = mp[fld]
                res = f"{fnm}({self.args_list(args)})"
                if single and fnm in MULTI_EXTERNAL:
                    res += "[0]"
                return res
            if bn == "table" and fld:
                if fld == "insert":
                    if len(args) == 2:
                        return f"L.tinsert({self.expr(args[0])}, {self.expr(args[1])})"
                    return f"L.tinsert({self.expr(args[0])}, {self.expr(args[1])}, {self.expr(args[2])}, true)"
                if fld == "remove": return f"L.tremove({self.args_list(args)})"
                if fld == "concat": return f"L.tconcat({self.args_list(args)})"
                if fld == "sort": return f"L.tsort({self.args_list(args)})"
                if fld == "unpack": return f"L.unpack({self.args_list(args)})"
                raise NotImplementedError(f"table.{fld}")
            if bn == "os" and fld:
                return {"time": "L.time_", "clock": "L.clock", "date": "L.date"}[fld] + f"({self.args_list(args)})"
        # love.xxx.yyy(...)
        if fk == "Index" and tname(f.value) == "Index" and tname(f.value.value) == "Name" and f.value.value.id == "love":
            sub = f.value.idx.id
            fld = f.idx.id
            if sub == "graphics":
                res = f"LG.{ {'print': 'lprint'}.get(fld, fld)}({self.args_list(args)})"
                if single and fld in ("getDimensions",):
                    res += "[0]"
                return res
            res = f"LOV.{sub}_{fld}({self.args_list(args)})"
            if single and fld in ("getDesktopDimensions", "getPosition", "getMode"):
                res += "[0]"
            return res
        # 다른 모듈에서 UI.함수(...) → App.UI_함수(...)
        if fk == "Index" and tname(f.value) == "Name" and f.value.id == "UI" and not self.m.is_app and tname(f.idx) == "Name":
            app = self.all.get("App")
            if app is not None and ("UI." + f.idx.id) in app.funcs:
                return f"App.{app.funcs['UI.' + f.idx.id]}({self.args_list(args)})"
        # 일반 함수
        callee = self.expr(f)
        argstr = self.args_list(args)
        is_known = False
        gdname = None
        if fk == "Name":
            gd_local, _ = self.lookup_local(f.id)
            if gd_local is None and (f.id in self.m.funcs):
                is_known = True
                gdname = self.m.funcs[f.id]
        elif fk == "Index" and tname(f.value) == "Name" and self.lookup_local(f.value.id)[0] is None:
            bn = f.value.id
            fld = f.idx.id if tname(f.idx) == "Name" else None
            if bn in self.m.self_tables and (self.m.autoload + "." + fld) in self.m.funcs:
                is_known = True
                gdname = self.m.funcs[self.m.autoload + "." + fld]
            elif bn in self.m.func_tables and (bn + "." + fld) in self.m.funcs:
                is_known = True
                gdname = self.m.funcs[bn + "." + fld]
            elif bn in self.m.aliases or bn in AUTOLOADS:
                al = self.m.aliases.get(bn, bn)
                is_known = True
                tgt = self.all.get(al)
                gdname = f"{al}.{gd_ident(fld, True)}"
                if tgt is not None:
                    gdn = tgt.funcs.get(al + "." + fld)
                    if gdn:
                        gdname = f"{al}.{gdn}"
                        if gdn in tgt.varargs:
                            argstr = "[" + argstr + "]"
                        res = f"{gdname}({argstr})"
                        if single and gdn in tgt.multi:
                            res += "[0]"
                        return res
            elif bn == "UI" and not self.m.is_app:
                is_known = True
                gdname = f"App.UI_{fld}"
        if is_known:
            if gdname in self.m.varargs:
                argstr = "[" + argstr + "]"
            res = f"{gdname}({argstr})"
            if single and gdname in self.m.multi:
                res += "[0]"
            return res
        # 값(Callable)으로 호출
        if fk == "Name":
            gdl, owner = self.lookup_local(f.id)
            if gdl is not None and owner is not None and gdl in getattr(owner, "vararg_lambdas", set()):
                argstr = "[" + argstr + "]"
        res = f"{callee}.call({argstr})"
        return res

    def pcall(self, args, single):
        f = args[0]
        rest = args[1:]
        if tname(f) == "Index" and tname(f.value) == "Index" and tname(f.value.value) == "Name" and f.value.value.id == "love":
            sub = f.value.idx.id
            fld = f.idx.id
            obj = "LG" if sub == "graphics" else "LOV"
            nm = ({'print': 'lprint'}.get(fld, fld)) if sub == "graphics" else f"{sub}_{fld}"
            res = f"L.pcall(Callable({obj}, {lua_str(nm)}), [{self.args_list(rest)}])"
        elif tname(f) == "Index" and str(f.notation).endswith("DOT") and rest:
            # pcall(obj.method, obj, ...) 형태
            res = f"[true, {self.expr(rest[0])}.{gd_ident(f.idx.id)}({self.args_list(rest[1:])})]"
        else:
            res = f"L.pcall({self.expr(f)}, [{self.args_list(rest)}])"
        return res + ("[0]" if single else "")

    # ───────── 람다 ─────────
    def lambda_(self, e, name=None):
        """익명 함수 → 문장 앞에 끌어올린 GD 람다 변수"""
        self.m.lambda_seq += 1
        nm = name or f"__lf{self.m.lambda_seq}"
        lines = self.function_lines(e.args, e.body, is_lambda=True)
        self.pending.append((nm, lines))
        return nm

    # ───────── 문장 ─────────
    def block(self, blk, ind):
        if not blk.body:
            self.emit("pass", ind)
            return
        start = len(self.out)
        for st in blk.body:
            self.stmt(st, ind)
        if len(self.out) == start:
            self.emit("pass", ind)

    def flush_pending(self, ind, insert_at):
        if not self.pending:
            return
        lines = []
        for nm, flines in self.pending:
            lines.append("\t" * ind + f"var {nm} = " + flines[0])
            for l in flines[1:]:
                lines.append("\t" * ind + l)
        self.out[insert_at:insert_at] = lines
        self.pending = []

    def stmt(self, st, ind):
        mark = len(self.out)
        saved_pending = getattr(self, "pending", [])
        self.pending = []
        self._stmt(st, ind)
        self.flush_pending(ind, mark)
        self.pending = saved_pending

    def assign_target(self, tg, val, ind):
        k = tname(tg)
        if k == "Name":
            gd, _ = self.lookup_local(tg.id)
            if gd is None:
                gd = self.resolve_name(tg.id)
            if self.is_boxed(tg.id):
                gd = gd + "[0]"
            self.emit(f"{gd} = {val}", ind)
            return
        if k == "Index":
            base = tg.value
            dot = str(tg.notation).endswith("DOT")
            if dot and tname(base) == "Name" and self.lookup_local(base.id)[0] is None:
                bn = base.id
                fld = tg.idx.id
                if bn in self.m.self_tables:
                    self.emit(f"{self.m.members.get(self.m.autoload + '.' + fld, gd_ident(fld, True))} = {val}", ind)
                    return
                if bn in self.m.aliases or bn in AUTOLOADS:
                    self.emit(f"{self.m.aliases.get(bn, bn)}.{gd_ident(fld, True)} = {val}", ind)
                    return
            b = self.expr(base)
            key = lua_str(tg.idx.id) if dot else self.key_expr(tg.idx)
            self.emit(f"{b}[{key}] = {val}", ind)
            return
        raise NotImplementedError(f"대입 대상 {k}")

    def is_multi_call(self, v):
        k = tname(v)
        if k == "Invoke":
            return v.func.id in MULTI_METHODS or (v.func.id in ("find", "gsub"))
        if k == "Call":
            f = v.func
            if tname(f) == "Name":
                if f.id == "pcall":
                    return True
                gd = self.m.funcs.get(f.id)
                return gd in self.m.multi if gd else False
            if tname(f) == "Index" and tname(f.value) == "Name":
                bn = f.value.id
                fld = f.idx.id if tname(f.idx) == "Name" else None
                if bn == "string" and fld in ("find", "gsub"):
                    return True
                if bn in self.m.self_tables:
                    gd = self.m.funcs.get(self.m.autoload + "." + fld)
                    return gd in self.m.multi
                if bn in self.m.func_tables:
                    gd = self.m.funcs.get(bn + "." + fld)
                    return gd in self.m.multi
                al = self.m.aliases.get(bn, bn if bn in AUTOLOADS else None)
                if al and al in self.all:
                    gd = self.all[al].funcs.get(al + "." + fld)
                    return gd in self.all[al].multi
            if tname(f) == "Index" and tname(f.value) == "Index" and tname(f.value.value) == "Name" and f.value.value.id == "love":
                return f.idx.id in ("getDimensions", "getDesktopDimensions", "getPosition", "getMode")
        return False

    def _stmt(self, st, ind):
        k = tname(st)
        if k in ("SemiColon", "Label"):
            return
        if k == "LocalAssign":
            vals = st.values
            tgs = st.targets
            if len(tgs) > 1 and len(vals) == 1 and (tname(vals[0]) in ("Call", "Invoke")):
                tmp = self.declare_local("__m")
                self.emit(f"var {tmp} = {self.expr(vals[0], single=False)}", ind)
                for i, tg in enumerate(tgs):
                    gd = self.declare_local(tg.id)
                    v = f"{tmp}[{i}] if {tmp}.size() > {i} else null"
                    if gd in self.fn.boxed:
                        v = f"[{v}]"
                    self.emit(f"var {gd} = {v}", ind)
                return
            exprs = [self.expr(v) for v in vals]
            for i, tg in enumerate(tgs):
                if i < len(vals) and tname(vals[i]) == "AnonymousFunction":
                    # local f = function ... → 람다
                    gd = self.declare_local(tg.id)
                    lam = exprs[i]
                    # 람다 이름을 지역 이름으로 바꿔 끌어올림
                    for j, (nm, lines) in enumerate(self.pending):
                        if nm == lam:
                            self.pending[j] = (gd, lines)
                            self.fn.lambda_names = getattr(self.fn, "lambda_names", set()) | {gd}
                    continue
                gd = self.declare_local(tg.id)
                v = exprs[i] if i < len(exprs) else "null"
                if gd in self.fn.boxed:
                    v = f"[{v}]"
                self.emit(f"var {gd} = {v}", ind)
            return
        if k == "Assign":
            tgs, vals = st.targets, st.values
            if len(tgs) > 1 and len(vals) == 1 and tname(vals[0]) in ("Call", "Invoke"):
                self.m.lambda_seq += 1
                tmp = f"__m{self.m.lambda_seq}"
                self.emit(f"var {tmp} = {self.expr(vals[0], single=False)}", ind)
                for i, tg in enumerate(tgs):
                    self.assign_target(tg, f"({tmp}[{i}] if {tmp}.size() > {i} else null)", ind)
                return
            if len(tgs) > 1:
                tmps = []
                for i, v in enumerate(vals):
                    self.m.lambda_seq += 1
                    tmp = f"__a{self.m.lambda_seq}"
                    self.emit(f"var {tmp} = {self.expr(v)}", ind)
                    tmps.append(tmp)
                for i, tg in enumerate(tgs):
                    self.assign_target(tg, tmps[i] if i < len(tmps) else "null", ind)
                return
            self.assign_target(tgs[0], self.expr(vals[0]), ind)
            return
        if k in ("Call", "Invoke"):
            self.emit(self.call(st, single=False), ind)
            return
        if k == "Do":
            self.fn.scopes.append({})
            self.block(st.body, ind)
            self.fn.scopes.pop()
            return
        if k == "While":
            self.emit(f"while {self.cond(st.test)}:", ind)
            self.fn.scopes.append({})
            self.block(st.body, ind + 1)
            self.fn.scopes.pop()
            return
        if k == "Repeat":
            self.emit("while true:", ind)
            self.fn.scopes.append({})
            self.block(st.body, ind + 1)
            self.emit(f"if {self.cond(st.test)}:", ind + 1)
            self.emit("break", ind + 2)
            self.fn.scopes.pop()
            return
        if k == "If":
            self.if_chain(st, ind, "if")
            return
        if k == "Fornum":
            self.fn.scopes.append({})
            v = self.declare_local(st.target.id)
            self.fn.int_vars = getattr(self.fn, "int_vars", set())
            a, b = self.expr(st.start), self.expr(st.stop)
            if isinstance(st.step, (int, float)):
                stepnode = None if st.step == 1 else A.Number(st.step)
            else:
                stepnode = st.step
            step = self.expr(stepnode) if stepnode is not None else "1"
            if self.is_int_expr(st.start) and (stepnode is None or self.is_int_expr(stepnode)):
                self.fn.int_vars.add(v)
                if stepnode is None or step == "1":
                    self.emit(f"for {v} in range({a}, int({b}) + 1):", ind)
                else:
                    self.emit(f"for {v} in L.irange({a}, {b}, {step}):", ind)
            else:
                self.emit(f"for {v} in L.irange({a}, {b}, {step}):", ind)
            self.block(st.body, ind + 1)
            self.fn.scopes.pop()
            return
        if k == "Forin":
            it = st.iter[0] if isinstance(st.iter, list) else st.iter
            tgs = st.targets
            self.fn.scopes.append({})
            if tname(it) == "Call" and tname(it.func) == "Name" and it.func.id in ("ipairs", "pairs"):
                kind = it.func.id
                src = self.expr(it.args[0])
                srcv = src
                if not re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", src):
                    self.m.lambda_seq += 1
                    srcv = f"__it{self.m.lambda_seq}"
                    self.emit(f"var {srcv} = {src}", ind)
                kn = self.declare_local(tgs[0].id)
                if kind == "ipairs":
                    self.fn.int_vars = getattr(self.fn, "int_vars", set()) | {kn}
                self.emit(f"for {kn} in L.{kind}({srcv}):", ind)
                if len(tgs) > 1:
                    vn = self.declare_local(tgs[1].id)
                    self.emit(f"var {vn} = {srcv}[{kn}]", ind + 1)
            else:
                raise NotImplementedError(f"for-in 반복자 (줄 {st.line})")
            self.block(st.body, ind + 1)
            self.fn.scopes.pop()
            return
        if k == "Return":
            vals = st.values
            fn = self.fn
            if fn is None:
                return
            gdn = getattr(fn, "gd_name", None)
            is_multi = gdn in self.m.multi if gdn else False
            if not vals:
                if is_multi:
                    self.emit("return [" + ", ".join(["null"] * self.m.multi[gdn]) + "]", ind)
                else:
                    self.emit("return null" if getattr(fn, "returns_value", False) else "return", ind)
                return
            if is_multi:
                ar = self.m.multi[gdn]
                if len(vals) == 1 and self.is_multi_call(vals[0]):
                    self.emit(f"return {self.expr(vals[0], single=False)}", ind)
                    return
                items = [self.expr(v) for v in vals] + ["null"] * (ar - len(vals))
                self.emit("return [" + ", ".join(items) + "]", ind)
                return
            if len(vals) > 1:
                items = [self.expr(v) for v in vals]
                self.emit("return [" + ", ".join(items) + "]", ind)
                return
            self.emit(f"return {self.expr(vals[0])}", ind)
            return
        if k == "Break":
            self.emit("break", ind)
            return
        if k == "Goto":
            if st.label.id == "continue":
                self.emit("continue", ind)
                return
            raise NotImplementedError("goto")
        if k == "LocalFunction":
            # 함수 안의 지역 함수 → 람다
            gd = self.declare_local(st.name.id)
            if any(tname(a) == "Varargs" for a in st.args):
                self.fn.vararg_lambdas = getattr(self.fn, "vararg_lambdas", set()) | {gd}
            lines = self.function_lines(st.args, st.body, is_lambda=True)
            self.emit(f"var {gd} = " + lines[0], ind)
            for l in lines[1:]:
                self.emit(l, ind)
            self.fn.lambda_names = getattr(self.fn, "lambda_names", set()) | {gd}
            return
        if k == "Function":
            raise NotImplementedError(f"함수 안의 전역 함수 정의 (줄 {st.line})")
        raise NotImplementedError(f"문장 {k} (줄 {getattr(st, 'line', '?')})")

    def if_chain(self, st, ind, kw):
        self.emit(f"{kw} {self.cond(st.test)}:", ind)
        self.fn.scopes.append({})
        self.block(st.body, ind + 1)
        self.fn.scopes.pop()
        orelse = st.orelse
        if orelse is None:
            return
        if tname(orelse) == "ElseIf":
            self.if_chain(orelse, ind, "elif")
            return
        self.emit("else:", ind)
        self.fn.scopes.append({})
        self.block(orelse, ind + 1)
        self.fn.scopes.pop()

    # ───────── 함수 ─────────
    def function_lines(self, args, body, is_lambda=False, gd_name=None, header=None):
        """함수 본문을 GD 줄 목록으로 (첫 줄은 'func(...):' 또는 header)"""
        parent = self.fn
        fn = Fn(parent if is_lambda else None, is_lambda=is_lambda)
        fn.gd_name = gd_name
        fn.returns_value = self.max_return_arity(body) > 0
        fn.boxed_names = upvalue_writes(body)
        self.fn = fn
        params = []
        for a in args:
            if tname(a) == "Varargs":
                fn.vararg = True
                fn.scopes[0]["..."] = "__va"
                params.append("__va = []")
                continue
            if a.id in AUTOLOADS or a.id in self.m.aliases:
                # 모듈을 인자로 넘기는 경우: 전역 자동 로드를 그대로 사용
                params.append(f"_mod_{a.id} = null")
                continue
            gd = self.declare_local(a.id)
            params.append(f"{gd} = null")
        if not fn.vararg:
            # Lua 는 남는 인자를 무시하므로 여분 매개변수를 둠
            params += ["_x1 = null", "_x2 = null", "_x3 = null"]
        saved_out = self.out
        self.out = []
        saved_pending = getattr(self, "pending", [])
        self.pending = []
        for a in args:
            if tname(a) == "Name":
                gdp, _o = self.lookup_local(a.id)
                if gdp is not None and gdp in fn.boxed:
                    self.out.append(f"\t{gdp} = [{gdp}]")
        self.block(body, 1)
        body_lines = self.out
        self.out = saved_out
        self.pending = saved_pending
        self.fn = parent
        if header is None:
            first = f"func({', '.join(params)}):"
        else:
            first = header.replace("{PARAMS}", ", ".join(params))
        return [first] + body_lines

    # ───────── 모듈 전체 ─────────
    def run(self):
        m = self.m
        lines = []
        lines.append(f"extends {'Node2D' if m.is_app else 'Node'}")
        lines.append(f"## {m.path.split("/")[-1]} (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다")
        lines.append("")
        # 멤버 선언
        for lua_name, gd in m.members.items():
            lines.append(f"var {gd}")
        lines.append("")
        init_body = []
        funcs = []
        self.fn = Fn()
        self.fn.gd_name = "_lua_init"
        for st in m.tree.body.body:
            k = tname(st)
            if k == "LocalFunction":
                gd = m.funcs[st.name.id]
                funcs.append(self.function_lines(st.args, st.body, gd_name=gd, header=f"func {gd}({{PARAMS}}):"))
                continue
            if k == "Function":
                key, gd = self.func_def_name(st.name)
                funcs.append(self.function_lines(st.args, st.body, gd_name=gd, header=f"func {gd}({{PARAMS}}):"))
                continue
            if k == "LocalAssign":
                handled_all = True
                for i, tg in enumerate(st.targets):
                    v = st.values[i] if i < len(st.values) else None
                    nm = tg.id
                    if nm in m.aliases or nm in m.self_tables:
                        continue
                    if nm in m.funcs and v is not None and tname(v) == "AnonymousFunction":
                        gd = m.funcs[nm]
                        funcs.append(self.function_lines(v.args, v.body, gd_name=gd, header=f"func {gd}({{PARAMS}}):"))
                        continue
                    if nm not in m.members:
                        continue
                    gd = m.members[nm]
                    self.out = []
                    self.pending = []
                    val = self.expr(v) if v is not None else "null"
                    pre = []
                    for pn, plines in self.pending:
                        pre.append(f"\tvar {pn} = " + plines[0])
                        pre += ["\t" + l for l in plines[1:]]
                    self.pending = []
                    init_body += pre + self.out + [f"\t{gd} = {val}"]
                continue
            if k == "Assign" and len(st.targets) == 1 and tname(st.targets[0]) == "Name" and len(st.values) == 1 and tname(st.values[0]) == "AnonymousFunction" and st.targets[0].id in m.funcs:
                gd = m.funcs[st.targets[0].id]
                v = st.values[0]
                funcs.append(self.function_lines(v.args, v.body, gd_name=gd, header=f"func {gd}({{PARAMS}}):"))
                continue
            if k == "LocalAssign" and all(i >= len(st.values) for i in range(len(st.targets))) and all(tg.id in m.funcs for tg in st.targets):
                continue
            if k == "Return":
                if getattr(m, "returns_table", False):
                    self.out = []
                    self.pending = []
                    val = self.expr(st.values[0])
                    init_body += self.out + [f"\tDATA = {val}"]
                continue
            self.out = []
            self.pending = []
            self.stmt(st, 1)
            init_body += self.out
        lines.append("")
        if not m.is_app:
            lines.append("func _ready() -> void:")
            lines.append("\t_lua_init()")
            lines.append("")
        lines.append("func _lua_init() -> void:")
        lines += init_body if init_body else ["\tpass"]
        lines.append("")
        for fl in funcs:
            lines += fl
            lines.append("")
        return "\n".join(lines) + "\n"


def main():
    cfg = json.load(open(sys.argv[1]))
    mods = {}
    for item in cfg["modules"]:
        mods[item["autoload"]] = Module(item["src"], item["autoload"], item.get("app", False))
    for mo in mods.values():
        Transpiler(mo, mods).collect()
    # 다른 모듈의 필드에 대입하는 경우 그 모듈에 멤버 선언 추가
    for mo in mods.values():
        for node in ast.walk(mo.tree):
            if tname(node) == "Assign":
                for tg in node.targets:
                    if tname(tg) == "Index" and tname(tg.value) == "Name" and str(tg.notation).endswith("DOT"):
                        al = mo.aliases.get(tg.value.id)
                        if al and al in mods and al != mo.autoload:
                            other = mods[al]
                            key = al + "." + tg.idx.id
                            if key not in other.members and key not in other.funcs:
                                other.members[key] = gd_ident(tg.idx.id, True)
    ok = True
    for mo in mods.values():
        tr = Transpiler(mo, mods)
        try:
            code = tr.run()
        except NotImplementedError as ex:
            print(f"[실패] {mo.path}: {ex}")
            ok = False
            continue
        if mo.is_app:
            code += open(cfg["glue"], encoding="utf-8").read()
        import os
        hand = os.path.join(os.path.dirname(os.path.abspath(__file__)), "hand", mo.autoload + ".gd")
        if os.path.exists(hand):
            code = open(hand, encoding="utf-8").read()
        dst = cfg["out"] + "/" + mo.autoload + ".gd"
        open(dst, "w", encoding="utf-8").write(code)
        print(f"[변환] {mo.path} → {dst} ({code.count(chr(10))}줄)")
        for w in mo.warnings:
            print("   경고:", w)
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
