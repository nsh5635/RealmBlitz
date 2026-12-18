extends Node
## team_art.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var COLORS
var NAMES
var RGB
var AVATAR_INDEX
var TS
var WF
var BUILDINGS
var TYPE_KIND
var TRAIT_KIND
var SIZE_MULT
var UNIT_SCALE
var KIND_SCALE_EX
var KIND_SCALE
var KIND_SCALE_FA
var FA_SIZE
var FA_TROOP
var FA_ENEMY
var FACTIONS
var cache
var m_shared
var imageCache
var KING_OLD_SCALE
var STYLE_BUILDINGS
var styleCache
var cardArtCache
var cleanTiles


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	COLORS = {1: "Blue", 2: "Red", 3: "Yellow", 4: "Purple", 5: "Black"}
	NAMES = {"Blue": "파랑", "Red": "빨강", "Yellow": "노랑", "Purple": "보라", "Black": "검정"}
	RGB = {"Blue": {1: 0.3, 2: 0.64, 3: 1.0}, "Red": {1: 1.0, 2: 0.38, 3: 0.36}, "Yellow": {1: 1.0, 2: 0.82, 3: 0.25}, "Purple": {1: 0.74, 2: 0.48, 3: 1.0}, "Black": {1: 0.62, 2: 0.66, 3: 0.76}}
	AVATAR_INDEX = {"Blue": 1, "Red": 2, "Yellow": 3, "Purple": 4, "Black": 5}
	TS = "Tiny Swords (Free Pack)/Tiny Swords (Free Pack)/"
	WF = "Warfare/Warfare/"
	BUILDINGS = {"base": {"file": "Castle", "width": 212}, "barracks": {"file": "Barracks", "width": 147}, "archery": {"file": "Archery", "width": 147}, "mage_tower": {"file": "Monastery", "width": 122}, "defense_tower": {"file": "Tower", "width": 104}, "griffin_nest": {"path": "art/buildings/griffin_nest/{C}.png", "width": 138}}
	TYPE_KIND = {"Knight": "warrior", "Lancer": "lancer", "Archer": "archer", "Mage": "mage", "Griffin": "griffin", "SkyKnight": "skyknight", "Swordsman": "swordsman", "Berserker": "berserker", "Horseman": "horseman", "King": "king", "Special1": "monk", "Special2": "catapult", "PetMole": "pet_mole", "PetBoar": "pet_boar", "PetOwl": "pet_owl", "PetFox": "pet_fox", "PetTurtle": "pet_turtle", "PetPuppy": "pet_puppy"}
	TRAIT_KIND = {"healer": "monk", "siege": "catapult"}
	SIZE_MULT = 1.68
	UNIT_SCALE = 0.48
	KIND_SCALE_EX = {"u_lionshield": 0.36, "u_lionhalberd": 0.34, "u_paladin": 0.36, "u_orcaxe": 0.37, "u_skelknight": 0.35, "u_wolfrider": 0.4, "u_frostmage": 0.33, "u_elflongbow": 0.33, "u_elfdruid": 0.32, "u_frosthawk": 0.34, "u_angel": 0.33, "u_wraith": 0.35}
	KIND_SCALE = {"hero_leo": 0.43, "hero_ella": 0.43, "hero_sera": 0.43, "hero_grom": 0.44, "hero_sylva": 0.43, "hero_morg": 0.43, "king": 0.44, "skeleton": 0.3, "pawn": 0.42, "catapult": 0.42, "horseman": 0.46, "lancer": 0.46, "swordsman": 0.44, "griffin": 0.4, "skyknight": 0.414}
	for k in L.pairs(KIND_SCALE_EX):
		var v = KIND_SCALE_EX[k]
		KIND_SCALE[L.k(k)] = v
	KIND_SCALE_FA = {"en_e1": 0.365, "en_e10": 0.439, "en_e11": 0.527, "en_e12": 0.405, "en_e13": 0.508, "en_e14": 0.487, "en_e15": 0.514, "en_e2": 0.496, "en_e3": 0.389, "en_e4": 0.514, "en_e5": 0.521, "en_e6": 0.31, "en_e7": 0.521, "en_e8": 0.219, "en_e9": 0.338, "fa_archer_1": 0.541, "fa_archer_2": 0.541, "fa_archer_3": 0.541, "fa_archer_4": 0.541, "fa_assasin_1": 0.49, "fa_assasin_2": 0.49, "fa_assasin_3": 0.49, "fa_assasin_4": 0.49, "fa_gladiator_1": 0.484, "fa_gladiator_2": 0.484, "fa_gladiator_3": 0.484, "fa_gladiator_4": 0.479, "fa_guard_1": 0.514, "fa_guard_2": 0.514, "fa_guard_3": 0.496, "fa_guard_4": 0.479, "fa_mage_1": 0.417, "fa_mage_2": 0.458, "fa_mage_3": 0.458, "fa_mage_4": 0.359, "fa_paladin_1": 0.455, "fa_paladin_2": 0.459, "fa_paladin_3": 0.431, "fa_paladin_4": 0.424, "fa_pikeman_1": 0.507, "fa_pikeman_2": 0.507, "fa_pikeman_3": 0.463, "fa_pikeman_4": 0.409, "fa_skirmisher_1": 0.49, "fa_skirmisher_2": 0.49, "fa_skirmisher_3": 0.496, "fa_skirmisher_4": 0.479, "fa_swordman_1": 0.508, "fa_swordman_2": 0.508, "fa_swordman_3": 0.468, "fa_swordman_4": 0.417, "fa_warrior_1": 0.479, "fa_warrior_2": 0.479, "fa_warrior_3": 0.448, "fa_warrior_4": 0.405}
	FA_SIZE = 1.35
	for k_2 in L.pairs(KIND_SCALE_FA):
		var v_2 = KIND_SCALE_FA[k_2]
		KIND_SCALE[L.k(k_2)] = (v_2 * FA_SIZE)
	FA_TROOP = {"Knight": "guard", "Swordsman": "swordman", "Berserker": "warrior", "Lancer": "pikeman", "Horseman": "paladin", "Archer": "archer", "Mage": "mage", "Assassin": "assasin", "Gladiator": "gladiator", "Skirmisher": "skirmisher", "Special1": "mage"}
	FA_ENEMY = {"goblin": {"Knight": "e4", "Swordsman": "e7", "Berserker": "e5", "Lancer": "e6", "Horseman": "e1", "Archer": "e2", "Mage": "e3", "Assassin": "e4", "Gladiator": "e6", "Skirmisher": "e2", "Special1": "e3", "King": "e8"}, "skeleton": {"Knight": "e15", "Swordsman": "e11", "Berserker": "e10", "Lancer": "e14", "Horseman": "e9", "Archer": "e13", "Mage": "e12", "Assassin": "e11", "Gladiator": "e15", "Skirmisher": "e13", "Special1": "e12", "King": "e9"}}
	FACTIONS = {1: "goblin", 2: "skeleton"}
	cache = {}
	m_shared = null
	imageCache = {}
	KING_OLD_SCALE = 0.74
	STYLE_BUILDINGS = {"human": {"base": {"path": "art/buildings_fa/human_castle.png", "width": 150}, "defense_tower": {"path": "art/buildings_fa/human_tower.png", "width": 108}, "barracks": {"path": "art/buildings_fa/kit_barracks.png", "width": 112}}, "wooden": {"base": {"path": "art/buildings_fa/wooden_castle.png", "width": 150}, "defense_tower": {"path": "art/buildings_fa/wooden_tower.png", "width": 100}}, "dark": {"base": {"path": "art/buildings_fa/dark_castle.png", "width": 160}, "defense_tower": {"path": "art/buildings_fa/dark_tower.png", "width": 86}}, "ice": {"base": {"path": "art/buildings_fa/ice_castle.png", "width": 200}, "defense_tower": {"path": "art/buildings_fa/ice_tower.png", "width": 92}}}
	for n in range(1, int(BuildingUp.MAX) + 1):
		STYLE_BUILDINGS[L.k(("s" + L.tostring(n)))] = {"base": {"path": BuildingUp.art("castle", n), "width": BuildingUp.width("castle", n)}, "defense_tower": {"path": BuildingUp.art("defense_tower", n), "width": BuildingUp.width("defense_tower", n)}}
	styleCache = {}
	cardArtCache = {}
	cleanTiles = {}

func unitKind(unitType = null, trait_ = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(TYPE_KIND.get(L.k(unitType))):
		return TYPE_KIND.get(L.k(unitType))
	if ((L.type_(unitType) == "string") and (L.ssub(unitType, 1, 2) == "u_")):
		return unitType
	return (TRAIT_KIND.get(L.k(trait_)) if L.t(trait_) else "warrior")

func exists(path = null, _x1 = null, _x2 = null, _x3 = null):
	return (LOV.filesystem_getInfo(path) != null)

func loadImage(path = null, _x1 = null, _x2 = null, _x3 = null):
	var c = imageCache.get(L.k(path))
	if (c != null):
		return (c if L.t(c) else null)
	var img = false
	if L.t(exists(path)):
		var __m = L.pcall(Callable(LG, "newImage"), [path])
		var ok = __m[0] if __m.size() > 0 else null
		var im = __m[1] if __m.size() > 1 else null
		if (L.t(ok) and L.t(im)):
			im.setFilter("nearest", "nearest")
			img = im
	imageCache[L.k(path)] = img
	return (img if L.t(img) else null)

func stripQuads(img = null, size = null, _x1 = null, _x2 = null, _x3 = null):
	var __m = img.getDimensions()
	var w = __m[0] if __m.size() > 0 else null
	var h = __m[1] if __m.size() > 1 else null
	size = (size if L.t(size) else h)
	var q = {}
	for r in range(0, int((L.lmax(1, L.floor_(L.div(h, size))) - 1)) + 1):
		for i in range(0, int((L.floor_(L.div(w, size)) - 1)) + 1):
			L.tinsert(q, LG.newQuad((i * size), (r * size), size, size, w, h))
	return q

func loadAnim(def = null, color = null, _x1 = null, _x2 = null, _x3 = null):
	var path = L.sgsub(def.get("path"), "{C}", color)[0]
	var img = loadImage(path)
	if (not L.t(img)):
		img = loadImage(L.sgsub(path, "_Attack_", "_Attac_")[0])
	if (not L.t(img)):
		return null
	return {"img": img, "quads": stripQuads(img, def.get("size")), "size": def.get("size"), "frames": def.get("frames"), "footY": def.get("footY"), "flip": def.get("flip"), "rs": def.get("rs")}

func get_(color = null, _x1 = null, _x2 = null, _x3 = null):
	color = (color if L.t(color) else "Blue")
	if (cache.get(L.k(color)) != null):
		return (cache.get(L.k(color)) if L.t(cache.get(L.k(color))) else null)
	var set = {"color": color, "units": {}, "buildings": {}, "any": false}
	var pxSet = {}
	var __it1 = SpriteManifest.DATA
	for kind in L.pairs(__it1):
		var anims = __it1[kind]
		if (kind == "_px"):
			pxSet = anims
		else:
			var k = {}
			for an in L.pairs(anims):
				var def = anims[an]
				var a = loadAnim(def, color)
				if L.t(a):
					k[L.k(an)] = a
					set["any"] = true
			if L.t(L.next_(k)):
				set.get("units")[L.k(kind)] = k
	for kind_2 in L.pairs(pxSet):
		var anims_2 = pxSet[kind_2]
		var k_2 = (set.get("units").get(L.k(kind_2)) if L.t(set.get("units").get(L.k(kind_2))) else {})
		for an_2 in L.pairs(anims_2):
			var def_2 = anims_2[an_2]
			var a_2 = loadAnim(def_2, color)
			if L.t(a_2):
				k_2[L.k(an_2)] = a_2
				set["any"] = true
		set.get("units")[L.k(kind_2)] = k_2
	for key in L.pairs(BUILDINGS):
		var b = BUILDINGS[key]
		var img = null
		if L.t(b.get("path")):
			var bpath = L.sgsub(b.get("path"), "{C}", color)[0]
			img = loadImage(bpath)
		else:
			img = loadImage((L.tostring(TS) + "Buildings/" + L.tostring(color) + " Buildings/" + L.tostring(b.get("file")) + ".png"))
		if L.t(img):
			set.get("buildings")[L.k(key)] = {"img": img, "scale": L.div(b.get("width"), img.getWidth())}
			set["any"] = true
	var idx = (AVATAR_INDEX.get(L.k(color)) if L.t(AVATAR_INDEX.get(L.k(color))) else 1)
	set["avatar"] = loadImage((L.tostring(WF) + "King/King Avatar/King_Avatar_0" + L.tostring(idx) + ".png"))
	cache[L.k(color)] = (set if L.t(set.get("any")) else false)
	return (set if L.t(set.get("any")) else null)

func shared(_x1 = null, _x2 = null, _x3 = null):
	if (m_shared != null):
		return (m_shared if L.t(m_shared) else null)
	var s = {"trees": {}, "rocks": {}, "bushes": {}, "fx": {}}
	for i in range(1, int(4) + 1):
		var img = loadImage((L.tostring(TS) + "Terrain/Resources/Wood/Trees/Tree" + L.tostring(i) + ".png"))
		if L.t(img):
			var __m = img.getDimensions()
			var w = __m[0] if __m.size() > 0 else null
			var h = __m[1] if __m.size() > 1 else null
			var q = {}
			for k in range(0, int((L.floor_(L.div(w, 192)) - 1)) + 1):
				L.tinsert(q, LG.newQuad((k * 192), 0, 192, h, w, h))
			L.tinsert(s.get("trees"), {"img": img, "quads": q, "size": 192, "height": h, "footY": (245 if (h == 256) else 169)})
		var r = loadImage((L.tostring(TS) + "Terrain/Decorations/Rocks/Rock" + L.tostring(i) + ".png"))
		if L.t(r):
			L.tinsert(s.get("rocks"), r)
		var b = loadImage((L.tostring(TS) + "Terrain/Decorations/Bushes/Bushe" + L.tostring(i) + ".png"))
		if L.t(b):
			L.tinsert(s.get("bushes"), {"img": b, "quads": stripQuads(b, b.getHeight()), "size": b.getHeight()})
	s["goldBig"] = loadImage((L.tostring(TS) + "Terrain/Resources/Gold/Gold Stones/Gold Stone 6.png"))
	s["goldSmall"] = loadImage((L.tostring(TS) + "Terrain/Resources/Gold/Gold Stones/Gold Stone 4.png"))
	s["ground"] = {}
	for c in range(1, int(5) + 1):
		var tiles = loadImage((L.tostring(TS) + "Terrain/Tileset/Tilemap_color" + L.tostring(c) + ".png"))
		if L.t(tiles):
			s.get("ground")[c] = {"img": tiles, "quad": LG.newQuad(64, 64, 64, 64, tiles.getDimensions()[0])}
	if L.t(s.get("ground").get(1)):
		s["groundImg"] = s.get("ground").get(1).get("img")
		s["grassQuad"] = s.get("ground").get(1).get("quad")
	s["clouds"] = {}
	for c_2 in range(1, int(8) + 1):
		var img_2 = loadImage((L.tostring(TS) + "Terrain/Decorations/Clouds/Clouds_0" + L.tostring(c_2) + ".png"))
		if L.t(img_2):
			L.tinsert(s.get("clouds"), img_2)
	s["water"] = loadImage((L.tostring(TS) + "Terrain/Tileset/Water Background color.png"))
	s["waterRocks"] = {}
	for c_3 in range(1, int(4) + 1):
		var img_3 = loadImage((L.tostring(TS) + "Terrain/Decorations/Rocks in the Water/Water Rocks_0" + L.tostring(c_3) + ".png"))
		if L.t(img_3):
			L.tinsert(s.get("waterRocks"), {"img": img_3, "quads": stripQuads(img_3, img_3.getHeight()), "size": img_3.getHeight()})
	var anim = func(path = null, _x1 = null, _x2 = null, _x3 = null):
		var img_4 = loadImage(path)
		if L.t(img_4):
			return {"img": img_4, "quads": stripQuads(img_4, img_4.getHeight()), "size": img_4.getHeight(), "footY": (img_4.getHeight() * 0.66)}
	s["sheep"] = {"idle": anim.call((L.tostring(TS) + "Terrain/Resources/Meat/Sheep/Sheep_Idle.png")), "move": anim.call((L.tostring(TS) + "Terrain/Resources/Meat/Sheep/Sheep_Move.png")), "grass": anim.call((L.tostring(TS) + "Terrain/Resources/Meat/Sheep/Sheep_Grass.png"))}
	var OLD = "Tiny Swords/Tiny Swords (Update 010)/Deco/"
	var decoFile = {"mushroom_s": (L.tostring(OLD) + "01.png"), "mushroom_m": (L.tostring(OLD) + "02.png"), "mushroom_l": (L.tostring(OLD) + "03.png"), "pebble": (L.tostring(OLD) + "05.png"), "shrub": (L.tostring(OLD) + "08.png"), "grass_tuft": (L.tostring(OLD) + "11.png"), "pumpkin_s": (L.tostring(OLD) + "12.png"), "pumpkin_l": (L.tostring(OLD) + "13.png"), "bone_1": (L.tostring(OLD) + "14.png"), "bone_2": (L.tostring(OLD) + "15.png"), "sign_skull": (L.tostring(OLD) + "16.png"), "sign_arrow": (L.tostring(OLD) + "17.png"), "scarecrow": (L.tostring(OLD) + "18.png"), "stump": (L.tostring(TS) + "Terrain/Resources/Wood/Trees/Stump 1.png"), "log": (L.tostring(TS) + "Terrain/Resources/Wood/Wood Resource/Wood Resource.png"), "duck": (L.tostring(TS) + "Terrain/Decorations/Rubber Duck/Rubber duck.png")}
	s["decos"] = {}
	for k_2 in L.pairs(decoFile):
		var p = decoFile[k_2]
		var img_4 = loadImage(p)
		if L.t(img_4):
			var __m_2 = L.pcall(Callable(LOV, "image_newImageData"), [p])
			var ok = __m_2[0] if __m_2.size() > 0 else null
			var data = __m_2[1] if __m_2.size() > 1 else null
			var foot = img_4.getHeight()
			if (L.t(ok) and L.t(data)):
				var __m_3 = data.getDimensions()
				var w_2 = __m_3[0] if __m_3.size() > 0 else null
				var h_2 = __m_3[1] if __m_3.size() > 1 else null
				for yy in L.irange((h_2 - 1), 0, (-1)):
					var found = false
					for xx in L.irange(0, (w_2 - 1), 2):
						var __m_4 = data.getPixel(xx, yy)
						var _u = __m_4[0] if __m_4.size() > 0 else null
						var _u_2 = __m_4[1] if __m_4.size() > 1 else null
						var _u_3 = __m_4[2] if __m_4.size() > 2 else null
						var a = __m_4[3] if __m_4.size() > 3 else null
						if (a > 0.5):
							found = true
							break
					if L.t(found):
						foot = (yy + 1)
						break
			s.get("decos")[L.k(k_2)] = {"img": img_4, "footY": foot}
	var fx = func(name = null, file = null, _x1 = null, _x2 = null, _x3 = null):
		var img_5 = loadImage((L.tostring(TS) + "Particle FX/" + L.tostring(file) + ".png"))
		if L.t(img_5):
			s.get("fx")[L.k(name)] = {"img": img_5, "quads": stripQuads(img_5, img_5.getHeight()), "size": img_5.getHeight()}
	fx.call("explosion", "Explosion_02")
	fx.call("explosion_small", "Explosion_01")
	fx.call("fire", "Fire_01")
	fx.call("fire2", "Fire_02")
	fx.call("fire3", "Fire_03")
	fx.call("dust", "Dust_02")
	fx.call("water", "Water Splash")
	var fx2 = func(name = null, file = null, _x1 = null, _x2 = null, _x3 = null):
		var img_5 = loadImage(("art/fx/" + L.tostring(file) + ".png"))
		if L.t(img_5):
			s.get("fx")[L.k(name)] = {"img": img_5, "quads": stripQuads(img_5, img_5.getHeight()), "size": img_5.getHeight()}
	fx2.call("m_fire", "mage_fire")
	fx2.call("m_wind", "mage_wind")
	fx2.call("m_water", "mage_water")
	fx2.call("griffin_claw", "griffin_claw")
	fx2.call("sky_lance", "sky_lance")
	fx2.call("crit", "crit/crit")
	if L.t(s.get("fx").get("crit")):
		var __m_5 = L.pcall(Callable(LOV, "image_newImageData"), ["art/fx/crit/crit.png"])
		var ok_2 = __m_5[0] if __m_5.size() > 0 else null
		var data_2 = __m_5[1] if __m_5.size() > 1 else null
		s.get("fx").get("crit")["additive"] = false
		if (L.t(ok_2) and L.t(data_2)):
			var __m_6 = data_2.getPixel(1, 1)
			var _u_4 = __m_6[0] if __m_6.size() > 0 else null
			var _u_5 = __m_6[1] if __m_6.size() > 1 else null
			var _u_6 = __m_6[2] if __m_6.size() > 2 else null
			var ca = __m_6[3] if __m_6.size() > 3 else null
			if (ca > 0.5):
				s.get("fx").get("crit")["additive"] = true
	var one = func(name = null, file = null, _x1 = null, _x2 = null, _x3 = null):
		var img_5 = loadImage(("art/fx/" + L.tostring(file) + ".png"))
		if L.t(img_5):
			s.get("fx")[L.k(name)] = {"img": img_5, "quads": {1: LG.newQuad(0, 0, img_5.getWidth(), img_5.getHeight(), img_5.getWidth(), img_5.getHeight())}, "size": img_5.getHeight()}
	one.call("c_fire", "cast_fire")
	one.call("c_wind", "cast_wind")
	one.call("c_water", "cast_water")
	s["proj"] = {"p_fire": loadImage("art/fx/proj_fire.png"), "p_wind": loadImage("art/fx/proj_wind.png"), "p_water": loadImage("art/fx/proj_water.png"), "p_arcane": loadImage("art/fx/proj_water.png")}
	var heal = loadImage((L.tostring(TS) + "Units/Blue Units/Monk/Heal_Effect.png"))
	if L.t(heal):
		s.get("fx")["heal"] = {"img": heal, "quads": stripQuads(heal, heal.getHeight()), "size": heal.getHeight()}
	s["arrow"] = loadImage((L.tostring(TS) + "Units/Blue Units/Archer/Arrow.png"))
	var stone = loadImage((L.tostring(WF) + "Catapult/Stone Projectile/Stone_Spinning.png"))
	if L.t(stone):
		s["stone"] = {"img": stone, "quads": stripQuads(stone, stone.getHeight()), "size": stone.getHeight()}
	var hit = loadImage((L.tostring(WF) + "Catapult/Stone Projectile/Stone Projectile.png"))
	if L.t(hit):
		s.get("fx")["stone_hit"] = {"img": hit, "quads": stripQuads(hit, hit.getHeight()), "size": hit.getHeight()}
	var dead = loadImage("Tiny Swords/Tiny Swords (Update 010)/Factions/Knights/Troops/Dead/Dead.png")
	if L.t(dead):
		var __m_7 = dead.getDimensions()
		var dw = __m_7[0] if __m_7.size() > 0 else null
		var dh = __m_7[1] if __m_7.size() > 1 else null
		var q_2 = {}
		for row in range(0, int((L.floor_(L.div(dh, 128)) - 1)) + 1):
			for c_4 in range(0, int((L.floor_(L.div(dw, 128)) - 1)) + 1):
				L.tinsert(q_2, LG.newQuad((c_4 * 128), (row * 128), 128, 128, dw, dh))
		s.get("fx")["dead"] = {"img": dead, "quads": q_2, "size": 128}
	s["catapultAvatar"] = {}
	for i_2 in range(1, int(5) + 1):
		s.get("catapultAvatar")[i_2] = loadImage((L.tostring(WF) + "Catapult/Catapult Avatar/Cataput_Avatar_0" + L.tostring(i_2) + ".png"))
	var any = ((L.length(s.get("trees")) > 0) or (s.get("groundImg") != null))
	m_shared = (s if L.t(any) else false)
	return (s if L.t(any) else null)

func dir8(sx = null, sy = null, _x1 = null, _x2 = null, _x3 = null):
	var ang = atan2(sy, sx)
	var sec = L.mod(L.floor_((L.div(ang, L.div(PI, 4)) + 0.5)), 8)
	if (sec == 0):
		return ["e", false]
	elif (sec == 1):
		return ["se", false]
	elif (sec == 2):
		return ["s", false]
	elif (sec == 3):
		return ["se", true]
	elif (sec == 4):
		return ["e", true]
	elif (sec == 5):
		return ["ne", true]
	elif (sec == 6):
		return ["n", false]
	return ["ne", false]

func drawAnim(anim = null, x = null, y = null, facing = null, scale = null, t = null, fps = null, progress = null, ymul = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(anim)):
		return false
	var n = L.length(anim.get("quads"))
	var idx = null
	if L.t(progress):
		idx = L.lmin(n, (L.floor_((progress * n)) + 1))
	else:
		idx = (L.mod(L.floor_(((t if L.t(t) else 0) * (fps if L.t(fps) else 8))), n) + 1)
	var f = (facing if L.t(facing) else 1)
	if L.t(anim.get("flip")):
		f = (-f)
	var rs = (anim.get("rs") if L.t(anim.get("rs")) else 1)
	LG.draw(anim.get("img"), anim.get("quads").get(L.k(idx)), x, y, 0, ((f * scale) * rs), ((scale * rs) * (ymul if L.t(ymul) else 1)), L.div(anim.get("size"), 2), anim.get("footY"))
	return true

func heroDecoScale(kind = null, _x1 = null, _x2 = null, _x3 = null):
	if (kind == "king"):
		return L.div(KIND_SCALE.get("king"), KING_OLD_SCALE)
	return 1

func styleBuilding(style = null, key = null, _x1 = null, _x2 = null, _x3 = null):
	var st = STYLE_BUILDINGS.get(L.k((style if L.t(style) else "human")))
	var def = (st.get(L.k(key)) if L.t(st) else st)
	if (not L.t(def)):
		return null
	var ck = (L.tostring(style) + "/" + L.tostring(key))
	if (styleCache.get(L.k(ck)) != null):
		return (styleCache.get(L.k(ck)) if L.t(styleCache.get(L.k(ck))) else null)
	var img = loadImage(def.get("path"))
	var b = false
	if L.t(img):
		b = {"img": img, "scale": L.div(def.get("width"), img.getWidth())}
	styleCache[L.k(ck)] = b
	return (b if L.t(b) else null)

func cardArtPath(id = null, grade = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(UnitCatalog.gradeArt(id))):
		grade = 1
	return ("art/cards/" + L.tostring(id) + "_g" + L.tostring(L.tostring((grade if L.t(grade) else 1))) + ".png")

func cardArtImage(id = null, grade = null, _x1 = null, _x2 = null, _x3 = null):
	var path = cardArtPath(id, grade)
	var c = cardArtCache.get(L.k(path))
	if (c != null):
		return (c if L.t(c) else null)
	var img = false
	if L.t(exists(path)):
		var __m = L.pcall(Callable(LG, "newImage"), [path])
		var ok = __m[0] if __m.size() > 0 else null
		var im = __m[1] if __m.size() > 1 else null
		if (L.t(ok) and L.t(im)):
			im.setFilter("linear", "linear")
			img = im
	cardArtCache[L.k(path)] = img
	return (img if L.t(img) else null)

func kindScale(kind = null, _x1 = null, _x2 = null, _x3 = null):
	return ((KIND_SCALE.get(L.k(kind)) if L.t(KIND_SCALE.get(L.k(kind))) else UNIT_SCALE) * SIZE_MULT)

func enemyColorFor(playerColor = null, stage = null, _x1 = null, _x2 = null, _x3 = null):
	var others = {}
	for _u in L.ipairs(COLORS):
		var c = COLORS[_u]
		if (c != playerColor):
			L.tinsert(others, c)
	if (playerColor != "Red"):
		for i in L.ipairs(others):
			var c_2 = others[i]
			if (c_2 == "Red"):
				L.tremove(others, i)
				L.tinsert(others, 1, "Red", true)
				break
	return others.get(L.k((L.mod((L.lmax(1, (stage if L.t(stage) else 1)) - 1), L.length(others)) + 1)))

func nextColor(color = null, dir = null, _x1 = null, _x2 = null, _x3 = null):
	for i in L.ipairs(COLORS):
		var c = COLORS[i]
		if (c == color):
			var n = L.length(COLORS)
			return COLORS.get(L.k((L.mod(((i - 1) + (dir if L.t(dir) else 1)), n) + 1)))
	return "Blue"

func cleanTilemap(color = null, _x1 = null, _x2 = null, _x3 = null):
	if (cleanTiles.get(L.k(color)) != null):
		return (cleanTiles.get(L.k(color)) if L.t(cleanTiles.get(L.k(color))) else null)
	var path = (L.tostring(TS) + "Terrain/Tileset/Tilemap_color" + L.tostring(color) + ".png")
	if (not L.t(exists(path))):
		cleanTiles[L.k(color)] = false
		return null
	var __m = L.pcall(Callable(LOV, "image_newImageData"), [path])
	var ok = __m[0] if __m.size() > 0 else null
	var data = __m[1] if __m.size() > 1 else null
	if (not L.t(ok)):
		cleanTiles[L.k(color)] = false
		return null
	var __lf2 = func(x = null, y = null, r = null, g = null, b = null, a = null, _x1 = null, _x2 = null, _x3 = null):
		if (((a > 0) and (g > 0.84)) and (b > 0.74)):
			return [0, 0, 0, 0]
		return [r, g, b, a]
	data.mapPixel(__lf2)
	var img = LG.newImage(data)
	img.setFilter("nearest", "nearest")
	cleanTiles[L.k(color)] = img
	return img

func autotile(mask = null, c = null, r = null, rows = null, cols = null, baseCol = null, _x1 = null, _x2 = null, _x3 = null):
	var m = func(cc = null, rr = null, _x1 = null, _x2 = null, _x3 = null):
		if ((((rr < 1) or (rr > rows)) or (cc < 1)) or (cc > cols)):
			return true
		return mask.get(L.k(rr)).get(L.k(cc))
	var L_ = m.call((c - 1), r)
	var R = m.call((c + 1), r)
	var U = m.call(c, (r - 1))
	var D = m.call(c, (r + 1))
	var col = (3 if ((not L.t(L_)) and (not L.t(R))) else (0 if (not L.t(L_)) else (2 if (not L.t(R)) else 1)))
	var row = (3 if ((not L.t(U)) and (not L.t(D))) else (0 if (not L.t(U)) else (2 if (not L.t(D)) else 1)))
	return [(baseCol + col), row]

func rectMask(rects = null, rows = null, cols = null, _x1 = null, _x2 = null, _x3 = null):
	var mask = {}
	for r in range(1, int(rows) + 1):
		mask[r] = {}
		for c in range(1, int(cols) + 1):
			mask.get(r)[c] = false
	var __it3 = (rects if L.t(rects) else {})
	for _u in L.ipairs(__it3):
		var rc = __it3[_u]
		for r_2 in L.irange((rc.get(2) + 1), (rc.get(4) + 1), 1):
			for c_2 in L.irange((rc.get(1) + 1), (rc.get(3) + 1), 1):
				if ((L.t(mask.get(L.k(r_2))) and (c_2 >= 1)) and (c_2 <= cols)):
					mask.get(L.k(r_2))[L.k(c_2)] = true
	return mask

func buildGround(spec = null, W = null, H = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(spec)):
		return null
	var baseImg = cleanTilemap((spec.get("base") if L.t(spec.get("base")) else 3))
	if (not L.t(baseImg)):
		return null
	var T = 64
	var cols = L.ceil_(L.div(W, T))
	var rows = L.ceil_(L.div(H, T))
	var __m = baseImg.getDimensions()
	var tw = __m[0] if __m.size() > 0 else null
	var th = __m[1] if __m.size() > 1 else null
	var quad = func(c = null, r = null, _x1 = null, _x2 = null, _x3 = null):
		return LG.newQuad((c * T), (r * T), T, T, tw, th)
	var canvas = LG.newCanvas((cols * T), (rows * T))
	LG.push("all")
	LG.setCanvas(canvas)
	LG.clear(0, 0, 0, 0)
	LG.origin()
	LG.setColor(1, 1, 1)
	var center = quad.call(1, 1)
	for r in range(0, int((rows - 1)) + 1):
		for c in range(0, int((cols - 1)) + 1):
			LG.draw(baseImg, center, (c * T), (r * T))
	var __it4 = (spec.get("layers") if L.t(spec.get("layers")) else {})
	for _u in L.ipairs(__it4):
		var layer = __it4[_u]
		var img = cleanTilemap((layer.get("color") if L.t(layer.get("color")) else 1))
		if L.t(img):
			var mask = rectMask(layer.get("rects"), rows, cols)
			for r_2 in range(1, int(rows) + 1):
				for c_2 in range(1, int(cols) + 1):
					if L.t(mask.get(r_2).get(c_2)):
						var __m_2 = autotile(mask, c_2, r_2, rows, cols, 0)
						var qc = __m_2[0] if __m_2.size() > 0 else null
						var qr = __m_2[1] if __m_2.size() > 1 else null
						LG.draw(img, quad.call(qc, qr), ((c_2 - 1) * T), ((r_2 - 1) * T))
	var shadowImg = loadImage((L.tostring(TS) + "Terrain/Tileset/Shadow.png"))
	var __it5 = (spec.get("cliffs") if L.t(spec.get("cliffs")) else {})
	for _u_2 in L.ipairs(__it5):
		var cl = __it5[_u_2]
		var img_2 = cleanTilemap((cl.get("color") if L.t(cl.get("color")) else 1))
		if L.t(img_2):
			var mask_2 = rectMask({1: cl}, rows, cols)
			if L.t(shadowImg):
				LG.setColor(1, 1, 1, 0.8)
				for r_3 in range(1, int(rows) + 1):
					for c_3 in range(1, int(cols) + 1):
						if (L.t(mask_2.get(r_3).get(c_3)) and (not (L.t(mask_2.get((r_3 + 1))) and L.t(mask_2.get((r_3 + 1)).get(c_3))))):
							LG.draw(shadowImg, (((c_3 - 1) * T) - L.div(T, 2)), (((r_3 * T) - L.div(T, 2)) + 10), 0, L.div((T * 2), shadowImg.getWidth()))
				LG.setColor(1, 1, 1)
			for r_4 in range(1, int(rows) + 1):
				for c_4 in range(1, int(cols) + 1):
					if ((L.t(mask_2.get(r_4).get(c_4)) and (r_4 < rows)) and (not L.t(mask_2.get((r_4 + 1)).get(c_4)))):
						var L_ = (mask_2.get(r_4).get((c_4 - 1)) if (c_4 > 1) else (c_4 > 1))
						var R = (mask_2.get(r_4).get((c_4 + 1)) if (c_4 < cols) else (c_4 < cols))
						var col = (8 if ((not L.t(L_)) and (not L.t(R))) else (5 if (not L.t(L_)) else (7 if (not L.t(R)) else 6)))
						LG.draw(img_2, quad.call(col, 4), ((c_4 - 1) * T), (r_4 * T))
			for r_5 in range(1, int(rows) + 1):
				for c_5 in range(1, int(cols) + 1):
					if L.t(mask_2.get(r_5).get(c_5)):
						var __m_3 = autotile(mask_2, c_5, r_5, rows, cols, 5)
						var qc_2 = __m_3[0] if __m_3.size() > 0 else null
						var qr_2 = __m_3[1] if __m_3.size() > 1 else null
						LG.draw(img_2, quad.call(qc_2, qr_2), ((c_5 - 1) * T), ((r_5 - 1) * T))
	LG.pop()
	return canvas

func cliffRects(spec = null, _x1 = null, _x2 = null, _x3 = null):
	var out = {}
	var __it6 = (spec.get("cliffs") if L.t(spec) else {})
	for _u in L.ipairs(__it6):
		var cl = __it6[_u]
		L.tinsert(out, {"x": (cl.get(1) * 64), "y": (cl.get(2) * 64), "w": (((cl.get(3) - cl.get(1)) + 1) * 64), "h": (((cl.get(4) - cl.get(2)) + 2) * 64)})
	return out

